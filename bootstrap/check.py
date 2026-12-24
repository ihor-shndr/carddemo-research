"""Offline E1 preflight. No credentials, model calls or target implementation."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
os.chdir(root)
w = root.parent / "repos/carddemo-inputs"
legacy = root.parent / "repos/aws-mainframe-modernization-carddemo"
target = root.parent / "repos/carddemo-modernized"
data = Path("datasets/held-out") / (sys.argv[1] if len(sys.argv)>1 else "e1")

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def require(ok, message):
    if not ok:
        raise SystemExit(message)

def docker_id(tag):
    return subprocess.check_output(["docker","image","inspect","--format","{{.Id}}",tag],text=True).strip()

def files(folder):
    return {str(p.relative_to(folder)):sha(p) for p in sorted(folder.rglob("*")) if ".git" not in p.parts and p.is_file() and p.name!=".DS_Store"}

def check():
    manifest=json.loads((data/"manifest.json").read_text())
    require(manifest["generator"]==sha(Path("bootstrap/fixtures.py")), "Generator changed")
    require(manifest["image"]==docker_id("case13-oracle:59cc6c2"), "Oracle image changed")
    private=files(data)
    private.pop("manifest.json")
    require(private==manifest["files"], "Frozen private cases changed")
    require(len(manifest['cases'])==8, "Unexpected number of cases")
    for split in ("audit","final"):
        for name in ("fractions","credits"):
            require(len(list((data/split/name/"expected").glob("CB*/RC.txt")))==10, "Incomplete cohort")
    for name in ("fractions","credits","one","missing"):
        require(files(data/"audit"/name/"input")!=files(data/"final"/name/"input"),"Overlapping case inputs")
    require((w/'image.id').read_text().strip()==manifest['image'],'Public oracle image changed')
    require(files(w/'samples')==files(Path('datasets/public')), "Public examples changed")
    require(sha(w/'instructions/migration-brief.md')==sha(Path('prompts/migration-brief.md')), "Brief changed")
    subprocess.run(["git","-C",target,"check-ignore","-q","legacy/carddemo"],check=True)
    require(files(target)==files_initial(), "Target is no longer pristine")
    listed={line.split('  ',1)[1]:line.split('  ',1)[0] for line in (w/'public.sha256').read_text().splitlines()}
    actual={f'{name}/{key}':val for name in ['legacy','runtime','samples','instructions'] for key,val in files(legacy if name=='legacy' else w/name).items()}
    require(actual==listed, "Public inputs changed")
    for folder,rev in [(legacy,manifest["revision"]),(target,json.loads(Path("bootstrap/run-template.json").read_text())["target_base"])]:
        require(subprocess.check_output(["git","-C",folder,"rev-parse","HEAD"],text=True).strip()==rev,"Checkout changed")
        subprocess.run(["git","-C",folder,"diff","--quiet","HEAD","--"],check=True)
    for folder in (w,legacy,target):
        require(not any(p.is_symlink() for p in folder.rglob('*') if '.git' not in p.parts), "Unexpected symlink")
    require(sum(k.lower().endswith('.cbl') for k in files(legacy))==44, "Incomplete source")
    subprocess.run(['git','check-ignore','-q',str(data/'manifest.json')],check=True)
    print('PASS: frozen cases, public inputs, clean checkouts')
    import tempfile
    with tempfile.TemporaryDirectory(dir=root/'runs') as scratch:
        d=Path(scratch)/'public-cycle'
        subprocess.run([sys.executable,w/'runtime/pipeline.py',d],check=True)
        require(len(list(d.glob('CB*/RC.txt')))==10,'Incomplete public cycle')
        for name,ref in [('CBTRN02C','CBTRN02C'),('CBACT04C','CBACT04C-after-CBTRN02C')]:
            require(files(d/name)==files(Path('oracle/reference')/ref),'Reference mismatch: '+name)
    print('PASS: ten public COBOL runs and two reference comparisons. No agent started.')

def files_initial():
    rev=json.loads(Path("bootstrap/run-template.json").read_text())["target_base"]
    return {name:hashlib.sha256(subprocess.check_output(
        ["git","-C",target,"show",f"{rev}:{name}"])).hexdigest()
        for name in ("README.md",".gitignore")}

if __name__=="__main__":
    check()
