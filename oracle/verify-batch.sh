#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
base=${1:-../runs/batch-$(date +%Y%m%d-%H%M%S)-$$}
mkdir -p "$(dirname "$base")"
mkdir "$base"
for t in first second; do
 d="$base/$t"
 python3 pipeline.py "$d"
 diff -r reference/CBTRN02C "$d/CBTRN02C"
 diff -r reference/CBACT04C-after-CBTRN02C "$d/CBACT04C"
 python3 roundtrip.py "$d" > "$d/roundtrip.txt"
 python3 report-probe.py "$d" > "$d/report-probe.txt"
 python3 - "$d" <<'PY'
import sys
from pathlib import Path
d=Path(sys.argv[1])
counts=[('CBEXPORT/EXPFILE.bin',256000),('CBIMPORT/ERROUT.bin',0),('CBTRN03C/TRANREPT.bin',69027)]
for f,size in counts:
 if (d/f).stat().st_size!=size:raise SystemExit(f+' size mismatch')
if (d/'roundtrip.txt').read_text().count('ignoring order: 0\n')!=5:raise SystemExit('named fields changed')
if 'single records=1 sum=20.43 report=40.86' not in (d/'report-probe.txt').read_text():raise SystemExit('legacy report behavior changed')
PY
done
diff -r "$base/first" "$base/second"
cat "$base/first/roundtrip.txt" "$base/first/report-probe.txt"
echo "PASS: repeatability and sample checks only. Known report discrepancy reproduced."
