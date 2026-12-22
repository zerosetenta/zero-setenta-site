#!/usr/bin/env bash
# ZERO SETENTA build: reassemble chunks, verify sha256, render static site.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/work assets site
decode() { # name outfile
  cat build/chunks/$1.gz.b64.part* | tr -d '\n' | base64 -d | gzip -d > "$2"
  echo "$3  $2" | sha256sum -c -
}
# SHA256 placeholders replaced by coordinator before transfer
decode worker.js build/work/worker.js 24400ea481285cdab2ca6848a3d83e4e6d74b1ad6bd91445a1633414ac237842
decode content.json build/work/content.json d6add78074681c1f1dbf8a371d6d93ecc5e5b82f8d21385fdd917d3cea7dd290
decode infographics.py build/work/make_infographics.py a522b27fb649e9ad598410a3ab73f9fc33c9ea06a1896491a67bf6ce116dcd65
decode render.mjs build/work/render_static.mjs 7d745884e55d2ed999a628463d2fd0c46646f11c18be0293740db2f06e376302
python3 build/work/make_infographics.py --input build/work/content.json --out assets
node build/work/render_static.mjs build/work/worker.js build/work/content.json assets site
if [ -f build/CNAME ]; then cp build/CNAME site/CNAME; fi
echo "BUILD OK $(date -u +%FT%TZ)"
find site -type f | sort
