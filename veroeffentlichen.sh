#!/bin/bash
# Stellt die gebauten Dateien aus ausgabe/ als neue Fassung bereit, dazu latest.json: Danach suchen die Apps.
set -euo pipefail
cd "$(dirname "$0")"
datei=Dicktator-x86_64.app.tar.gz
jq -n --arg v "$VERSION" --arg d "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --rawfile s "ausgabe/$datei.sig" \
    --arg u "https://github.com/$GITHUB_REPOSITORY/releases/download/v$VERSION/$datei" \
    '{version: $v, pub_date: $d, platforms: {"darwin-x86_64": {url: $u, signature: $s}}}' > ausgabe/latest.json
if [ "$(cat fassung)" != "$HANDY $NUMMER" ]; then
    echo "$HANDY $NUMMER" > fassung
    git config user.name "github-actions[bot]"; git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
    git commit -m "Handy $HANDY" -- fassung; git push
fi
# Erst als Entwurf: Sichtbar wird die Fassung in einem Zug, wenn alle Dateien oben sind
gh release create "v$VERSION" --draft --target "$(git rev-parse HEAD)" --title "Dicktator $VERSION" --notes "Beruht auf Handy $HANDY." ausgabe/*
gh release edit "v$VERSION" --draft=false --latest
