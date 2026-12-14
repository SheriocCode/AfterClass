"""Inspect embedded glTF buffers without unpacking or modifying any assets."""
from pathlib import Path
from struct import unpack_from
import json,sys
for fname in sys.argv[1:]:
    b=Path(fname).read_bytes()
    n=unpack_from('<I',b,12)[0]
    model=json.loads(b[20:20+n])
    blen=lambda i:model['bufferViews'][i]['byteLength']
    print(fname,len(b))
    def prim(p):
        return model['accessors'][p['indices']]['count']//3
    for m in model['meshes']:
        print(' ',m['name'],len(m['primitives']),sum(prim(p) for p in m['primitives']))
    print('triangles',sum(prim(p) for m in model['meshes'] for p in m['primitives']))
    for im in model.get('images',[]):
        print(' ',im.get('name'),im.get('mimeType'),blen(im['bufferView']))
