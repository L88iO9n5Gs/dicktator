#!/bin/bash
# Holt Handy in den Ordner handy/ und legt unsere Änderungen (dicktator.patch) darauf.   bash holen.sh
# Passt eine Stelle nicht mehr, bricht es ab. Dann von Hand anpassen und den Patch neu schreiben (README).
set -euo pipefail
cd "$(dirname "$0")"
read -r handy _ < fassung
[ ! -e handy ] || { echo "✗ handy/ gibt es schon"; exit 1; }
# Mit Verlauf, aber ohne alte Dateiinhalte: Der Abgleich braucht die Fassung, aus der der Patch entstand
git -c advice.detachedHead=false clone --quiet --filter=blob:none --branch "v$handy" https://github.com/cjpais/Handy.git handy
git -C handy apply --3way --index ../dicktator.patch
if git -C handy grep -nE '^(<<<<<<<|>>>>>>>)' -- src src-tauri/src; then echo "✗ Konflikt, siehe oben"; exit 1; fi
echo "✓ Handy $handy mit unseren Änderungen"
