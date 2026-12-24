#!/usr/bin/env python3
"""Run a single isolated cycle. No Java or model calls."""
import sys, subprocess, shutil
from pathlib import Path
root=Path(__file__).resolve().parent
base=Path(sys.argv[1]).resolve()
base.mkdir(parents=True)
seed=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else root.parent/'datasets/public/posting'
def run(name,inputs):
    subprocess.run([str(root/'run-cobol.sh'),name,'--input',str(inputs),'--output',str(base/name)],check=True)
    return base/name
def read(folder,name,width):
    rows=(folder/(name+'.txt')).read_bytes().splitlines()
    if any(len(r)!=width for r in rows):raise ValueError(name)
    return rows
def write(folder,name,rows):
    (folder/(name+'.txt')).write_bytes(b''.join(r+b'\n' for r in rows))
def copy(dst,folder,*names):
    for name in names:shutil.copyfile(folder/(name+'.txt'),dst/(name+'.txt'))
for name in ['CBACT02C','CBCUS01C','CBACT03C','CBTRN01C']:
    run(name,seed)
post=run('CBTRN02C',seed)
interest=base/'interest-in';interest.mkdir()
copy(interest,post,'ACCTFILE','TCATBALF')
copy(interest,seed,'XREFFILE')
copy(interest,root.parent/'datasets/public/stock','DISCGRP')
calc=run('CBACT04C',interest)
run('CBACT01C',calc)
master=base/'master';master.mkdir()
copy(master,calc,'ACCTFILE')
copy(master,seed,'CARDFILE','XREFFILE','CUSTFILE')
rows=sorted(read(post,'TRANFILE',350)+read(calc,'TRANSACT',350),key=lambda r:r[:16])
if len(set(r[:16] for r in rows))!=len(rows):raise ValueError('duplicate TRAN-ID')
write(master,'TRANSACT',rows)
report=base/'report-in';report.mkdir()
copy(report,seed,'TRANTYPE','TRANCATG','DATEPARM')
shutil.copyfile(seed/'XREFFILE.txt',report/'CARDXREF.txt')
date,=read(report,'DATEPARM',80)
write(report,'TRANFILE',sorted((r for r in rows if date[:10]<=r[304:314]<=date[11:21]),key=lambda r:r[262:278]))
errors=[]
for name,folder in [('CBTRN03C',report),('CBEXPORT',master),('CBIMPORT',base/'CBEXPORT')]:
    try:run(name,folder)
    except subprocess.CalledProcessError:errors.append(name)
if errors:sys.exit(str(errors))
