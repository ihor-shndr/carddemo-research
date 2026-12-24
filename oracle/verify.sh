#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
base=${1:-../runs/$(date +%Y%m%d-%H%M%S)-$$}
mkdir -p "$(dirname "$base")"
mkdir "$base"
for trial in first second; do
 d=$base/$trial
 ./run-cobol.sh CBTRN02C --input ../datasets/public/posting --output "$d/CBTRN02C"
 ./run-cobol.sh CBACT04C --input ../datasets/public/stock --output "$d/CBACT04C"
 ./run-cobol.sh CBACT03C --input ../datasets/public/posting --output "$d/CBACT03C"
 mkdir "$d/posted"
 cp ../datasets/public/stock/{XREFFILE,DISCGRP}.txt "$d/posted/"
 cp "$d"/CBTRN02C/{ACCTFILE,TCATBALF}.txt "$d/posted/"
 ./run-cobol.sh CBACT04C --input "$d/posted" --output "$d/CBACT04C-after-CBTRN02C"
 for name in CBTRN02C CBACT04C CBACT04C-after-CBTRN02C; do diff -r reference/"$name" "$d/$name"; done
 grep -q 'END OF EXECUTION OF PROGRAM CBACT03C' "$d/CBACT03C/SYSOUT.txt"
done
diff -r "$base/first" "$base/second"
echo "PASS: two identical runs, three scenarios matched 14 reference files. CBACT03C checked for completion and repeatability only."
