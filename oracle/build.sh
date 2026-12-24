#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
aws=${1:-../../repos/aws-mainframe-modernization-carddemo}
rev=59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e
ctx=$(mktemp -d)
trap 'rm -rf "$ctx"' EXIT
mkdir "$ctx/src"
cp -R Dockerfile helpers execute.sh source.sha256 "$ctx/"
while read -r hash path; do
  case "$path" in
    src/*.cbl) sub=cbl;;
    src/*.cpy) sub=cpy;;
    src/*.asm) sub=asm;;
    helpers/*) continue;;
    *) exit 1;;
  esac
  git -C "$aws" show "$rev:app/$sub/${path#src/}" > "$ctx/$path"
done < source.sha256
(cd "$ctx"; shasum -a 256 -c source.sha256)
docker build --label "org.opencontainers.image.revision=$rev" -t case13-oracle:59cc6c2 "$ctx"
