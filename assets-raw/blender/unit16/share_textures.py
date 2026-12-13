"""Use a single image per print or finish. Keep mesh accessors intact."""
import json,struct
from pathlib import Path
out=Path(__file__).resolve().parents[3]/'src/assets/unit16'
def externalise(path):
 data=path.read_bytes()
 size=struct.unpack_from('<I',data,12)[0]
 model=json.loads(data[20:20+size])
 views=model['bufferViews']
 raw=data[28+size:]
 removed=set()
 for image in model.get('images',[]):
  if 'bufferView' not in image:continue
  name=image['name']+('.jpg' if image['mimeType']=='image/jpeg' else '.png')
  assert (path.parent/name).is_file()
  removed.add(image['bufferView'])
  image.update(uri=name);del image['bufferView'],image['mimeType']
 if not removed:return
 buf=bytearray()
 clean=[]
 remap={}
 for i,v in enumerate(views):
  if i in removed:continue
  remap[i]=len(clean)
  pos=v.get('byteOffset',0)
  v['byteOffset']=len(buf)
  buf+=raw[pos:pos+v['byteLength']]
  buf+=b'\0'*(-len(buf)%4)
  clean.append(v)
 for a in model['accessors']:a['bufferView']=remap[a['bufferView']]
 model['bufferViews']=clean
 model['buffers'][0]['byteLength']=len(buf)
 doc=json.dumps(model,separators=(',',':')).encode()
 doc+=b' '*(-len(doc)%4)
 path.write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(doc)+len(buf),len(doc),b'JSON')+doc+struct.pack('<I4s',len(buf),b'BIN\0')+buf)
for path in out.glob('*.glb'):externalise(path)
