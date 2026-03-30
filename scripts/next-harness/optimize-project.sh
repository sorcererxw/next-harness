#!/usr/bin/env bash
set -euo pipefail

# Prepare a target repository for next-harness bootstrap rules.
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/../.." && pwd)"
target_dir="${1:-.}"
agents_path="$target_dir/AGENTS.md"
template_path="$repo_root/docs/templates/next-harness-agents-section.md"
temp_file="$(mktemp)"
trap 'rm -f "$temp_file"' EXIT

if [[ ! -d "$target_dir" ]]; then
  echo "target directory does not exist: $target_dir" >&2
  exit 1
fi

[[ -f "$template_path" ]] || {
  echo "missing AGENTS template: $template_path" >&2
  exit 1
}

"$script_dir/ensure-dev-pages.sh" "$target_dir" >/dev/null
"$script_dir/ensure-dev-jobs.sh" "$target_dir" >/dev/null

if [[ ! -f "$agents_path" ]]; then
  cp "$template_path" "$agents_path"
else
  awk '
    BEGIN { skip = 0 }
    /^## Next Harness$/ { skip = 1; next }
    skip && /^## / { skip = 0 }
    !skip { print }
  ' "$agents_path" > "$temp_file"

  if [[ -s "$temp_file" ]]; then
    printf '\n' >> "$temp_file"
  fi
  cat "$template_path" >> "$temp_file"
  mv "$temp_file" "$agents_path"
fi

printf 'agents_md=%s\n' "$agents_path"
