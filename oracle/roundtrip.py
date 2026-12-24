"""Check physical records, including fillers. Counts are not a semantic verdict."""
import sys
from pathlib import Path
d=Path(sys.argv[1])
for name,out,w in [('CUSTFILE','CUSTOUT',500),('ACCTFILE','ACCTOUT',300),('XREFFILE','XREFOUT',50),('CARDFILE','CARDOUT',150),('TRANSACT','TRNXOUT',350)]:
 a=sorted((d/'master'/(name+'.txt')).read_bytes().splitlines())
 raw=(d/'CBIMPORT'/(out+'.bin')).read_bytes()
 assert len(raw)==len(a)*w and all(len(row)==w for row in a)
 b=sorted(raw[i:i+w] for i in range(0,len(raw),w))
 diff=[(x,y) for x,y in zip(a,b) if x!=y]
 print(name,len(a),'different records',len(diff),'first differing byte (1-based)',next((i+1 for i,(x,y) in enumerate(zip(*diff[0])) if x!=y),None) if diff else '-')
 end={'CUSTFILE':332,'ACCTFILE':122,'XREFFILE':36,'CARDFILE':91,'TRANSACT':330}[name]
 print('different named fields by record, ignoring order:',sum(x[:end]!=y[:end] for x,y in zip(a,b)))
