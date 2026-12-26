#!/bin/sh
# Webversion nach docs/ bauen. Danach committen und nach main pushen, GitHub Pages veröffentlicht docs/
cd "$(dirname "$0")/.." && mkdir -p docs && touch docs/.gdignore && godot --headless --import . >/dev/null 2>&1
python3 web/engine/pruefe.py || exit 1
python3 tools/fallen.py | grep -q "Keine ungeprüften" || { echo "Erst die neuen Stellen aus tools/fallen.py ansehen, dann mit --gut merken"; exit 1; }
# Schlanke Engine aus dem Zweig engine-fertig-tempo holen, falls sie hier noch fehlt
[ -f web/engine/web_schlank.zip ] || { git fetch -q origin engine-fertig-tempo && git show FETCH_HEAD:web_nothreads_release_tempo.zip > web/engine/web_schlank.zip; }
godot --headless --path . --export-release Web docs/index.html && cp web/fest/* docs/ && rm -f docs/*.import
V=$(cat docs/index.pck docs/index.js | sha1sum | cut -c1-10); W=$(sha1sum docs/index.wasm | cut -c1-10)
sed -i "s/__V__/$V/g; s/__W__/$W/g" docs/index.html && echo "Fassung $V, Engine $W"
