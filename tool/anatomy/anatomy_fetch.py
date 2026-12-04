import struct, sys, zlib, os, json, urllib.request
from concurrent.futures import ThreadPoolExecutor

URL = "https://dbarchive.biosciencedbc.jp/data/bodyparts3d/20110915/BodyParts3D_3.0_obj_99.zip"
OUT = sys.argv[1]


def get(start, end):
    req = urllib.request.Request(URL, headers={"Range": f"bytes={start}-{end}"})
    for _ in range(5):
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                return r.read()
        except Exception as e:
            err = e
    raise err


def index():
    path = os.path.join(OUT, "index.json")
    if os.path.exists(path):
        return json.load(open(path))
    size = 134113358
    tail = get(size - 65536, size - 1)
    i = tail.rfind(b"PK\x05\x06")
    cd_size, cd_off = struct.unpack("<II", tail[i + 12:i + 20])
    cd = get(cd_off, cd_off + cd_size - 1)
    entries = {}
    p = 0
    while p < len(cd) and cd[p:p + 4] == b"PK\x01\x02":
        method, = struct.unpack("<H", cd[p + 10:p + 12])
        csize, usize = struct.unpack("<II", cd[p + 20:p + 28])
        nlen, elen, clen = struct.unpack("<HHH", cd[p + 28:p + 34])
        off, = struct.unpack("<I", cd[p + 42:p + 46])
        name = cd[p + 46:p + 46 + nlen].decode()
        entries[name] = [off, csize, usize, method]
        p += 46 + nlen + elen + clen
    json.dump(entries, open(path, "w"))
    return entries


def fetch(name, meta):
    off, csize, usize, method = meta
    dest = os.path.join(OUT, "obj", name.replace(chr(92),"/").split("/")[-1])
    if os.path.exists(dest) and os.path.getsize(dest) == usize:
        return
    head = get(off, off + 29)
    nlen, elen = struct.unpack("<HH", head[26:30])
    start = off + 30 + nlen + elen
    data = get(start, start + csize - 1)
    raw = zlib.decompress(data, -15) if method == 8 else data
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    open(dest, "wb").write(raw)


if __name__ == "__main__":
    entries = index()
    wanted = set(json.load(open(sys.argv[2])))
    todo = {n: m for n, m in entries.items() if n.replace(chr(92),"/").split("/")[-1].split(".")[0] in wanted}
    print(len(entries), "entries;", len(todo), "wanted;", sum(m[1] for m in todo.values()) // 1024, "KB")
    with ThreadPoolExecutor(12) as ex:
        list(ex.map(lambda kv: fetch(*kv), todo.items()))
    print("done")
