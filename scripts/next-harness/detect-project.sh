#!/usr/bin/env bash
set -euo pipefail

# Detect basic project characteristics for next-harness workflows.
target_dir="${1:-.}"

if [[ ! -d "$target_dir" ]]; then
  echo "target directory does not exist: $target_dir" >&2
  exit 1
fi

package_manager="unknown"
if [[ -f "$target_dir/pnpm-lock.yaml" ]]; then
  package_manager="pnpm"
elif [[ -f "$target_dir/package-lock.json" ]]; then
  package_manager="npm"
elif [[ -f "$target_dir/yarn.lock" ]]; then
  package_manager="yarn"
elif [[ -f "$target_dir/bun.lockb" || -f "$target_dir/bun.lock" ]]; then
  package_manager="bun"
fi

has_next="false"
if [[ -f "$target_dir/package.json" ]] && grep -Eq '"next"' "$target_dir/package.json"; then
  has_next="true"
fi

router="unknown"
if [[ -d "$target_dir/app" || -d "$target_dir/src/app" ]]; then
  router="app"
elif [[ -d "$target_dir/pages" || -d "$target_dir/src/pages" ]]; then
  router="pages"
fi

has_src="false"
if [[ -d "$target_dir/src" ]]; then
  has_src="true"
fi

has_tailwind="false"
if compgen -G "$target_dir/tailwind.config.*" >/dev/null || grep -Eq '"tailwindcss"' "$target_dir/package.json" 2>/dev/null; then
  has_tailwind="true"
fi

has_shadcn="false"
if [[ -f "$target_dir/components.json" ]]; then
  has_shadcn="true"
fi

has_agents_md="false"
if [[ -f "$target_dir/AGENTS.md" ]]; then
  has_agents_md="true"
fi

repo_mode="single"
if [[ -f "$target_dir/pnpm-workspace.yaml" || -f "$target_dir/turbo.json" || -f "$target_dir/nx.json" ]]; then
  repo_mode="monorepo"
fi

printf 'package_manager=%s\n' "$package_manager"
printf 'has_next=%s\n' "$has_next"
printf 'router=%s\n' "$router"
printf 'has_src=%s\n' "$has_src"
printf 'has_tailwind=%s\n' "$has_tailwind"
printf 'has_shadcn=%s\n' "$has_shadcn"
printf 'has_agents_md=%s\n' "$has_agents_md"
printf 'repo_mode=%s\n' "$repo_mode"
