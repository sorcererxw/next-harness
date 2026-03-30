#!/usr/bin/env bash
set -euo pipefail

# Print the official CLI command that should be used to scaffold a Next.js app.
target_name="${1:-}"
package_manager="${2:-}"

if [[ -z "$target_name" ]]; then
  echo "usage: init-project.sh <target-name> [package-manager]" >&2
  exit 1
fi

if [[ -z "$package_manager" ]]; then
  if [[ -f "pnpm-lock.yaml" ]]; then
    package_manager="pnpm"
  elif [[ -f "package-lock.json" ]]; then
    package_manager="npm"
  elif [[ -f "yarn.lock" ]]; then
    package_manager="yarn"
  elif [[ -f "bun.lockb" || -f "bun.lock" ]]; then
    package_manager="bun"
  else
    package_manager="npm"
  fi
fi

case "$package_manager" in
  pnpm)
    base_cmd="pnpm dlx create-next-app@latest"
    package_flag="--use-pnpm"
    ;;
  yarn)
    base_cmd="yarn dlx create-next-app@latest"
    package_flag="--use-yarn"
    ;;
  bun)
    base_cmd="bunx create-next-app@latest"
    package_flag="--use-bun"
    ;;
  npm|unknown|"")
    base_cmd="npx create-next-app@latest"
    package_flag="--use-npm"
    ;;
  *)
    echo "unsupported package manager: $package_manager" >&2
    exit 1
    ;;
esac

printf '%s %s --ts --eslint --app --src-dir --import-alias "@/*" %s\n' \
  "$base_cmd" \
  "$target_name" \
  "$package_flag"
