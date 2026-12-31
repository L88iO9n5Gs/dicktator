#!/bin/bash
# Aus „0.10.3 1“ (Handy 0.10.3, unsere 1. Fassung davon) wird 0.10.301. So ist jede neue Fassung höher als die davor.
#   bash version.sh [Handy-Fassung Nummer]     ohne Angabe: aus der Datei fassung
set -euo pipefail
cd "$(dirname "$0")"
read -r handy nummer <<< "${*:-$(cat fassung)}"
[[ $nummer =~ ^[1-9][0-9]?$ && $handy =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]] || { echo "✗ unbekannte Form: $handy $nummer" >&2; exit 1; }
echo "${BASH_REMATCH[1]}.${BASH_REMATCH[2]}.$((BASH_REMATCH[3] * 100 + nummer))"
