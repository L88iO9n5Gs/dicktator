#!/bin/bash
# Baut Dicktator aus handy/ und prüft die fertige App. Ergebnis in ausgabe/.   bash bauen.sh
# Braucht Xcode, Rust, bun und cmake, dazu Stempel und Update-Schlüssel in ~/.config/dicktator (README).
set -euo pipefail
cd "$(dirname "$0")"
hier=$PWD; geheim=$HOME/.config/dicktator; version=$(bash version.sh)
art=x86_64; ziel=$art-apple-darwin # für Intel-Macs, egal auf welchem Mac gebaut wird

# Sprachpaket und Pausen-Erkennung, dieselbe Fassung wie in handy/src-tauri/src/managers/model/tinyasr.rs
quelle=https://raw.githubusercontent.com/dkaraush/tinyasr/fe093cb214523821999dc66caca0a5ba0d87c07e/models
holen() { # Datei, Ziel, Fingerabdruck
    [ -f "$2" ] || curl -fsSL --retry 3 "$quelle/$1" -o "$2"
    echo "$3  $2" | shasum -a 256 -c - || { rm -f "$2"; exit 1; }
}
holen silero_vad.onnx.gz handy/src-tauri/silero_vad.onnx.gz 4f4fd094f7d05a852d037c5c190c91fd2c0b87047f4f788da63ad7322e7fbc13
holen fr-de.tzf.gz handy/src-tauri/resources/models/fr-de.tzf.gz bad824503ae2250abab9004e36e863746e540209e01200a2294314e185a6b226

# Danksagungen und Spenden sind raus. Bringt eine neue Handy-Fassung welche mit, hält der Bau hier an.
if grep -rniE 't\("[^"]*(acknowledg|supportDevelopment|donat|sponsor|credits|thank)|https?://[^"]*(donat|sponsor)' \
    handy/src --include='*.ts' --include='*.tsx'; then
    echo "✗ Danksagung oder Spende wieder drin, siehe oben: dort herausnehmen"; exit 1
fi

# Der Stempel kommt für die Dauer des Baus in einen eigenen Schlüsselbund, danach ist alles wie vorher.
# Er bleibt bei jeder Fassung gleich: Daran erkennt macOS die App wieder und behält die Freigaben.
bund=$(mktemp -d)/dicktator.keychain-db; wort=$(cat "$geheim/stempel.passwort"); vorher=()
while IFS= read -r z; do vorher+=("$z"); done < <(security list-keychains -d user | sed -E 's/^ *"//; s/"$//')
aufraeumen() { security list-keychains -d user -s "${vorher[@]}"; security delete-keychain "$bund" 2>/dev/null || true; }
trap aufraeumen EXIT
security create-keychain -p "$wort" "$bund"
security set-keychain-settings -t 14400 "$bund"
security unlock-keychain -p "$wort" "$bund"
security import "$geheim/stempel.p12" -k "$bund" -P "$wort" -T /usr/bin/codesign > /dev/null
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$wort" "$bund" > /dev/null 2>&1
security list-keychains -d user -s "${vorher[@]}" "$bund"
export APPLE_SIGNING_IDENTITY; APPLE_SIGNING_IDENTITY=$(security find-identity -p codesigning "$bund" | grep -oE '[0-9A-F]{40}' | head -1)
export TAURI_SIGNING_PRIVATE_KEY; TAURI_SIGNING_PRIVATE_KEY=$(cat "$geheim/update.key")
export TAURI_SIGNING_PRIVATE_KEY_PASSWORD; TAURI_SIGNING_PRIVATE_KEY_PASSWORD=$(cat "$geheim/update.passwort")

cd handy
bun install --frozen-lockfile
bun src/components/update-checker/updateWhenQuiet.test.ts
# --ci: ohne das Anordnen der Symbole im Fenster, dafür müsste das Skript den Finder steuern dürfen
bun run tauri build --ci --target $ziel --features tinyasr --config src-tauri/tauri.diktat.conf.json \
    --config "{\"version\":\"$version\"}" -- --locked
cd "$hier"

fertig=handy/src-tauri/target/$ziel/release/bundle
bash probe.sh "$fertig/macos/Dicktator.app" "$version"
mkdir -p ausgabe
cp "$fertig"/dmg/Dicktator_*.dmg "ausgabe/Dicktator-$art.dmg"
cp "$fertig/macos/Dicktator.app.tar.gz" "ausgabe/Dicktator-$art.app.tar.gz"
cp "$fertig/macos/Dicktator.app.tar.gz.sig" "ausgabe/Dicktator-$art.app.tar.gz.sig"
ls -lh ausgabe
