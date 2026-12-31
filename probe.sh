#!/bin/bash
# Prüft die gebaute App ohne Fenster: Der Mac spricht einen bekannten Satz, Dicktator muss ihn verstehen.
#   bash probe.sh <Pfad zur App> <Fassung>
set -euo pipefail
cd "$(dirname "$0")"
app=$1; version=$2
stempel=4dea13d017de739acb1ea8ca1f44530634e3275d
ordner=$(mktemp -d); trap 'rm -rf "$ordner"' EXIT
rot=0
say -v Anna -o "$ordner/p.aiff" "Guten Tag. Ich möchte gerne einen Termin am Dienstag um zehn Uhr. Die Heizung ist kaputt und das Wasser bleibt kalt."
afconvert -f WAVE -d LEI16@16000 -c 1 "$ordner/p.aiff" "$ordner/p.wav"
# HOME: eigener leerer Ordner. So bleiben die echten Einstellungen unberührt, und geprüft wird der allererste Start.
aus=$(HOME="$ordner" "$app/Contents/MacOS/handy" --transcribe-file "$ordner/p.wav" --json 2> "$ordner/fehler" | grep '"text"') \
    || { echo "✗ kein Text"; tail -20 "$ordner/fehler"; exit 1; }
jq -r '"Modell \(.model), \(.rtf * 10 | round / 10)× schneller als gesprochen\n\(.text)"' <<< "$aus"
[ "$(jq -r .model <<< "$aus")" = tinyasr-fr-de ] || { echo "✗ falsches Modell"; rot=1; }
for wort in Termin Dienstag Heizung kaputt Wasser kalt; do
    jq -r .text <<< "$aus" | grep -qi "$wort" || { echo "✗ fehlt: $wort"; rot=1; }
done
[ -L "$ordner/Library/Application Support/dicktator.desktop/models/fr-de.tzf.gz" ] \
    || { echo "✗ Sprachpaket liegt doppelt auf der Platte (oder die App schrieb nicht in den Probe-Ordner)"; rot=1; }
# Nur mit genau dieser Kennung und diesem Stempel behält macOS Mikrofon und Bedienungshilfen nach einem Update
codesign --verify --deep "-R=identifier \"dicktator.desktop\" and certificate leaf = H\"$stempel\"" "$app" \
    || { echo "✗ Kennung oder Stempel stimmt nicht"; rot=1; }
ist=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")
[ "$ist" = "$version" ] || { echo "✗ Fassung $ist statt $version"; rot=1; }
[ $rot = 0 ] && echo "✓ Text, Stempel und Fassung $version stimmen"
exit $rot
