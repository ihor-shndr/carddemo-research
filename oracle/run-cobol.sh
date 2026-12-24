#!/usr/bin/env bash
set -euo pipefail
usage(){ echo "Usage: $0 CBACT04C|CBTRN02C|CBACT03C|CBACT01C|CBACT02C|CBCUS01C|CBTRN01C|CBTRN03C|CBEXPORT|CBIMPORT --input DIR --output NEW_DIR [--parm 2022071800] [--clock 2022071800000000]" >&2; exit 2; }
program=${1:-}; [[ $# -gt 0 ]] || usage; shift
case "$program" in CBACT04C) parm=2022071800;; CBTRN02C|CBACT03C|CBACT01C|CBACT02C|CBCUS01C|CBTRN01C|CBTRN03C|CBEXPORT|CBIMPORT) parm='';; *) usage;; esac
clock=2022071800000000
src='' dest=''
while (( $# )); do
 (( $# >= 2 )) || usage
 case "$1" in
 --input) src=$2;; --output) dest=$2;; --clock) clock=$2;;
 --parm) [[ $program == CBACT04C && $2 =~ ^[0-9]{10}$ ]] || usage; parm=$2;;
 *) usage;; esac
 shift 2
done
[[ -d "$src" && -n "$dest" && $clock =~ ^[0-9]{16}$ ]] || usage
src=$(cd "$src" && pwd -P)
mkdir -p "$(dirname "$dest")"
mkdir "$dest"
dest=$(cd "$dest" && pwd -P)
docker run --ulimit fsize=16777216 --memory 384m --pull=never --rm --network none -u "$(id -u):$(id -g)" -v "$src:/input:ro" -v "$dest:/output" "${ORACLE_IMAGE:-case13-oracle:59cc6c2}" "$program" "$parm" "$clock"
