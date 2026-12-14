#!/usr/bin/env bash
# Check the skill set before it reaches a workspace. Exits non-zero on any failure.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
command -v jq >/dev/null || { echo "check.sh: jq is required" >&2; exit 1; }

max_file=$((1024 * 1024))
max_total=$((5 * 1024 * 1024))
errors=0
fail() { echo "FAIL: $*" >&2; errors=$((errors + 1)); }

frontmatter() { awk 'NR == 1 { if ($0 != "---") exit; next } $0 == "---" { exit } { print }' "$1"; }

[ -d skills ] || { echo "FAIL: no skills/ directory" >&2; exit 1; }

for dir in skills/*/; do
	id=$(basename "$dir")
	skill="$dir/SKILL.md"
	if [ ! -f "$skill" ]; then
		fail "$id: no SKILL.md"
	else
		fm=$(frontmatter "$skill")
		grep -Eq '^name:[[:space:]]*[^[:space:]]' <<<"$fm" || fail "$id: SKILL.md frontmatter has no name"
		grep -Eq '^description:[[:space:]]*[^[:space:]]' <<<"$fm" || fail "$id: SKILL.md frontmatter has no description"
		if grep -Eq '^disable-model-invocation:[[:space:]]*true' <<<"$fm" &&
			! grep -Eq 'opencode/autoinvoke:[[:space:]]*true' <<<"$fm"; then
			fail "$id: sets disable-model-invocation: true without opencode/autoinvoke: true"
		fi
	fi
	compgen -G "$dir/LICENSE*" >/dev/null || fail "$id: no LICENSE file"
	jq -e --arg id "$id" '.skills | has($id)' sources.json >/dev/null || fail "$id: not listed in sources.json"
done

for id in $(jq -r '.skills | keys[]' sources.json); do
	[ -d "skills/$id" ] || fail "$id: listed in sources.json but skills/$id is missing"
done

# The tree a workspace receives: tracked files plus anything new that is not ignored.
total=0
while IFS= read -r -d '' f; do
	if [ -L "$f" ]; then
		fail "symlink: $f"
		continue
	fi
	[ -f "$f" ] || continue
	size=$(wc -c <"$f" | tr -d ' ')
	[ "$size" -le "$max_file" ] || fail "file over 1 MiB: $f ($size bytes)"
	total=$((total + size))
done < <(git ls-files -z --cached --others --exclude-standard)
[ "$total" -le "$max_total" ] || fail "tree is $total bytes, over 5 MiB"

if [ "$errors" -gt 0 ]; then
	echo "check.sh: $errors failure(s)" >&2
	exit 1
fi
echo "check.sh: ok ($(find skills -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ') skills, $(find skills -type f | wc -l | tr -d ' ') files, $total bytes)"
