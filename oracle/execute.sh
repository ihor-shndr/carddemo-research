#!/usr/bin/env bash
set -euo pipefail
program=$1
parm=$2
export COB_CURRENT_DATE=$3
raw=''
out=''
case $program in
 CBACT01C) in='ACCTFILE:300'; raw='OUTFILE ARRYFILE VBRCFILE';;
 CBACT02C) in='CARDFILE:150';;
 CBCUS01C) in='CUSTFILE:500';;
 CBTRN01C) in='ACCTFILE:300 XREFFILE:50 CARDFILE:150 CUSTFILE:500 TRANFILE:350 DALYTRAN:350';;
 CBTRN03C) in='CARDXREF:50 TRANTYPE:60 TRANCATG:60 TRANFILE:350 DATEPARM:80'; raw='TRANREPT';;
 CBEXPORT) in='ACCTFILE:300 XREFFILE:50 CUSTFILE:500 CARDFILE:150 TRANSACT:350'; raw='EXPFILE';;
 CBIMPORT) in=''; raw='ACCTOUT XREFOUT CUSTOUT CARDOUT TRNXOUT ERROUT';;
 CBACT04C) in='ACCTFILE:300 XREFFILE:50 TCATBALF:50 DISCGRP:50'; out='ACCTFILE:ACCTFILE TRANSACT:SEQ350';;
 CBTRN02C) in='ACCTFILE:300 XREFFILE:50 TCATBALF:50 DALYTRAN:350'; out='ACCTFILE:ACCTFILE TCATBALF:TCATBALF TRANFILE:TRANFILE DALYREJS:SEQ430';;
 CBACT03C) in='XREFFILE:50'; out='';;
 *) exit 2;;
esac
dir=$(mktemp -d)
cd "$dir"
trap 'rm -rf "$dir"' EXIT
for pair in $in; do
 key=${pair%:*}
 f=${INPUT_DIR:-/input}/$key.txt
 test -f "$f" || { echo "Missing $f" >&2; exit 2; }
 LC_ALL=C awk -v width="${pair#*:}" '{sub(/\r$/,""); if(length!=width || /[^ -~]/){print FILENAME, NR, "expected printable ASCII bytes", width > "/dev/stderr"; exit 2} print}' "$f" > "$key.raw"
 export "DD_$key=$dir/$key"
 type=$key; if [[ $key == DALYTRAN ]]; then type=SEQ350; fi
 case $key in
  CARDFILE|CUSTFILE|TRANTYPE|TRANCATG)
   tr -d '\n' < "$key.raw" > flat
   FLATFILE="$dir/flat" IXFILE="$dir/$key" index-$key load
   continue;;
  DATEPARM) tr -d '\n' < "$key.raw" > "$key"; continue;;
  CARDXREF) type=XREFFILE;;
  TRANSACT) type=TRANFILE;;
  TRANFILE) if [[ $program == CBTRN03C ]]; then type=SEQ350; fi;;
 esac
 env DD_TEXTFILE="$dir/$key.raw" "DD_$type=$dir/$key" cdfiles LOAD "$type"
done
for pair in $out; do key=${pair%:*}; export "DD_$key=$dir/$key"; done
if [[ $program == CBIMPORT ]]; then
 test -f ${INPUT_DIR:-/input}/EXPFILE.bin
 (( $(wc -c < ${INPUT_DIR:-/input}/EXPFILE.bin) % 500 == 0 )) || exit 2
 export DD_EXPFILE="$dir/EXPFILE"
 FLATFILE=${INPUT_DIR:-/input}/EXPFILE.bin IXFILE="$DD_EXPFILE" index-EXPFILE load
fi
for key in $raw; do export "DD_$key=$dir/$key"; done
rc=0
timeout 20s pgmdrv "$program" "$parm" > ${OUTPUT_DIR:-/output}/SYSOUT.txt || rc=$?
echo "$rc" > ${OUTPUT_DIR:-/output}/RC.txt
if [[ $rc != 0 && ! ( $program == CBTRN02C && $rc == 4 ) ]]; then exit "$rc"; fi
for pair in $out; do
 key=${pair%:*}; type=${pair#*:}
 env COB_LS_FIXED=TRUE DD_TEXTFILE="${OUTPUT_DIR:-/output}/$key.txt" "DD_$type=$dir/$key" cdfiles UNLOAD "$type"
done
for key in $raw; do
 if [[ $key == EXPFILE ]]; then
   FLATFILE=${OUTPUT_DIR:-/output}/EXPFILE.bin IXFILE="$dir/EXPFILE" index-EXPFILE unload
 else
   cp "$dir/$key" "${OUTPUT_DIR:-/output}/$key.bin"
 fi
done
echo "$program RC=$rc"
