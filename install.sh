#!/usr/bin/env bash
# Installs this fleet's skills, upstream skills, instructions, plugins and remote MCP servers for
# the current user.
# Idempotent: run it after every pull. Each top-level folder with a SKILL.md is a skill, linked
# into Claude Code, Codex and Antigravity. Links, not copies, so a pull updates every skill in
# place.
#
#   ./install.sh            link everything, install missing plugins and MCP servers
#   ./install.sh --force    also replace skill folders that are real folders, not our links
set -euo pipefail

fleet="$(cd "$(dirname "$0")" && pwd)"
force=0
[ "${1:-}" = "--force" ] && force=1

target_dir() {
  case "$1" in
    claude) echo "$HOME/.claude/skills" ;;
    codex) echo "$HOME/.codex/skills" ;;
    agents) echo "$HOME/.agents/skills" ;;
    antigravity) echo "$HOME/.gemini/config/skills" ;;
    *) echo "unknown target '$1'" >&2; return 1 ;;
  esac
}

# Points `dest` at `src`. A link of ours is replaced; anything else is kept (or moved aside with
# --force), so running this on a computer with its own skills changes nothing it did not make.
link() {
  local src="$1" dest="$2"
  if [ -L "$dest" ]; then
    [ "$(readlink "$dest")" = "$src" ] && return 0
    rm "$dest"
  elif [ -e "$dest" ]; then
    if [ "$force" = 1 ]; then
      mv "$dest" "$dest.bak.$(date +%s)"
    else
      echo "skip $dest: not a fleet link (--force moves it aside)" >&2
      return 0
    fi
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "linked $dest"
}

# Skills: every top-level folder with a SKILL.md, for Claude Code, Codex and Antigravity.
for skill in "$fleet"/*/; do
  skill="${skill%/}"
  [ -f "$skill/SKILL.md" ] || continue
  for target in claude codex antigravity; do
    link "$skill" "$(target_dir "$target")/$(basename "$skill")"
  done
done

# A skill removed from the fleet: its link now points at nothing.
for target in claude codex agents antigravity; do
  dir="$(target_dir "$target")"
  [ -d "$dir" ] || continue
  for entry in "$dir"/*; do
    if [ -L "$entry" ] && [[ "$(readlink "$entry")" == "$fleet"/* ]] && [ ! -e "$entry" ]; then
      rm "$entry"
      echo "removed $entry"
    fi
  done
done

# Global instructions: one file for every agent.
link "$fleet/AGENTS.md" "$HOME/.codex/AGENTS.md"
link "$fleet/AGENTS.md" "$HOME/.claude/CLAUDE.md"

# Upstream skills: `source skill` per line (or `source *` for every skill in the repo), installed
# with `npx skills` and updated upstream. One copy goes to ~/.agents/skills, which Codex reads;
# ~/.claude/skills gets a link to it. Antigravity reads ~/.gemini/config/skills. npx reads no input,
# so the loop keeps every line.
normalize_source() {
  local s="${1%/}"
  printf '%s\n' "${s%.git}"
}

source_installed() {
  local target lock="$HOME/.agents/.skill-lock.json" packs="$HOME/.agents/.fleet-packs"
  target="$(normalize_source "$1")"
  [ -f "$lock" ] && [ -f "$packs" ] && grep -Fxq "$target" "$packs" || return 1
  node -e '
    const fs = require("fs");
    const path = require("path");
    const [lockPath, target, ...dirs] = process.argv.slice(1);
    const norm = (s) => String(s || "").replace(/\/+$/, "").replace(/\.git$/, "");
    const data = JSON.parse(fs.readFileSync(lockPath, "utf8"));
    const names = Object.entries(data.skills || {})
      .filter(([, meta]) => norm(meta.sourceUrl) === target || norm(meta.source) === target)
      .map(([name]) => name);
    if (names.length === 0) process.exit(1);
    const ok = names.every((name) => dirs.every((dir) => fs.existsSync(path.join(dir, name))));
    process.exit(ok ? 0 : 1);
  ' "$lock" "$target" "$HOME/.agents/skills" "$HOME/.claude/skills" "$(target_dir antigravity)" \
    2>/dev/null
}

if command -v npx >/dev/null 2>&1; then
  while read -r source skill; do
    [ -z "${source:-}" ] || [[ "$source" == \#* ]] && continue
    if [ "$skill" = "*" ]; then
      source_installed "$source" && continue
      if npx -y skills add "$source" --skill "*" -g -a claude-code codex antigravity -y \
        </dev/null; then
        target="$(normalize_source "$source")"
        mkdir -p "$HOME/.agents"
        grep -Fxq "$target" "$HOME/.agents/.fleet-packs" 2>/dev/null ||
          printf '%s\n' "$target" >>"$HOME/.agents/.fleet-packs"
        echo "installed $source"
      fi
      continue
    fi
    [ -e "$HOME/.agents/skills/$skill" ] && [ -e "$HOME/.claude/skills/$skill" ] &&
      [ -e "$(target_dir antigravity)/$skill" ] && continue
    npx -y skills add "$source" --skill "$skill" -g -a claude-code codex antigravity -y \
      </dev/null && echo "installed $skill"
  done <"$fleet/skills.txt"
else
  echo "npx not found: upstream skills skipped" >&2
fi

# Claude Code plugins: `plugin@marketplace` per line; marketplaces.txt says where each one is.
if command -v claude >/dev/null 2>&1; then
  installed="$(claude plugin list 2>/dev/null || true)"
  known="$(claude plugin marketplace list 2>/dev/null || true)"
  while read -r name source; do
    [ -z "${name:-}" ] || [[ "$name" == \#* ]] && continue
    grep -q "$name" <<<"$known" || claude plugin marketplace add "$source"
  done <"$fleet/marketplaces.txt"
  while read -r plugin; do
    [ -z "${plugin:-}" ] || [[ "$plugin" == \#* ]] && continue
    grep -q "${plugin%@*}" <<<"$installed" && continue
    claude plugin install --scope user "$plugin" && echo "installed $plugin"
  done <"$fleet/plugins.txt"
else
  echo "claude not found: plugins skipped" >&2
fi

# Remote MCP servers: `name url` per line, added at user scope. A name the agent already has is
# kept, so a laptop's local server (Paper Desktop's `paper`) is not replaced by the remote one.
mcp_failed=0
while read -r name url; do
  [ -z "${name:-}" ] || [[ "$name" == \#* ]] && continue
  if command -v claude >/dev/null 2>&1 && ! claude mcp get "$name" </dev/null >/dev/null 2>&1; then
    if claude mcp add --scope user --transport http "$name" "$url" </dev/null >/dev/null; then
      echo "added MCP $name to Claude Code: sign in with /mcp"
    else
      echo "failed to add MCP $name to Claude Code" >&2
      mcp_failed=1
    fi
  fi
  if command -v codex >/dev/null 2>&1 && ! codex mcp get "$name" </dev/null >/dev/null 2>&1; then
    if codex mcp add "$name" --url "$url" </dev/null >/dev/null; then
      echo "added MCP $name to Codex: sign in with codex mcp login $name"
    else
      echo "failed to add MCP $name to Codex" >&2
      mcp_failed=1
    fi
  fi
done <"$fleet/mcp.txt"
exit "$mcp_failed"
