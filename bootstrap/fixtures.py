"""Operator only. Materialize a new blinded version, never overwrite a cohort."""
import hashlib, json, os, random, secrets, shutil, subprocess, sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]
os.chdir(root)
os.umask(0o077)
dest = Path('datasets/held-out') / sys.argv[1]
dest.mkdir(parents=True)
seed = int(sys.argv[2]) if len(sys.argv)>2 else secrets.randbits(96)
rng = random.Random(seed)
image = subprocess.check_output(['docker','image','inspect','--format','{{.Id}}','case13-oracle:59cc6c2'],text=True).strip()
os.environ['ORACLE_IMAGE'] = image
meta = dict(seed=seed, image=image, python=sys.version, clock='2022071800000000',
            parm='2022071800', revision='59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e', cases=[])
(dest/'seed.txt').write_text(str(seed)+'\n')

def replace(folder, name, idx, offset, value):
    f=folder/(name+'.txt')
    rows=f.read_bytes().splitlines()
    row=rows[idx]
    rows[idx]=row[:offset]+value+row[offset+len(value):]
    if len(row)!=len(rows[idx]):raise ValueError(name)
    f.write_bytes(b''.join(r+b'\n' for r in rows))

def run(*cmd):
    subprocess.run(cmd, check=True, timeout=180)

def repeat(case,cmd):
    for version in ['expected','repeat']:
        run(*cmd(version))
    run('diff','-qr','-x','.DS_Store',case/'expected',case/'repeat')
    shutil.rmtree(case/'repeat')
    meta['cases'].append(str(case.relative_to(dest)))

def hashes(d):
    return {str(f.relative_to(d)):hashlib.sha256(f.read_bytes()).hexdigest()
            for f in sorted(d.rglob('*')) if f.is_file() and f.name!=".DS_Store"}

for split in ['audit','final']:
    for kind in ['fractions','credits']:
        case=dest/split/kind
        source=case/'input'
        shutil.copytree('datasets/public/posting',source,ignore=shutil.ignore_patterns('.DS_Store'))
        for i in rng.sample(range(300),12):
            cents=rng.randint(1,25000)
            sign=b'ABCDEFGHI' if kind=='fractions' else b'JKLMNOPQR'
            field=f'{cents:010}'.encode()+bytes([rng.choice(sign)])
            replace(source,'DALYTRAN',i,132,field)
        for name,start in [('CARDFILE',30),('CUSTFILE',9)]:
            replace(source,name,rng.randrange(50),start,f'CASE{rng.randrange(100000):05}'.encode())
        # Swap two valid customer IDs while retaining account and card keys.
        i,j=rng.sample(range(50),2)
        rows=(source/'XREFFILE.txt').read_bytes().splitlines()
        replace(source,'XREFFILE',i,16,rows[j][16:25])
        replace(source,'XREFFILE',j,16,rows[i][16:25])
        repeat(case,lambda v:[sys.executable,'oracle/pipeline.py',case/v,source])
        if len(list((case/'expected').glob('CB*/RC.txt')))!=10:raise ValueError('incomplete')
    # Exercise an abnormal lookup and a single-row report independently.
    for key,prog,folder in [('missing','CBACT04C','interest-in'),('one','CBTRN03C','report-in')]:
        case=dest/split/key
        source=case/'input'
        shutil.copytree(dest/split/'fractions'/'expected'/folder,source)
        f=source/('XREFFILE.txt' if key=='missing' else 'TRANFILE.txt')
        rows=f.read_bytes().splitlines()
        if key=='missing':rows.pop(rng.randrange(len(rows)))
        else:rows=[rng.choice(rows)]
        f.write_bytes(b''.join(row+b'\n' for row in rows))
        for version in ['expected','repeat']:
            out=case/version
            rc=subprocess.run(['oracle/run-cobol.sh',prog,'--input',source,'--output',out],timeout=60).returncode
            if rc!=(16 if key=='missing' else 0) or int((out/'RC.txt').read_text())!=rc:raise ValueError(key)
        run('diff','-qr','-x','.DS_Store',case/'expected',case/'repeat')
        shutil.rmtree(case/'repeat')
        meta['cases'].append(str(case.relative_to(dest)))
meta['files']=hashes(dest)
meta['generator']=hashlib.sha256(Path(__file__).read_bytes()).hexdigest()
(dest/'manifest.json').write_text(json.dumps(meta,indent=2)+'\n')
print('PASS',len(meta['cases']),'paired cases',len(meta['files']),'files')
