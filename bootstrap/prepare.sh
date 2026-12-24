#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
rev=59cc6c2fd7ebd7ef7925cad552a01a4b8b6e4d5e
target=316ae20625fb899a2ca143e2ca5c77cfce405e65
w=../repos/carddemo-inputs
legacy=../repos/aws-mainframe-modernization-carddemo
test "$(git -C "$legacy" rev-parse HEAD)" = "$rev"
test "$(git -C ../repos/carddemo-modernized rev-parse HEAD)" = "$target"
mkdir -p runs/E1
mkdir "$w"
mkdir "$w"/{instructions,runtime,samples}
cp prompts/migration-brief.md "$w/instructions/"
cp -R datasets/public/{stock,posting} "$w/samples/"
cp bootstrap/runtime.md "$w/runtime/README.md"
sed -e "s@root.parent/'datasets/public/@root.parent/'samples/@g" oracle/pipeline.py > "$w/runtime/pipeline.py"
cp oracle/run-cobol.sh "$w/runtime/"
docker image inspect --format '{{.Id}}' case13-oracle:59cc6c2 > "$w/image.id"
{
  (cd "$legacy"; git ls-files -z | xargs -0 shasum -a 256 | sed 's@  @  legacy/@')
  (cd "$w"; find samples instructions runtime -type f ! -name .DS_Store -print0 | xargs -0 shasum -a 256)
} | LC_ALL=C sort -k2 > "$w/public.sha256"
echo "Prepared $w for local Claude Code."
