#!/usr/bin/env bash
# Brings the files up to the libraries' newest releases: for each library its newest v<version> tag, the dataset and
# NOTICE.md at that tag (byte for byte), and versions.json. Prints what changed ("loot 2026.12.18, ..."), nothing
# when nothing did. Run by .github/workflows/sync.yml; by hand: bash .github/sync.sh (needs curl, jq, git).
set -euo pipefail
cd "$(dirname "$0")/.."

libs=(
	"loot LibForeverLoot dataset/forever-loot.json"
	"factions LibForeverFactions dataset/forever-factions.json"
	"professions LibForeverProfessions dataset/forever-professions.json"
	"quests LibForeverQuests dataset/forever-quests.json"
)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
changed=()
entries=()
for l in "${libs[@]}"; do
	read -r name lib path <<<"$l"
	tag=$(git ls-remote --tags --refs "https://github.com/Danpiel/$lib.git" 'v*' | sed 's|.*refs/tags/||' | sort -V | tail -n 1)
	[ -n "$tag" ] || { echo "$lib has no release tag" >&2; exit 1; }
	base="https://raw.githubusercontent.com/Danpiel/$lib/refs/tags/$tag"
	curl -fsSL --retry 3 -o "$tmp/$name.json" "$base/$path"
	curl -fsSL --retry 3 -o "$tmp/NOTICE-$name.md" "$base/NOTICE.md"
	jq -e '.build | type == "string"' "$tmp/$name.json" > /dev/null || { echo "$lib $tag: $path has no build" >&2; exit 1; }
	if ! cmp -s "$tmp/$name.json" "$name.json" || ! cmp -s "$tmp/NOTICE-$name.md" "NOTICE-$name.md"; then
		cp "$tmp/$name.json" "$name.json"
		cp "$tmp/NOTICE-$name.md" "NOTICE-$name.md"
		changed+=("$name ${tag#v}")
	fi
	entries+=("$(jq -n --arg name "$name" --arg lib "$lib" --arg tag "$tag" --arg build "$(jq -r .build "$name.json")" \
		--arg sha "$(sha256sum "$name.json" | cut -d' ' -f1)" --argjson bytes "$(wc -c < "$name.json")" \
		--arg source "https://github.com/Danpiel/$lib/blob/$tag/$path" \
		'{($name): {library: $lib, version: ($tag | ltrimstr("v")), tag: $tag, build: $build, sha256: $sha, bytes: $bytes, source: $source}}')")
done
printf '%s\n' "${entries[@]}" | jq -s 'add' > "$tmp/versions.json"
cmp -s "$tmp/versions.json" versions.json || cp "$tmp/versions.json" versions.json
(IFS=,; echo "${changed[*]}" | sed 's/,/, /g')
