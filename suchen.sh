#!/bin/bash
# Gibt aus, was zu bauen ist (handy=, nummer=, version=), oder nichts, wenn alles auf Stand ist.   bash suchen.sh
set -euo pipefail
cd "$(dirname "$0")"
read -r handy nummer < fassung
# Mindestens 7 Tage alt: Eine kaputte oder untergeschobene Fassung fällt meist in den ersten Tagen auf
grenze=$(( $(date +%s) - 7 * 86400 ))
neu=$(gh api 'repos/cjpais/Handy/releases?per_page=30' | jq -r --argjson g "$grenze" '
    [.[] | select((.draft or .prerelease) | not) | select((.published_at | fromdate) <= $g)
         | .tag_name | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+$")) | ltrimstr("v")]
    | max_by(split(".") | map(tonumber)) // empty')
[ -n "$neu" ] || { echo "✗ keine Fassung von Handy gefunden" >&2; exit 1; }
if [ "$neu" != "$handy" ] && [ "$(printf '%s\n%s\n' "$handy" "$neu" | sort -V | tail -1)" = "$neu" ]; then handy=$neu; nummer=1; fi
version=$(bash version.sh "$handy" "$nummer")
da=$(gh api "repos/$GITHUB_REPOSITORY/releases?per_page=100" --jq '.[].tag_name')
if grep -qxF "v$version" <<< "$da"; then echo "✓ $version ist schon veröffentlicht" >&2; exit 0; fi
echo "→ baue $version (Handy $handy)" >&2
printf 'handy=%s\nnummer=%s\nversion=%s\n' "$handy" "$nummer" "$version"
