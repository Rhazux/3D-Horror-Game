"""Keep the embedded .blend self-contained; use shared, byte-identical textures in game GLBs."""
from pathlib import Path
import struct,json,hashlib,os
def share(directory):
 directory=Path(directory);tex=directory.parents[1]/'textures'
 stats=[]
 for p in sorted(directory.glob('*.glb')):
  old=p.read_bytes();jlen=struct.unpack_from('<I',old,12)[0]
  j=json.loads(old[20:20+jlen])
  images=j.get('images',[])
  if not images or not any('bufferView' in im for im in images):continue
  assert not j.get('extensionsUsed') and len(j['buffers'])==1
  payload=old[28+jlen:];views=j['bufferViews'];drop=set()
  for im in images:
   idx=im.pop('bufferView');drop.add(idx);v=views[idx];offset=v.get('byteOffset',0);data=payload[offset:offset+v['byteLength']]
   assert im.pop('mimeType')=='image/png' and data.startswith(b'\x89PNG')
   orig=tex/(im['name']+'.png')
   if not(orig.is_file() and orig.read_bytes()==data):
    orig=tex/('field_equipment_'+hashlib.sha256(data).hexdigest()[:16]+'.png')
    if not orig.exists():orig.write_bytes(data)
    assert orig.read_bytes()==data
   im['uri']=os.path.relpath(orig,directory).replace(os.sep,'/')
  remap={};buf=bytearray();new_views=[]
  for i,v in enumerate(views):
   if i in drop:continue
   remap[i]=len(new_views);off=v.get('byteOffset',0);buf.extend(b'\0'*(-len(buf)%4));v['byteOffset']=len(buf);buf.extend(payload[off:off+v['byteLength']]);new_views.append(v)
  for acc in j['accessors']:
   assert 'sparse' not in acc
   if 'bufferView' in acc:acc['bufferView']=remap[acc['bufferView']]
  j['bufferViews']=new_views;j['buffers'][0]['byteLength']=len(buf)
  buf.extend(b'\0'*(-len(buf)%4));raw=json.dumps(j,separators=(',',':'),ensure_ascii=False).encode('utf8');raw+=b' '*(-len(raw)%4)
  blob=struct.pack('<4sII',b'glTF',2,28+len(raw)+len(buf))+struct.pack('<I4s',len(raw),b'JSON')+raw+struct.pack('<I4s',len(buf),b'BIN\0')+buf
  p.write_bytes(blob);stats.append((p.name,len(old),len(blob)))
 return stats
if __name__=='__main__':
 import sys
 print(share(sys.argv[-1]))
