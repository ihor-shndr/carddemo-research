"""Reproduce the end-of-file discrepancy on the saved sample."""
from pathlib import Path
import subprocess,sys,shutil,re
root=Path(__file__).resolve().parent
d=Path(sys.argv[1]).resolve()
def cents(row):
    a=row[132:143].decode('ascii')
    i='{ABCDEFGHI}JKLMNOPQR'.index(a[-1])
    return (int(a[:-1])*10+i%10)*(1 if i<10 else -1)
rows=(d/'report-in/TRANFILE.txt').read_bytes().splitlines()
for case,records in [('full',rows),('single',rows[-1:]),('twice',rows[-2:])]:
    if case=='full':dest=d/'CBTRN03C'
    else:
        src=d/(case+'-in')
        dest=d/case
        shutil.copytree(d/'report-in',src)
        (src/'TRANFILE.txt').write_bytes(b''.join(r+b'\n' for r in records))
        subprocess.run([str(root/'run-cobol.sh'),'CBTRN03C','--input',str(src),'--output',str(dest)],check=True)
    report=(dest/'TRANREPT.bin').read_bytes()
    value=re.search(rb'Grand Total[. ]+([+-]) *([0-9,.]+)',report)
    actual=int(value[1]+value[2].replace(b',',b'').replace(b'.',b''))
    total=sum(map(cents,records))
    print(f'{case} records={len(records)} sum={total/100:.2f} report={actual/100:.2f} delta={(actual-total)/100:.2f} last={cents(records[-1])/100:.2f}')
