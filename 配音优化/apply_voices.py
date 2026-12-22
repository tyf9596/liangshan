"""把当前选用的语音（自己录的优先，没录的用 AI 版）写进 Godot 原工程。

用法: python apply_voices.py
配音棚网页里的「应用到游戏」按钮调用的就是这里的 apply()。
写完后在 Godot 里按 F5 就能听到。如果另外有一份导出好的游戏想免导出直接更新，
把 GAME_DIR 填成它所在的目录即可（会先备份原包）。
"""
import json
import os
import shutil
import subprocess

from repack_pck import sync

HERE = os.path.dirname(os.path.abspath(__file__))
PROJECT = os.path.normpath(os.path.join(HERE, "..", "Liangshan"))  # Godot 原工程
GAME_DIR = ""                                                      # 导出版游戏所在目录；留空 = 只写工程
PCK = "Liangshan.pck"
BACKUP = "Liangshan_原版备份.pck"
STATE = os.path.join(HERE, "takes", "state.json")


def load_manifest():
    with open(os.path.join(HERE, "manifest.json"), encoding="utf-8") as f:
        return json.load(f)


def load_state():
    if os.path.exists(STATE):
        with open(STATE, encoding="utf-8") as f:
            return json.load(f)
    return {}


def save_state(state):
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    tmp = STATE + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(state, f, ensure_ascii=False, indent=1)
    os.replace(tmp, STATE)


def chosen(clip, state):
    """返回这条语音当前该用哪个文件，以及是不是自己录的。"""
    take = os.path.join(HERE, "takes", clip + ".ogg")
    if state.get(clip, {}).get("use") == "mine" and os.path.exists(take):
        return take, True
    return os.path.join(HERE, "clips", clip + ".ogg"), False


def write_if_changed(path, data):
    if os.path.exists(path):
        with open(path, "rb") as f:
            if f.read() == data:
                return 0
    with open(path, "wb") as f:
        f.write(data)
    return 1


def assemble():
    """语音 + 对照表 -> 原工程。"""
    state, mine, written = load_state(), 0, 0
    items = load_manifest()
    for it in items:
        src, own = chosen(it["clip"], state)
        mine += own
        with open(src, "rb") as f:
            written += write_if_changed(os.path.join(PROJECT, "audio", it["clip"] + ".dat"), f.read())
    with open(os.path.join(HERE, "calls.gd"), "rb") as f:
        written += write_if_changed(os.path.join(PROJECT, "calls.gd"), f.read())
    return dict(total=len(items), mine=mine, ai=len(items) - mine, written=written)


def game_running():
    out = subprocess.run(["tasklist", "/FI", "IMAGENAME eq Liangshan.exe", "/NH"], capture_output=True, text=True,
                         errors="replace").stdout
    return "Liangshan.exe" in out


def pack():
    """原工程 -> 导出版游戏包（可选）。"""
    game = os.path.join(GAME_DIR, PCK)
    if not GAME_DIR or not os.path.exists(game):
        return None
    if game_running():
        raise RuntimeError("游戏正在运行，先把游戏关掉再应用")
    backup = os.path.join(GAME_DIR, BACKUP)
    if not os.path.exists(backup):
        shutil.copy2(game, backup)
    tmp = game + ".tmp"
    info = sync(PROJECT, backup, tmp)
    os.replace(tmp, game)
    return info


def apply():
    result = dict(project=assemble(), game=pack())
    state = load_state()
    state["_dirty"] = False
    save_state(state)
    return result


if __name__ == "__main__":
    print(json.dumps(apply(), ensure_ascii=False, indent=1))
