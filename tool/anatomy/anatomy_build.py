import json
import struct
import sys
from pathlib import Path

import numpy as np
import pyfqmr
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

SKIN_TRIANGLES = 26000
MUSCLE_TRIANGLES = 46000
DEEP_SHARE = 1.8
DEEP_FACING = -0.2
MUSCLE_MIN = 60
NO_GROUP = 255
CAVITY_GAIN = 2.2
GROIN_HALF_WIDTH = 6.0
GROIN_LOW = 62.0
GROIN_HIGH = 84.0
GROIN_BACK = -1.5
GROIN_PASSES = 600
GROUPS = [
    "chest", "back", "shoulders", "biceps", "triceps", "quadriceps",
    "glutes", "hamstrings", "calves", "abdominals", "adductors", "traps",
]


def read_obj(path):
    vertices, faces = [], []
    for line in open(path, encoding="latin-1"):
        if line.startswith("v "):
            vertices.append([float(x) for x in line.split()[1:4]])
        elif line.startswith("f "):
            ids = [int(p.split("/")[0]) for p in line.split()[1:]]
            for k in range(1, len(ids) - 1):
                faces.append([ids[0], ids[k], ids[k + 1]])
    v = np.asarray(vertices, dtype=np.float64)
    f = np.asarray(faces, dtype=np.int64) - 1
    v = np.stack([v[:, 0], v[:, 2], -v[:, 1]], axis=1) / 10.0
    return weld(v, f)


def weld(v, f):
    keys = np.round(v * 1000).astype(np.int64)
    _, first, inverse = np.unique(keys, axis=0, return_index=True, return_inverse=True)
    f = inverse.reshape(-1)[f]
    keep = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])
    return v[first], f[keep]


def area(v, f):
    return 0.5 * np.linalg.norm(np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), axis=1).sum()


def simplify(v, f, target):
    if len(f) <= target:
        return v, f
    s = pyfqmr.Simplify()
    s.setMesh(v, f)
    s.simplify_mesh(target_count=int(target), aggressiveness=5, preserve_border=True, verbose=False)
    v2, f2, _ = s.getMesh()
    return np.asarray(v2, dtype=np.float64), np.asarray(f2, dtype=np.int64)


def normals_of(v, f):
    n = np.zeros_like(v)
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    for k in range(3):
        np.add.at(n, f[:, k], fn)
    length = np.linalg.norm(n, axis=1, keepdims=True)
    return n / np.maximum(length, 1e-12)


def cavity_of(v, f, n):
    total = np.zeros_like(v)
    count = np.zeros(len(v))
    edge = np.zeros(len(v))
    for a, b in ((0, 1), (1, 2), (2, 0)):
        i, j = f[:, a], f[:, b]
        d = np.linalg.norm(v[i] - v[j], axis=1)
        for p, q in ((i, j), (j, i)):
            np.add.at(total, p, v[q])
            np.add.at(count, p, 1)
            np.add.at(edge, p, d)
    count = np.maximum(count, 1)
    lap = total / count[:, None] - v
    value = (lap * n).sum(axis=1) / np.maximum(edge / count, 1e-6)
    smooth = np.zeros(len(v))
    np.add.at(smooth, f.reshape(-1), np.repeat(value[f].mean(axis=1), 3))
    used = np.zeros(len(v))
    np.add.at(used, f.reshape(-1), 1)
    value = 0.5 * value + 0.5 * smooth / np.maximum(used, 1)
    return np.clip(value * CAVITY_GAIN, -1, 1)


def volume(v, f):
    return (v[f[:, 0]] * np.cross(v[f[:, 1]], v[f[:, 2]])).sum() / 6


def orient_outward(v, f):
    return f[:, [0, 2, 1]] if volume(v, f) < 0 else f


def outer_shell(v, f):
    n = len(v)
    e = np.concatenate([f[:, [0, 1]], f[:, [1, 2]]])
    graph = coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), shape=(n, n))
    _, labels = connected_components(graph, directed=False)
    faces = labels[f[:, 0]]
    best = max(np.unique(faces), key=lambda c: abs(volume(v, f[faces == c])))
    f = f[faces == best]
    used = np.unique(f)
    remap = np.full(n, -1)
    remap[used] = np.arange(len(used))
    return v[used], remap[f]


def superficial(v, f, skin_tree, skin_normals):
    _, nearest = skin_tree.query(v[f].mean(axis=1), k=6)
    outward = skin_normals[nearest].mean(axis=1)
    outward /= np.maximum(np.linalg.norm(outward, axis=1, keepdims=True), 1e-12)
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    fn /= np.maximum(np.linalg.norm(fn, axis=1, keepdims=True), 1e-12)
    f = f[(fn * outward).sum(axis=1) > DEEP_FACING]
    used = np.unique(f)
    remap = np.full(len(v), -1)
    remap[used] = np.arange(len(used))
    return v[used], remap[f]


def smooth_groin(v, f):
    floor = v[:, 1].min()
    cx = (v[:, 0].min() + v[:, 0].max()) / 2
    cz = (v[:, 2].min() + v[:, 2].max()) / 2
    x, y, z = v[:, 0] - cx, v[:, 1] - floor, v[:, 2] - cz
    region = (np.abs(x) < GROIN_HALF_WIDTH) & (y > GROIN_LOW) & (y < GROIN_HIGH) & (z > GROIN_BACK)
    edges = np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]])
    edges = np.concatenate([edges, edges[:, ::-1]])
    n = len(v)
    adjacency = coo_matrix((np.ones(len(edges)), (edges[:, 0], edges[:, 1])), shape=(n, n)).tocsr()
    adjacency.data[:] = 1
    degree = np.asarray(adjacency.sum(axis=1)).ravel()
    v = v.copy()
    for _ in range(GROIN_PASSES):
        mean = adjacency @ v / np.maximum(degree, 1)[:, None]
        v[region] = mean[region]
    return v


def build(source, chosen_path, out):
    chosen = json.load(open(chosen_path))
    parts = []
    for fid, (group, name) in chosen.items():
        v, f = read_obj(Path(source) / f"{fid}.obj")
        parts.append((group, name, v, f))

    skin = [p for p in parts if p[0] == "skin"]
    muscles = [p for p in parts if p[0] != "skin"]
    areas = np.array([area(v, f) for _, _, v, f in muscles])
    budget = MUSCLE_TRIANGLES * areas / areas.sum()

    meshes = []
    for _, _, v, f in skin:
        v, f = outer_shell(v, f)
        v, f = simplify(v, f, SKIN_TRIANGLES)
        v = smooth_groin(v, f)
        f = orient_outward(v, f)
        meshes.append((NO_GROUP, 0, v, f))
    skin_v, skin_f = meshes[0][2], meshes[0][3]
    skin_tree = cKDTree(skin_v)
    skin_normals = normals_of(skin_v, skin_f)
    for (group, name, v, f), target in zip(muscles, budget):
        v, f = simplify(v, f, max(MUSCLE_MIN, target * DEEP_SHARE))
        f = orient_outward(v, f)
        v, f = superficial(v, f, skin_tree, skin_normals)
        code = NO_GROUP if group == "none" else GROUPS.index(group)
        meshes.append((code, 255, v, f))

    skin_v = meshes[0][2]
    floor = skin_v[:, 1].min()
    cx = (skin_v[:, 0].min() + skin_v[:, 0].max()) / 2
    cz = (skin_v[:, 2].min() + skin_v[:, 2].max()) / 2
    shift = np.array([cx, floor, cz])

    positions, normals, groups, weights, cavity, indices = [], [], [], [], [], []
    base = 0
    for code, weight, v, f in meshes:
        v = v - shift
        n = normals_of(v, f)
        positions.append(v)
        normals.append(n)
        groups.append(np.full(len(v), code, dtype=np.uint8))
        weights.append(np.full(len(v), weight, dtype=np.uint8))
        cavity.append(cavity_of(v, f, n))
        indices.append(f + base)
        base += len(v)

    positions = np.concatenate(positions).astype("<f4")
    normals = np.clip(np.round(np.concatenate(normals) * 127), -127, 127).astype(np.int8)
    groups = np.concatenate(groups)
    weights = np.concatenate(weights)
    cavity = np.clip(np.round(np.concatenate(cavity) * 127), -127, 127).astype(np.int8)
    indices = np.concatenate(indices).astype("<u2").reshape(-1)
    assert base < 65535, base

    blob = bytearray(struct.pack("<4sIII", b"ANAT", 1, base, len(indices)))
    blob.append(len(GROUPS))
    for name in GROUPS:
        blob.append(len(name))
        blob += name.encode()
    while len(blob) % 4:
        blob.append(0)
    blob += positions.tobytes()
    blob += normals.tobytes()
    blob += groups.tobytes()
    blob += weights.tobytes()
    blob += cavity.tobytes()
    while len(blob) % 2:
        blob.append(0)
    blob += indices.tobytes()
    Path(out).write_bytes(bytes(blob))
    height = positions[:, 1].max() - positions[:, 1].min()
    print(f"{base} vertices, {len(indices) // 3} triangles, height {height:.1f} cm, {len(blob) // 1024} KB")


if __name__ == "__main__":
    build(sys.argv[1], sys.argv[2], sys.argv[3])
