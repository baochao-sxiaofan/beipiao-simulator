"""Run after godot --headless --script tools/bake_h35.gd. Preserve embedded textures."""
import json
import struct
from zipfile import ZipFile, ZIP_DEFLATED
from prepare_h35 import ROOT, HEIGHT

folder = ROOT / "review/h35"
output = folder / "animated"
output.mkdir(exist_ok=True)


def bake(key):
    raw = (ROOT / "street/avatars/h35" / (key+".glb")).read_bytes()
    size, = struct.unpack_from("<I",raw,12)
    doc = json.loads(raw[20:20+size])
    binary = bytearray(raw[28+size:])
    nodes = {node['name']:i for i,node in enumerate(doc['nodes'])}
    clips = json.loads((folder/key/"motion.json").read_text())
    doc["animations"] = []

    def append(values, width):
        blob = struct.pack("<%df"%len(values),*values)
        acc = dict(bufferView=len(doc["bufferViews"]),componentType=5126,
                   count=len(values)//width,type={1:"SCALAR",3:"VEC3",4:"VEC4"}[width])
        if width==1:
            acc.update(min=[0.0],max=[values[-1]])
        doc["bufferViews"].append(dict(buffer=0,byteOffset=len(binary),byteLength=len(blob)))
        binary.extend(blob)
        doc["accessors"].append(acc)
        return len(doc["accessors"])-1

    for name,clip in clips.items():
        channels,samplers = [],[]
        doc["animations"].append(dict(name=name,channels=channels,samplers=samplers))
        frames = len(next(iter(clip["tracks"].values())))
        clock = append([i*clip["duration"]/(frames-1) for i in range(frames)],1)
        for bone,track in clip["tracks"].items():
            assert len(track)==frames
            for path,offset,width in [("translation",0,3),("rotation",3,4)]:
                values = []
                for row in track:
                    chunk = row[offset:offset+width]
                    if width==4 and values and sum(a*b for a,b in zip(values[-4:],chunk))<0:
                        chunk = [-v for v in chunk]
                    values.extend(chunk)
                channels.append(dict(sampler=len(samplers),target=dict(node=nodes[bone],path=path)))
                samplers.append(dict(input=clock,output=append(values,width),interpolation="LINEAR"))
    doc["buffers"][0]["byteLength"] = len(binary)
    data = json.dumps(doc,separators=(",",":")).encode()
    data += b" "*(-len(data)%4)
    path = output/(key+".glb")
    path.write_bytes(struct.pack("<4sIII4s",b"glTF",2,28+len(data)+len(binary),len(data),b"JSON")
                     +data+struct.pack("<I4s",len(binary),b"BIN\0")+binary)
    return path


with ZipFile(folder/"H35-characters.zip","w",compression=ZIP_DEFLATED) as archive:
    for key in HEIGHT:
        path = bake(key)
        archive.write(path,path.name)
        print(path.name,path.stat().st_size)
