#!/usr/bin/env bash
# Adds the Flutter Engineering Guide to a project:
#   - the short rules, in AGENTS.md between two marker lines
#   - the full guide, as a skill in .agents/skills, linked from .claude/skills
#
# Usage: install.sh [project folder]     (default: the current folder)
# Run it again to update. Text outside the marker lines is never changed.
set -euo pipefail

repo="momshaddinury/flutter-engineering-guide"
name="flutter-engineering-guide"
begin="<!-- $name:start -->"
end="<!-- $name:end -->"

project="$(cd "${1:-.}" && pwd)"
if [ ! -f "$project/pubspec.yaml" ]; then
  echo "No pubspec.yaml in $project. Give the root of a Flutter project." >&2
  exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Use the copy next to this script, or download one.
source="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)/skills/$name"
if [ ! -f "$source/SKILL.md" ]; then
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/main" |
    tar -xz -C "$work"
  source="$work/$name-main/skills/$name"
fi

# 1. The rules, between the markers.
agents="$project/AGENTS.md"
touch "$agents"
if grep -qF "$begin" "$agents" && ! grep -qF "$end" "$agents"; then
  echo "$agents has the start marker but not the end marker. Fix it first." >&2
  exit 1
fi
{
  echo "$begin"
  cat "$source/assets/AGENTS.md"
  echo "$end"
} > "$work/block"
if grep -qF "$begin" "$agents"; then
  awk -v begin="$begin" -v end="$end" -v block="$work/block" '
    $0 == begin { while ((getline line < block) > 0) print line; skip = 1 }
    !skip { print }
    $0 == end { skip = 0 }
  ' "$agents" > "$work/agents"
else
  { cat "$agents"; [ ! -s "$agents" ] || echo; cat "$work/block"; } > "$work/agents"
fi
cat "$work/agents" > "$agents"
echo "Wrote the rules to AGENTS.md"

# 2. The skill.
skill="$project/.agents/skills/$name"
rm -rf "$skill"
mkdir -p "$project/.agents/skills" "$project/.claude/skills"
cp -R "$source" "$skill"
link="$project/.claude/skills/$name"
if [ -L "$link" ] || [ ! -e "$link" ]; then
  ln -sfn "../../.agents/skills/$name" "$link"
  echo "Added the skill to .agents/skills and .claude/skills"
else
  echo "Added the skill to .agents/skills. Left $link as it is, since it is not a link."
fi

# 3. Claude Code skips AGENTS.md when a CLAUDE.md exists and does not import it.
for file in CLAUDE.md .claude/CLAUDE.md; do
  if [ -f "$project/$file" ] && ! grep -q 'AGENTS\.md' "$project/$file"; then
    import="@AGENTS.md"
    [ "$file" = "CLAUDE.md" ] || import="@../AGENTS.md"
    echo "Claude Code reads $file and not AGENTS.md. Add this line to it: $import"
  fi
done
