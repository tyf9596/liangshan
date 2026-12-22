"""水浒群侠传 报招/喝声 重制管线。

用法:  python gen_voices.py            # 生成全部（已生成且参数没变的会跳过）
       python gen_voices.py 破阵式      # 只重做 key 里含这几个字的条目

依赖:  pip install edge-tts ；系统里要有 ffmpeg。
产物:  clips/*.ogg（游戏用）、calls.gd（招名->音频对照表）、manifest.json（试听页用）
"""
import array
import asyncio
import json
import os
import subprocess
import sys
import tempfile
import wave

import edge_tts

HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(HERE, "raw")
CLIPS = os.path.join(HERE, "clips")

# ---------------------------------------------------------------- 音色
TONES = {
    "a": dict(label="猛将", voice="zh-CN-YunjianNeural", rate="+10%", pitch="-4Hz"),
    "b": dict(label="少年", voice="zh-CN-YunxiNeural", rate="+14%", pitch="+0Hz"),
    "c": dict(label="儒将", voice="zh-CN-YunyangNeural", rate="+12%", pitch="-2Hz"),
    "f": dict(label="女侠", voice="zh-CN-XiaoyiNeural", rate="+12%", pitch="+0Hz"),
    "g": dict(label="大嫂", voice="zh-CN-XiaoxiaoNeural", rate="+14%", pitch="-6Hz"),
    "e": dict(label="敌兵", voice="zh-CN-YunjianNeural", rate="+6%", pitch="-16Hz"),
}

# 多音字：只改送去合成的字，游戏里显示的招名不变
SAY = {
    "倒拔垂杨柳": "到拔垂杨柳",
    "倒钩藏锋": "到钩藏锋",
    "重锋落地": "众锋落地",
    "朴刀开畦": "坡刀开畦",
    "长髯拂阵": "常髯拂阵",
    "虎跃长街": "虎跃常街",
    "燕返巧摔": "雁返巧摔",
}

# ---------------------------------------------------------------- 报招（96 条，顺序即 move000..move095，与原版一致）
# (key, 音色, 说明)
MOVES = [
    ("m回风斩", "b", "男主角"), ("m偃月断流", "a", "关胜"), ("m寒星一点", "c", "林冲"), ("m霹雳崩山", "a", "秦明"),
    ("m铁壁连环", "a", "呼延灼"), ("m双龙出海", "b", "董平"), ("m倒拔垂杨柳", "a", "鲁智深"), ("m玉环鸳鸯步", "a", "武松"),
    ("m盘龙棍", "b", "史进"), ("m八门伏阵", "c", "朱武"), ("m飞檐摘星", "b", "时迁"), ("m杏林春暖", "c", "安道全"),
    ("m及时雨", "c", "宋江"), ("m麒麟破阵", "a", "卢俊义"), ("m七星借势", "c", "吴用"), ("m五雷天罡", "c", "公孙胜"),
    ("m百步穿杨", "b", "花荣"), ("m丹书护众", "c", "柴进"), ("m飞刀落雁", "c", "李应"), ("m长髯拂阵", "a", "朱仝"),
    ("m飞石问路", "b", "张清"), ("m青面断刃", "a", "杨志"), ("m钩镰卸甲", "c", "徐宁"), ("m开山裂石", "a", "索超"),
    ("m神行八百", "b", "戴宗"), ("m斩夜火", "a", "刘唐"), ("m旋风双斧", "a", "李逵"), ("m横江破浪", "a", "穆弘"),
    ("m虎跃长街", "a", "雷横"), ("m龙游浅滩", "c", "李俊"), ("m逆水拒舟", "a", "阮小二"), ("m江心火", "a", "张横"),
    ("m水底擒蛟", "b", "阮小五"), ("m白浪翻身", "b", "张顺"), ("m渔歌惊涛", "b", "阮小七"), ("m关索截路", "a", "杨雄"),
    ("m舍身一跃", "b", "石秀"), ("m伏虎双叉", "b", "解珍"), ("m倒钩藏锋", "b", "解宝"), ("m燕返巧摔", "b", "燕青"),
    ("m镇岳剑", "a", "黄信"), ("m乌金鞭", "a", "孙立"), ("m摩云展翼", "b", "欧鹏"), ("m锁链回环", "a", "邓飞"),
    ("m豹走林间", "b", "杨林"), ("m赤戟穿云", "b", "吕方"), ("m银戟照雪", "b", "郭盛"), ("f红绵套索", "f", "扈三娘"),
    ("m重锋落地", "a", "鲍旭"), ("m飞刀连珠", "a", "项充"), ("m飞标穿柳", "b", "李衮"), ("m朴刀开畦", "c", "张青"),
    ("f十字迷香", "g", "孙二娘"), ("f双刀破狱", "g", "顾大嫂"), ("m混元风雷", "a", "樊瑞"),
    ("m霹雳弦", "b", "军阵·弓"), ("m穿杨双发", "b", "军阵·弓"), ("m回马枪", "a", "军阵·骑"), ("m青龙破阵", "a", "军阵·骑"),
    ("m禅杖护军", "a", "军阵·步"), ("m玉环连踢", "a", "军阵·步"), ("m伏虎索", "b", "军阵·山"), ("m飞叉落石", "b", "军阵·山"),
    ("m翻江引渡", "c", "军阵·水"), ("m浪里伏击", "b", "军阵·水"), ("m回风军阵", "b", "男主角中军"),
    ("m迎风斩", "a", "旧普攻名"), ("f迎风斩", "f", "旧普攻名"), ("m追风箭", "a", "旧普攻名"), ("f追风箭", "f", "旧普攻名"),
    ("m裂地击", "a", "旧普攻名"), ("f裂地击", "f", "旧普攻名"), ("m突阵枪", "a", "旧普攻名"), ("f突阵枪", "f", "旧普攻名"),
    ("m破阵式", "a", "旧普攻名"), ("f破阵式", "f", "旧普攻名"), ("m回春", "a", "旧普攻名"), ("f回春", "f", "旧普攻名"),
    ("m伏魔棍", "a", "军令·鲁智深"), ("f伏魔棍", "f", "旧普攻名"),
    ("m破浪斩", "a", "备用"), ("f破浪斩", "f", "备用"),
    ("m神臂齐射", "a", "军令·弓兵"), ("f神臂齐射", "f", "军令·弓兵"), ("m铁骑突阵", "a", "军令·骑兵"), ("f铁骑突阵", "f", "军令·骑兵"),
    ("m列盾进击", "a", "军令·步兵"), ("f列盾进击", "f", "军令·步兵"), ("m山岳崩", "a", "军令·山兵"), ("f山岳崩", "f", "军令·山兵"),
    ("m怒涛破阵", "a", "军令·水师"), ("f怒涛破阵", "f", "军令·水师"), ("m横扫千军", "a", "旧普攻名"), ("f横扫千军", "f", "旧普攻名"),
    ("f回风斩", "f", "女主角"), ("f回风军阵", "f", "女主角中军"),
]

# ---------------------------------------------------------------- 普攻/反击 喝声
HERO_CRIES = ["看招", "接招", "休走", "看刀", "看箭", "看打", "看枪", "看戟"]
CRIES = [(t + c, t) for t in "abcf" for c in HERO_CRIES]
CRIES.append(("a吃洒家一棍", "a"))
CRIES += [("e" + c, "e") for c in ["受死", "拿下", "休走", "看刀", "看箭", "看打", "看枪"]]

MOVE_MAX = 1.03   # 游戏自测要求报招 0.45~1.05 秒
CRY_MAX = 0.90
MIN_PER_CHAR = 0.175  # 每个字至少念这么久，再快就听不清了
TARGET_RMS_DB = -14.5


def items():
    out = []
    for i, (key, tone, who) in enumerate(MOVES):
        out.append(dict(key=key, text=key[1:], clip="move%03d" % i, tone=tone, who=who, kind="move"))
    for i, (key, tone) in enumerate(CRIES):
        out.append(dict(key=key, text=key[1:], clip="cry%03d" % i, tone=tone, who=TONES[tone]["label"], kind="cry"))
    return out


def ff(*args):
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", *args], check=True)


def wav_stats(path):
    with wave.open(path, "rb") as w:
        n, rate = w.getnframes(), w.getframerate()
        pcm = array.array("h", w.readframes(n))
    if not pcm:
        return 0.0, -99.0
    ms = sum(x * x for x in pcm) / len(pcm)
    import math
    return n / rate, 10 * math.log10(ms / (32768.0 ** 2) + 1e-12)


TRIM = "silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.012"
TRIM = f"{TRIM},areverse,{TRIM},areverse"


def speech_seconds(mp3):
    """去掉首尾静音后的实际发声时长"""
    with tempfile.TemporaryDirectory() as tmp:
        a = os.path.join(tmp, "a.wav")
        ff("-i", mp3, "-af", TRIM, "-ar", "24000", "-ac", "1", a)
        return wav_stats(a)[0]


def master(mp3, ogg, limit):
    """去首尾静音 -> 超长则略微加速 -> 压缩提响度 -> 限幅 -> Ogg Vorbis"""
    with tempfile.TemporaryDirectory() as tmp:
        a, b = os.path.join(tmp, "a.wav"), os.path.join(tmp, "b.wav")
        ff("-i", mp3, "-af", TRIM, "-ar", "24000", "-ac", "1", a)
        dur, _ = wav_stats(a)
        tempo = min(max(dur / limit, 1.0), 1.2)
        ff("-i", a, "-af", f"atempo={tempo:.4f},highpass=f=80,"
           "acompressor=threshold=-22dB:ratio=4:attack=3:release=90:makeup=2", b)
        dur, rms = wav_stats(b)
        gain = TARGET_RMS_DB - rms
        fade = max(dur - 0.03, 0)
        ff("-i", b, "-af", f"volume={gain:.2f}dB,alimiter=limit=0.89:level=disabled,"
           f"afade=t=in:d=0.004,afade=t=out:st={fade:.3f}:d=0.03",
           "-c:a", "libvorbis", "-q:a", "6", "-f", "ogg", ogg)
    return dur, tempo


async def synth(it, sem):
    tone = TONES[it["tone"]]
    say = SAY.get(it["text"], it["text"]) + "！"
    spec = "|".join(["v2", tone["voice"], tone["rate"], tone["pitch"], say])
    mp3 = os.path.join(RAW, it["clip"] + ".mp3")
    tag = mp3 + ".txt"
    if os.path.exists(mp3) and os.path.exists(tag) and open(tag, encoding="utf-8").read() == spec:
        return False
    base = int(tone["rate"].rstrip("%"))
    async with sem:
        # 短句有时会被念得太赶（一个字不到 0.175 秒），那就放慢语速重念
        for rate in [base, base - 12, base - 24, base - 34]:
            for attempt in range(4):
                try:
                    await edge_tts.Communicate(say, tone["voice"], rate="%+d%%" % rate, pitch=tone["pitch"]).save(mp3)
                    break
                except Exception:  # 网络偶发失败，重试
                    if attempt == 3:
                        raise
                    await asyncio.sleep(1.5 * (attempt + 1))
            if await asyncio.to_thread(speech_seconds, mp3) / len(it["text"]) >= MIN_PER_CHAR:
                break
        it["rate"] = "%+d%%" % rate
    with open(tag, "w", encoding="utf-8") as f:
        f.write(spec)
    return True


async def main():
    os.makedirs(RAW, exist_ok=True)
    os.makedirs(CLIPS, exist_ok=True)
    todo = items()
    only = sys.argv[1:]
    sem = asyncio.Semaphore(3)
    picked = [it for it in todo if not only or any(o in it["key"] for o in only)]
    fresh = await asyncio.gather(*[synth(it, sem) for it in picked])
    manifest = []
    for it in todo:
        mp3 = os.path.join(RAW, it["clip"] + ".mp3")
        ogg = os.path.join(CLIPS, it["clip"] + ".ogg")
        redo = (it in picked and fresh[picked.index(it)]) or not os.path.exists(ogg)
        if redo:
            dur, tempo = master(mp3, ogg, MOVE_MAX if it["kind"] == "move" else CRY_MAX)
            it["tempo"] = round(tempo, 3)
        probe = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", ogg],
                               capture_output=True, text=True)
        it["seconds"] = round(float(probe.stdout.strip()), 3)
        it["voice"] = TONES[it["tone"]]["label"]
        manifest.append(it)
    with open(os.path.join(HERE, "manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, ensure_ascii=False, indent=1)

    lines = ["extends RefCounted", "const CLIPS={"]
    lines += ['\t"%s":"%s",' % (it["key"], it["clip"]) for it in manifest if it["kind"] == "move"]
    lines += ["}", "# 普攻/反击喝声：音色字母(a猛将 b少年 c儒将 f女侠 e敌兵)+喊话", "const CRIES={"]
    lines += ['\t"%s":"%s",' % (it["key"], it["clip"]) for it in manifest if it["kind"] == "cry"]
    lines += ["}", ""]
    with open(os.path.join(HERE, "calls.gd"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))

    mv = [m["seconds"] for m in manifest if m["kind"] == "move"]
    cr = [m["seconds"] for m in manifest if m["kind"] == "cry"]
    print("moves %d  min %.3f max %.3f avg %.3f" % (len(mv), min(mv), max(mv), sum(mv) / len(mv)))
    print("cries %d  min %.3f max %.3f avg %.3f" % (len(cr), min(cr), max(cr), sum(cr) / len(cr)))
    bad = [m for m in manifest if m["kind"] == "move" and not 0.25 <= m["seconds"] <= 1.05]
    for m in bad:
        print("OUT OF RANGE", m["key"], m["seconds"])
    sped = [(m["key"], m["tempo"]) for m in manifest if m.get("tempo", 1) > 1.001]
    print("sped up:", sped)
    print("slowed down:", [(m["key"], m["rate"]) for m in manifest if m.get("rate", TONES[m["tone"]]["rate"]) != TONES[m["tone"]]["rate"]])


if __name__ == "__main__":
    asyncio.run(main())
