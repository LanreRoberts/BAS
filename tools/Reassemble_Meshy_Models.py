#!/usr/bin/env python3
"""Reassemble Meshy archives split into independent ZIP uploads. Run beside all downloaded ZIPs."""
from pathlib import Path
import zipfile,json,hashlib,io,sys
root=Path(sys.argv[1]) if len(sys.argv)>1 else Path('.')
dest=root/'Restored_Models';dest.mkdir(exist_ok=True)
groups={}
for p in root.glob('*.zip'):
    with zipfile.ZipFile(p) as z:
        if 'split_manifest.json' not in z.namelist():
            for n in z.namelist():
                if n.lower().endswith(('.glb','.obj','.usdz')) and '/' not in n:
                    target=dest/n
                    target.write_bytes(z.read(n))
                    print('Extracted',target)
            continue
        m=json.loads(z.read('split_manifest.json'))
        g=groups.setdefault(m['archive'],{'manifest':m,'parts':{}})
        g['parts'][m['part']]=z.read('archive_chunk.bin')
for name,g in groups.items():
    m=g['manifest'];n=m['total_parts'];missing=set(range(1,n+1))-g['parts'].keys()
    if missing: print('Missing parts for',name,sorted(missing));continue
    archive=b''.join(g['parts'][i] for i in range(1,n+1))
    assert hashlib.sha256(archive).hexdigest()==m['archive_sha256'],name
    with zipfile.ZipFile(io.BytesIO(archive)) as z:
        assert z.testzip() is None
        filename=m['original_name'];payload=z.read(filename)
        assert hashlib.sha256(payload).hexdigest()==m['original_sha256'],filename
        target=dest/filename;target.write_bytes(payload)
        print('Restored and verified',target)
print('Finished.')
