"""Neue Uploads aus /mnt/user-data/uploads nach /home/claude/packs entpacken und Katalog neu bauen.
Aufruf: python3 -I tools/assetlib_sync.py   (benötigt: pip install --break-system-packages libarchive-c)"""
import os, sys, zipfile, re, subprocess
import libarchive
UP='/mnt/user-data/uploads'; OUT='/home/claude/packs'
os.makedirs(OUT, exist_ok=True)
done=[];fail=[]
for f in sorted(os.listdir(UP)):
    if not re.search(r'\.(zip|rar|7z)$', f, re.I): continue
    name=re.sub(r'^[0-9a-f]{8}-','',f)
    name=re.sub(r'\.(zip|rar|7z)$','',name,flags=re.I)
    name=re.sub(r'\.png$','',name)
    d=os.path.join(OUT,name)
    if os.path.isdir(d) and os.listdir(d): continue
    os.makedirs(d,exist_ok=True)
    try:
        if f.lower().endswith('.zip'):
            with zipfile.ZipFile(os.path.join(UP,f)) as z: z.extractall(d)
        else:
            with libarchive.file_reader(os.path.join(UP,f)) as a:
                for e in a:
                    if e.isdir: continue
                    p=os.path.normpath(os.path.join(d,e.pathname))
                    if not p.startswith(d): continue
                    os.makedirs(os.path.dirname(p),exist_ok=True)
                    with open(p,'wb') as o:
                        for b in e.get_blocks(): o.write(b)
        done.append(name)
    except Exception as e:
        fail.append((f,str(e)[:80]))
print(len(done),'neu entpackt');print('FAIL',fail)

subprocess.run([sys.executable,os.path.join(os.path.dirname(os.path.abspath(__file__)),'assetlib.py'),'build'])
