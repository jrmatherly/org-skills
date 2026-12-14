# org-skills

The agent skills an organization loads into every member's workspace. Workspaces fetch this repo at one pinned commit on `main`, and every change lands through a pull request.

Each skill is a folder under `skills/<id>/` with a `SKILL.md` and its own licence file. Desktop and CLI agents can install from the same folders.

## The skills

| Skill | Source repo | Source commit | Source path | Licence | Change made here |
|---|---|---|---|---|---|
| `internal-comms` | `anthropics/skills` | `c82f95bc9d46711013adb11f692bcd915f559ce0` | `skills/internal-comms` | Apache-2.0, Anthropic, PBC (`LICENSE.txt` in the folder) | None |
| `unslop` | `jrmatherly/skills` | `8cca3c3a649f64170bddb0f0a242d613a9582c92` | `plugins/jstack/skills/unslop` | MIT, Lauren Tan | Two frontmatter lines, see below |
| `technical-writing` | `jrmatherly/skills` | `8cca3c3a649f64170bddb0f0a242d613a9582c92` | `plugins/jstack/skills/technical-writing` | MIT, Lauren Tan | Two frontmatter lines |
| `tdd` | `jrmatherly/skills` | `8cca3c3a649f64170bddb0f0a242d613a9582c92` | `plugins/jstack/skills/tdd` | MIT, Lauren Tan | Two frontmatter lines |
| `typescript-best-practices` | `jrmatherly/skills` | `8cca3c3a649f64170bddb0f0a242d613a9582c92` | `plugins/jstack/skills/typescript-best-practices` | MIT, Lauren Tan | Two frontmatter lines |
| `principle-type-system-discipline` | `jrmatherly/skills` | `8cca3c3a649f64170bddb0f0a242d613a9582c92` | `plugins/jstack/skills/principle-type-system-discipline` | MIT, Lauren Tan | Two frontmatter lines |
| `coding-standards` | `jrmatherly/skills` | `8cca3c3a649f64170bddb0f0a242d613a9582c92` | `skills/coding-standards` | MIT, Jason Matherly | None |
| `supabase-postgres-best-practices` | `supabase/agent-skills` | `c9be0e931b7930f7d02126d04774d904c381e7d7` | `skills/supabase-postgres-best-practices` | MIT, Supabase | None |

`sources.json` holds the same table in machine-readable form.

### Licence files

- `internal-comms` carries its upstream `LICENSE.txt`, unchanged.
- The five jstack skills carry `LICENSE`, copied from `plugins/jstack/LICENSE` at the source commit.
- `coding-standards` and `supabase-postgres-best-practices` carry `LICENSE`, copied from their source repo's root.
- This repo's own files (README, scripts, workflow, `sources.json`) are under the root `LICENSE`, MIT.

### The one change to upstream content

The five skills from `plugins/jstack/skills` set `disable-model-invocation: true`. OpenCode then hides them from the model's skill list. Each copy here adds two lines to the end of its `SKILL.md` frontmatter:

```yaml
metadata:
  opencode/autoinvoke: true
```

The key lists the skill to the model in OpenCode. Claude Code ignores it. No other line of any skill differs from its source.

### References to skills outside this set

The jstack skill bodies name one skill that this repo does not hold:

- `principle-boundary-discipline`, named in `typescript-best-practices/SKILL.md` (the "Boundary validation" row) and twice in `typescript-best-practices/references/patterns.md`.

Every other skill a body names (`unslop`, `principle-type-system-discipline`, `typescript-best-practices`) is in the set.

## Changing the set

1. Edit `sources.json`: add or change an entry, or move a `commit` to a newer 40-hex commit.
2. Run `scripts/sync.sh` (or `scripts/sync.sh <id>`). It fetches each source at its pinned commit, replaces `skills/<id>/`, copies the licence file named by `license_file`, and adds the two `metadata` lines when `autoinvoke` is `true`. It needs `git` and `jq`.
3. Run `scripts/check.sh`.
4. Open a pull request. The `check` workflow runs `shellcheck` and `scripts/check.sh` on it.

`scripts/check.sh` fails when:

- a folder under `skills/` has no `SKILL.md` with `name` and `description` in its frontmatter
- a folder has no `LICENSE*` file
- a skill sets `disable-model-invocation: true` without `opencode/autoinvoke: true`
- a folder is not listed in `sources.json`, or an entry in `sources.json` has no folder
- the tree holds a symlink, a file over 1 MiB, or more than 5 MiB in all

Pin workspaces only to commits on `main`. `main` refuses force pushes, so a pinned commit stays reachable.
