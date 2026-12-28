"""Convert local Tripo Rig v3 GLBs to the street rig's metres, +Z forward and joint names."""
import json
import math
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[1]
HEIGHT = dict(player=1.76, yang_ziwen=1.75, shen_qinghe=1.68, qiao_ya=1.64, sun_wenwen=1.68)
NAMES = {"Hip":"Hips", "Waist":"Spine", "Spine01":"Spine1", "Spine02":"Spine2", "NeckTwist01":"Neck"}
for prefix, side in (("L_", "Left"), ("R_", "Right")):
    for source, target in zip("Thigh Calf Foot ToeBase Clavicle Upperarm Forearm Hand".split(),
                              "UpLeg Leg Foot ToeBase Shoulder Arm ForeArm Hand".split()):
        NAMES[prefix+source] = side+target
    for finger in ("Thumb", "Index", "Mid", "Ring", "Pinky"):
        for i in "123":
            NAMES[prefix+finger+i] = side+"Hand"+("Middle" if finger=="Mid" else finger)+i


def fit_apron(doc, binary, attrs, names):
    """Keep the lower wrap with the advancing thigh, removing stray hand weights."""
    def offset(attr, i, fmt):
        a = doc["accessors"][attrs[attr]]
        v = doc["bufferViews"][a["bufferView"]]
        return v.get("byteOffset",0)+a.get("byteOffset",0)+i*v.get("byteStride",struct.calcsize(fmt))

    def smooth(t):
        t = min(1.,max(0.,t))
        return t*t*(3.-2.*t)

    assert doc["accessors"][attrs["JOINTS_0"]]["componentType"] == 5121
    for i in range(doc["accessors"][attrs["POSITION"]]["count"]):
        pos = offset("POSITION",i,"<3f")
        x,y,z = struct.unpack_from("<3f",binary,pos)
        if not (.52 < y < .94 and abs(x)<.24):
            continue
        ji = offset("JOINTS_0",i,"4B")
        wi = offset("WEIGHTS_0",i,"<4f")
        weights = {}
        for j,w in zip(struct.unpack_from("4B",binary,ji),struct.unpack_from("<4f",binary,wi)):
            if w and "Hand" not in names[j]:
                weights[j] = weights.get(j,0.)+w
        # The trousers under the apron sit further back. Preserve knee flexion there.
        blend = smooth((abs(z)-.077)/.016)*smooth((.92-y)/.13)
        left = smooth((x+.051)/.102)
        for j in weights:
            weights[j] *= 1.-blend
        for bone,fraction in (("RightUpLeg",1.-left),("LeftUpLeg",left)):
            j = names.index(bone)
            weights[j] = weights.get(j,0.)+fraction*blend
        top = sorted(weights.items(),key=lambda pair:-pair[1])[:4]
        total = sum(w for j,w in top)
        if total:
            top += [(0,0.)]*(4-len(top))
            struct.pack_into("4B",binary,ji,*(j for j,w in top))
            struct.pack_into("<4f",binary,wi,*(w/total for j,w in top))


def convert(path, destination, height):
    raw = path.read_bytes()
    size, tag = struct.unpack_from("<I4s", raw, 12)
    assert tag == b'JSON' and raw[24+size:28+size] == b'BIN\0'
    doc = json.loads(raw[20:20+size])
    binary = bytearray(raw[28+size:])
    assert len(doc["skins"]) == len(doc["meshes"]) == 1 and not doc.get("animations")
    nodes = doc["nodes"]
    assert set(NAMES).issubset(node["name"] for node in nodes)
    for node in nodes:
        node["name"] = NAMES.get(node["name"], node["name"])
        if "translation" in node:
            node["translation"] = [v*height for v in node["translation"]]
        if node["name"] == "BoneRoot":
            x,y,z,w = node["rotation"]
            node["rotation"] = [v/math.sqrt(2) for v in (x-z, y-w, z+x, w+y)]
            x,y,z = node["translation"]
            node["translation"] = [-z,y,x]
    primitive, = doc["meshes"][0]["primitives"]
    attrs = primitive["attributes"]
    assert "JOINTS_0" in attrs and "WEIGHTS_0" in attrs and "TANGENT" not in attrs

    def transform(index, fmt, fn):
        acc = doc["accessors"][index]
        view = doc["bufferViews"][acc["bufferView"]]
        offset = view.get("byteOffset",0)+acc.get("byteOffset",0)
        assert acc["componentType"] == 5126
        for i in range(acc["count"]):
            pos = offset+i*view.get("byteStride",struct.calcsize(fmt))
            struct.pack_into(fmt,binary,pos,*fn(*struct.unpack_from(fmt,binary,pos)))

    transform(attrs["POSITION"], "<3f", lambda x,y,z: (-z*height,y*height,x*height))
    transform(attrs["NORMAL"], "<3f", lambda x,y,z: (-z,y,x))
    bounds = doc["accessors"][attrs["POSITION"]]
    low, high = bounds["min"], bounds["max"]
    bounds["min"] = [v*height for v in (-high[2],low[1],low[0])]
    bounds["max"] = [v*height for v in (-low[2],high[1],high[0])]
    # Inverse bind matrices are column major. Right multiply by inverse yaw.
    def inverse_bind(*m):
        return [-v for v in m[8:12]]+list(m[4:8])+list(m[:4])+[v*height for v in m[12:15]]+[1.]
    transform(doc["skins"][0]["inverseBindMatrices"],"<16f",inverse_bind)
    if destination.stem in ("yang_ziwen","sun_wenwen"):
        fit_apron(doc,binary,attrs,[nodes[j]["name"] for j in doc["skins"][0]["joints"]])
    data = json.dumps(doc,separators=(",",":")).encode()
    data += b" "*(-len(data)%4)
    destination.write_bytes(struct.pack("<4sIII4s",b"glTF",2,28+len(data)+len(binary),len(data),b"JSON")
                            +data+struct.pack("<I4s",len(binary),b"BIN\0")+binary)
    print(destination.name,len(doc["skins"][0]["joints"]),doc["accessors"][primitive["indices"]]["count"]//3)

if __name__ == "__main__":
    out = ROOT/"street/avatars/h35"
    out.mkdir(exist_ok=True)
    for key, height in HEIGHT.items():
        source, = (ROOT/"review/h35"/key).glob("tripo-out/*/model.glb")
        convert(source,out/(key+".glb"),height)
