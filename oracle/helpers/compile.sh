#!/bin/bash
set -eu
flags=(-fsign=EBCDIC -fassign-clause=ibm -I /src)
for n in cdfiles pgmdrv; do cobc -x "${flags[@]}" -o "$n" "/helpers/$n.cbl"; done
cobc -m "${flags[@]}" -o CEE3ABD.so /helpers/cee3abd.cbl
cobc -m "${flags[@]}" -o COBDATFT.so /helpers/COBDATFT.cbl
for spec in CARDFILE:150:16 CUSTFILE:500:9 TRANTYPE:60:2 TRANCATG:60:6 EXPFILE:500:4; do
 IFS=: read -r name width key <<< "$spec"
 pre=0; prefix=''
 if [[ $name == EXPFILE ]]; then pre=27; prefix="  05 filler pic x(27)."; fi
 sed -e "s/PREFIX/$prefix/" -e "s/WIDTH/$width/" -e "s/KEYLEN/$key/" -e "s/TAIL/$((width-pre-key))/" /helpers/index.cbl > /tmp/bridge.cbl
 cobc -free -x "${flags[@]}" -o "index-$name" /tmp/bridge.cbl
done
for f in /src/CB*.cbl; do
 n=$(basename "$f"); n=${n%.*}
 case $n in
  CBEXPORT|CBIMPORT)
   # GnuCOBOL needs the indexed key in the FD, not working storage.
   sed -E 's/RECORD KEY IS EXPORT-SEQUENCE-NUM/RECORD KEY IS LOCAL-SEQ/;s/(01  EXPORT-(INPUT|OUTPUT)-RECORD) +PIC X\(500\)\./\1.\n           05 FILLER PIC X(27).\n           05 LOCAL-SEQ PIC X(4).\n           05 FILLER PIC X(469)./' "$f" > /tmp/$n.cbl
   f=/tmp/$n.cbl;;
 esac
 cobc -m -ftab-width=1 "${flags[@]}" -o "$n.so" "$f"
done
