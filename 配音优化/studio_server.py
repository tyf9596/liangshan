"""梁山配音棚：本地录音网页的后台（只用 Python 标准库 + ffmpeg）。

用法: python studio_server.py [--open]      然后浏览器开 http://localhost:8765
录音进来后：降噪 -> 剪掉前后空白 -> 可选变声 -> 压缩并对齐响度 -> 转成游戏用的 Ogg。
成品放在 takes/，点「应用到游戏」时才写进原工程和游戏包（见 apply_voices.py）。
"""
import array
import http.server
import json
import math
import os
import re
import subprocess
import sys
import tempfile
import threading
import time
import urllib.parse
import wave
import webbrowser

import apply_voices as av

HERE = av.HERE
TAKES = os.path.join(HERE, "takes")
RAW = os.path.join(TAKES, "raw")
PORT = 8765
CLIP_RE = re.compile(r"^(?:move|cry)\d{3}$")
TARGET_RMS_DB = -14.5  # 和 AI 版对齐，游戏里音量才一致
LOCK = threading.Lock()
APPLY_LOCK = threading.Lock()


class TakeError(Exception):
    """能直接讲给录音的人听的错误。"""


def ff(*args):
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", *args], check=True, capture_output=True)


HAS_RUBBERBAND = "rubberband" in subprocess.run(["ffmpeg", "-hide_banner", "-filters"], capture_output=True,
                                                text=True, errors="replace").stdout


def read_wav(path):
    with wave.open(path, "rb") as w:
        return array.array("h", w.readframes(w.getnframes())), w.getframerate()


def write_wav(path, pcm, rate):
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(pcm.tobytes())


def level_db(pcm):
    if not len(pcm):
        return -120.0
    return 10 * math.log10(sum(x * x for x in pcm) / len(pcm) / 32768.0 ** 2 + 1e-12)


def find_speech(pcm, rate):
    """找出真正喊话的那一段，返回 (起, 止) 采样点；没人说话返回 None。"""
    hop = rate // 100  # 10 毫秒一格
    levels = [level_db(pcm[i:i + hop]) for i in range(0, len(pcm) - hop + 1, hop)]
    if len(levels) < 12:
        return None
    skip = 5 if len(levels) > 40 else 0  # 开头 50 毫秒常有按键声，不算
    peak = max(levels[skip:])
    if peak < -60:
        return None
    floor = sorted(levels)[len(levels) // 20]
    thr = min(max(peak - 30, floor + 8), peak - 10)
    loud = [v > thr for v in levels]
    # 连续 5 格里有 4 格够响才算开口，单独一下的按键声会被忽略
    start = next((i for i in range(skip, len(loud)) if sum(loud[i:i + 5]) >= 4), None)
    end = next((i for i in range(len(loud), 0, -1) if sum(loud[max(0, i - 5):i]) >= 4), None)
    if start is None or end is None or end - start < 8:
        return None
    if start == skip:
        start = 0  # 一按下去就已经在喊了，开头整段保留
    return max(0, start * hop - int(0.03 * rate)), min(len(pcm), end * hop + int(0.09 * rate))


def pitch_filter(semitones):
    if not semitones:
        return []
    ratio = 2 ** (semitones / 12)
    if HAS_RUBBERBAND:
        return ["rubberband=pitch=%.5f" % ratio]
    return ["asetrate=%d" % round(48000 * ratio), "aresample=48000", "atempo=%.5f" % (1 / ratio)]


def ogg_seconds(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path],
                         capture_output=True, text=True).stdout.strip()
    return round(float(out), 3)


def process_take(raw, ogg, semitones):
    with tempfile.TemporaryDirectory() as tmp:
        a, b, c = (os.path.join(tmp, n) for n in ("a.wav", "b.wav", "c.wav"))
        d = ogg + ".new"  # 和成品放同一个盘，才能原子替换；处理失败时不会弄坏上一条
        try:
            ff("-i", raw, "-vn", "-af", "highpass=f=70,afftdn=nr=10:nf=-45", "-ar", "48000", "-ac", "1",
               "-c:a", "pcm_s16le", a)
        except subprocess.CalledProcessError:
            raise TakeError("这段录音解不开，再录一次试试")
        pcm, rate = read_wav(a)
        span = find_speech(pcm, rate)
        if not span:
            raise TakeError("没听到声音。靠近麦克风、喊大声一点再录一次")
        write_wav(b, pcm[span[0]:span[1]], rate)
        chain = pitch_filter(semitones) + ["acompressor=threshold=-24dB:ratio=4:attack=4:release=120:makeup=2"]
        ff("-i", b, "-af", ",".join(chain), "-ar", "48000", "-ac", "1", "-c:a", "pcm_s16le", c)
        out, rate = read_wav(c)
        dur = len(out) / rate
        gain = min(TARGET_RMS_DB - level_db(out), 36)
        ff("-i", c, "-af", "volume=%.2fdB,alimiter=limit=0.89:level=disabled,afade=t=in:d=0.006,"
           "afade=t=out:st=%.3f:d=0.04" % (gain, max(dur - 0.04, 0)),
           "-ar", "44100", "-c:a", "libvorbis", "-q:a", "6", "-f", "ogg", d)
        os.replace(d, ogg)
    return ogg_seconds(ogg)


# ---------------------------------------------------------------- 台词表
def group_of(it):
    if it["kind"] == "cry":
        return "cry"
    if re.search("旧普攻名|备用", it["who"]):
        return "unused"
    return "army" if "军" in it["who"] else "skill"


def line_payload(it, state):
    clip = it["clip"]
    st = state.get(clip) or {}
    has = os.path.exists(os.path.join(TAKES, clip + ".ogg"))
    return dict(
        clip=clip, key=it["key"], text=it["text"], who=it["who"], tone=it["tone"], voice=it["voice"],
        kind=it["kind"], group=group_of(it), ai_seconds=it["seconds"],
        orig=os.path.exists(os.path.join(HERE, "original", clip + ".ogg")),
        take=dict(seconds=st.get("seconds", 0), pitch=st.get("pitch", 0), ts=st.get("ts", 0)) if has else None,
        use="mine" if has and st.get("use") == "mine" else "ai",
    )


def find_item(clip):
    return next((it for it in av.load_manifest() if it["clip"] == clip), None)


# ---------------------------------------------------------------- HTTP
class Handler(http.server.BaseHTTPRequestHandler):
    server_version = "VoiceStudio"

    def log_message(self, fmt, *args):
        pass

    def send_json(self, obj, code=200):
        data = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def send_file(self, path, ctype):
        try:
            with open(path, "rb") as f:
                data = f.read()
        except OSError:
            return self.send_json(dict(error="没有这个文件"), 404)
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def local(self):
        """只认本机发来的请求，别的网页不能借浏览器来改这里的文件。"""
        names = ("localhost", "127.0.0.1")
        host = urllib.parse.urlsplit("//" + (self.headers.get("Host") or "")).hostname
        origin = self.headers.get("Origin")
        return host in names and (not origin or urllib.parse.urlsplit(origin).hostname in names)

    def do_GET(self):
        if not self.local():
            return self.send_json(dict(error="forbidden"), 403)
        path = urllib.parse.urlsplit(self.path).path
        if path in ("/", "/index.html"):
            return self.send_file(os.path.join(HERE, "studio", "index.html"), "text/html; charset=utf-8")
        if path == "/api/lines":
            state = av.load_state()
            return self.send_json(dict(lines=[line_payload(it, state) for it in av.load_manifest()],
                                       dirty=bool(state.get("_dirty"))))
        m = re.match(r"^/a/(ai|orig|mine)/((?:move|cry)\d{3})\.ogg$", path)
        if m:
            folder = dict(ai="clips", orig="original", mine="takes")[m.group(1)]
            return self.send_file(os.path.join(HERE, folder, m.group(2) + ".ogg"), "audio/ogg")
        self.send_json(dict(error="not found"), 404)

    def do_POST(self):
        if not self.local() or self.headers.get("X-Studio") != "1":
            return self.send_json(dict(error="forbidden"), 403)
        url = urllib.parse.urlsplit(self.path)
        query = dict(urllib.parse.parse_qsl(url.query))
        size = int(self.headers.get("Content-Length") or 0)
        if size > 40 * 1024 * 1024:
            return self.send_json(dict(error="录音太大了"), 413)
        body = self.rfile.read(size) if size else b""
        try:
            if url.path == "/api/apply":
                with APPLY_LOCK:
                    return self.send_json(av.apply())
            clip = query.get("clip", "")
            item = find_item(clip) if CLIP_RE.match(clip) else None
            if not item:
                return self.send_json(dict(error="没有这句台词"), 400)
            pitch = max(-6, min(6, int(query.get("pitch", "0") or 0)))
            raw = os.path.join(RAW, clip + ".bin")
            ogg = os.path.join(TAKES, clip + ".ogg")
            with LOCK:
                state = av.load_state()
                st = dict(state.get(clip) or {})
                if url.path == "/api/take":
                    if size < 200:
                        raise TakeError("没收到录音，再录一次")
                    fresh = raw + ".new"
                    with open(fresh, "wb") as f:
                        f.write(body)
                    try:
                        seconds = process_take(fresh, ogg, pitch)
                    except Exception:
                        os.remove(fresh)
                        raise
                    os.replace(fresh, raw)
                    st = dict(use="mine", pitch=pitch, seconds=seconds, ts=int(time.time() * 1000))
                elif url.path == "/api/pitch":
                    if not os.path.exists(raw):
                        raise TakeError("这句还没录")
                    seconds = process_take(raw, ogg, pitch)
                    st.update(pitch=pitch, seconds=seconds, ts=int(time.time() * 1000))
                elif url.path == "/api/use":
                    want = query.get("v")
                    if want not in ("ai", "mine") or (want == "mine" and not os.path.exists(ogg)):
                        raise TakeError("这句还没录，先录一条")
                    st["use"] = want
                elif url.path == "/api/delete":
                    for p in (raw, ogg):
                        if os.path.exists(p):
                            os.remove(p)
                    st = {}
                else:
                    return self.send_json(dict(error="not found"), 404)
                state[clip] = st
                state["_dirty"] = True
                av.save_state(state)
                return self.send_json(dict(line=line_payload(item, state), dirty=True))
        except TakeError as e:
            self.send_json(dict(error=str(e)), 422)
        except Exception as e:  # 让网页能把原因显示出来
            self.send_json(dict(error="出错了：%s" % e), 500)


class Server(http.server.ThreadingHTTPServer):
    allow_reuse_address = False  # Windows 上开着复用会让两个进程同时占一个端口
    daemon_threads = True


def main():
    os.makedirs(RAW, exist_ok=True)
    url = "http://localhost:%d/" % PORT
    try:
        srv = Server(("127.0.0.1", PORT), Handler)
    except OSError:
        print("Port %d is busy - the studio is probably already running: %s" % (PORT, url), flush=True)
        if "--open" in sys.argv:
            webbrowser.open(url)
        return
    print("Voice studio running at %s  (Ctrl+C to stop)" % url, flush=True)
    if "--open" in sys.argv:
        threading.Timer(0.4, webbrowser.open, [url]).start()
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
