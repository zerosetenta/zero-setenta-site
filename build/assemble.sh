#!/usr/bin/env bash
# ZERO SETENTA build: reassemble audited chunks, verify sha256, render site.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/work assets site
decode() {
  cat build/chunks/$1.gz.b64.part* | tr -d '\n' | base64 -d | gzip -d > "$2"
  echo "$3  $2" | sha256sum -c -
}
decode worker.js build/work/worker.js 8074c94f1b8e5771e387fe3e220310cf54d0d3fc87b7549f76f17e1b70091093
decode content.json build/work/content.json d6add78074681c1f1dbf8a371d6d93ecc5e5b82f8d21385fdd917d3cea7dd290
decode infographics.py build/work/make_infographics.py 74832570ebf4bb6168e7acb0d05cec555cc7ed5a72afce81b6ee3e4547a631d3
decode render.mjs build/work/render_static.mjs 1509c7d08506101da5a7bd83f30be70049abcec9c568397c103ede485e0c51a4
decode fetch_arxiv.py build/work/fetch_arxiv.py 59ee0b194a451e2525385b6576e3a9ec34a7d3029f721a868fcc608f9482e192
decode security_check.py build/work/security_check.py 6f52607f4f011f06987e4626b80411be61151b1c33a0339698d4c22b986aaa96
decode test_worker.mjs build/work/test_worker.mjs 9fd73b48fecd241157edf0f03b02ff661f8385dcb462c721d01196e0c78fc102
decode security.md build/work/SECURITY.md 8f97fc8b1244a3a5677c821fbf63b4743dbc7a11e83f3e208f636296cb082677
python3 build/work/make_infographics.py --input build/work/content.json --out assets
node build/work/render_static.mjs build/work/worker.js build/work/content.json assets site
if [ -f build/CNAME ]; then cp build/CNAME site/CNAME; fi
echo "BUILD OK $(date -u +%FT%TZ)"
find site -type f | sort
