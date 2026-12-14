#!/usr/bin/env bash
# Rebuild skills/<id>/ from the pinned source commits in sources.json.
# Usage: scripts/sync.sh [id ...]   (no ids: every skill)
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
command -v jq >/dev/null || { echo "sync.sh: jq is required" >&2; exit 1; }

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [ $# -eq 0 ]; then
	while IFS= read -r id; do set -- "$@" "$id"; done < <(jq -r '.skills | keys[]' sources.json)
fi

for id in "$@"; do
	entry=$(jq -ce --arg id "$id" '.skills[$id]' sources.json) || { echo "sync.sh: $id is not in sources.json" >&2; exit 1; }
	repo=$(jq -r .repo <<<"$entry")
	commit=$(jq -r .commit <<<"$entry")
	path=$(jq -r .path <<<"$entry")
	license_file=$(jq -r '.license_file // empty' <<<"$entry")
	autoinvoke=$(jq -r .autoinvoke <<<"$entry")

	src="$work/${repo//\//_}-$commit"
	if [ ! -d "$src" ]; then
		git init -q "$src"
		git -C "$src" fetch -q --depth 1 "https://github.com/$repo" "$commit"
		git -C "$src" checkout -q FETCH_HEAD
	fi
	if [ -n "$(find "$src/$path" -type l)" ]; then
		echo "sync.sh: $repo/$path holds a symlink" >&2
		exit 1
	fi

	rm -rf "skills/$id"
	mkdir -p skills
	cp -R "$src/$path" "skills/$id"
	if [ -n "$license_file" ]; then
		cp "$src/$license_file" "skills/$id/LICENSE"
	fi
	if [ "$autoinvoke" = true ]; then
		# Insert the two metadata lines just before the closing --- of the frontmatter.
		awk 'NR == 1 && $0 == "---" { print; next }
			!done && $0 == "---" { print "metadata:"; print "  opencode/autoinvoke: true"; done = 1 }
			{ print }' "skills/$id/SKILL.md" >"$work/SKILL.md"
		cat "$work/SKILL.md" >"skills/$id/SKILL.md"
	fi
	echo "synced $id from $repo@$commit"
done
