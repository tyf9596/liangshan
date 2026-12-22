"""把原工程里的脚本和语音同步进 Godot 4.4 的 PCK（格式 v2），不需要打开 Godot 重新导出。

用法: python repack_pck.py <工程目录> <底包.pck> <输出.pck>
同步范围: 工程根目录的 *.gd 和 audio/*.dat（这两类在包里是原样存放的）。
图片、场景、字体改了的话，仍然要在 Godot 里重新导出。
"""
import hashlib
import os
import struct
import sys

ALIGN = 32


def read_dir(f):
    assert f.read(4) == b"GDPC", "不是 Godot PCK"
    ver, maj, mnr, pat, flags = struct.unpack("<5I", f.read(20))
    assert ver == 2 and flags == 0, f"只支持未加密的 v2 包 (ver={ver} flags={flags})"
    base = struct.unpack("<Q", f.read(8))[0]
    f.read(64)
    files = []
    for _ in range(struct.unpack("<I", f.read(4))[0]):
        n = struct.unpack("<I", f.read(4))[0]
        path = f.read(n).rstrip(b"\0").decode("utf-8")
        ofs, size = struct.unpack("<QQ", f.read(16))
        md5 = f.read(16)
        fl = struct.unpack("<I", f.read(4))[0]
        files.append([path, base + ofs, size, fl, md5])
    return (maj, mnr, pat), files


def pad(n, a):
    return (a - n % a) % a


def project_files(project):
    new = {}
    for name in sorted(os.listdir(project)):
        if name.endswith(".gd"):
            with open(os.path.join(project, name), "rb") as f:
                new[name] = f.read()
    audio = os.path.join(project, "audio")
    for name in sorted(os.listdir(audio)):
        if name.endswith(".dat"):
            with open(os.path.join(audio, name), "rb") as f:
                new["audio/" + name] = f.read()
    return new


def sync(project, base_pck, out_pck):
    new = project_files(project)
    with open(base_pck, "rb") as f:
        godot, files = read_dir(f)
        old_md5 = {p: m for p, _, _, _, m in files}
        entries = [(p, new.get(p), o, s, fl) for p, o, s, fl, _ in files]
        added = sorted(set(new) - set(old_md5))
        entries += [(p, new[p], 0, len(new[p]), 0) for p in added]

        names, dir_size = [], 0
        for p, *_ in entries:
            raw = p.encode("utf-8")
            raw += b"\0" * pad(len(raw), 4)
            names.append(raw)
            dir_size += 4 + len(raw) + 8 + 8 + 16 + 4
        base = 4 + 20 + 8 + 64 + 4 + dir_size
        base += pad(base, ALIGN)

        metas, ofs = [], 0
        for p, data, o, s, fl in entries:
            if data is None:
                f.seek(o)
                data = f.read(s)
            metas.append((ofs, len(data), hashlib.md5(data).digest(), fl, data))
            ofs += len(data) + pad(len(data), ALIGN)

    with open(out_pck, "wb") as out:
        out.write(b"GDPC" + struct.pack("<5I", 2, *godot, 0) + struct.pack("<Q", base) + b"\0" * 64)
        out.write(struct.pack("<I", len(entries)))
        for raw, (o, s, md5, fl, _) in zip(names, metas):
            out.write(struct.pack("<I", len(raw)) + raw + struct.pack("<QQ", o, s) + md5 + struct.pack("<I", fl))
        out.write(b"\0" * (base - out.tell()))
        for o, s, md5, fl, data in metas:
            assert out.tell() == base + o
            out.write(data + b"\0" * pad(s, ALIGN))
    changed = [p for p in new if p in old_md5 and hashlib.md5(new[p]).digest() != old_md5[p]]
    return dict(files=len(entries), changed=len(changed), added=len(added), size=os.path.getsize(out_pck))


if __name__ == "__main__":
    print(sync(sys.argv[1], sys.argv[2], sys.argv[3]))
