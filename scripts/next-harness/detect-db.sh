#!/usr/bin/env bash
set -euo pipefail

# Detect common database stacks for next-harness data workflows.
target_dir="${1:-.}"

if [[ ! -d "$target_dir" ]]; then
  echo "target directory does not exist: $target_dir" >&2
  exit 1
fi

package_json="$target_dir/package.json"
schema_file="$target_dir/prisma/schema.prisma"

access_layer="unknown"
database_engine="unknown"

if [[ -f "$package_json" ]]; then
  if grep -Eq '"@prisma/client"' "$package_json"; then
    access_layer="prisma"
  elif grep -Eq '"drizzle-orm"' "$package_json"; then
    access_layer="drizzle"
  elif grep -Eq '"kysely"' "$package_json"; then
    access_layer="kysely"
  elif grep -Eq '"mysql2"' "$package_json"; then
    access_layer="mysql2"
  elif grep -Eq '"better-sqlite3"' "$package_json"; then
    access_layer="better-sqlite3"
  elif grep -Eq '"pg"' "$package_json"; then
    access_layer="pg"
  fi
fi

if [[ -f "$schema_file" ]]; then
  if grep -Eq 'provider[[:space:]]*=[[:space:]]*"postgresql"' "$schema_file"; then
    database_engine="postgres"
  elif grep -Eq 'provider[[:space:]]*=[[:space:]]*"mysql"' "$schema_file"; then
    database_engine="mysql"
  elif grep -Eq 'provider[[:space:]]*=[[:space:]]*"sqlite"' "$schema_file"; then
    database_engine="sqlite"
  fi
fi

if [[ "$database_engine" == "unknown" && -f "$package_json" ]]; then
  if grep -Eq '"pg"|@neondatabase/serverless|@supabase/supabase-js' "$package_json"; then
    database_engine="postgres"
  elif grep -Eq '"mysql2"' "$package_json"; then
    database_engine="mysql"
  elif grep -Eq '"better-sqlite3"|@libsql/client|sqlite3' "$package_json"; then
    database_engine="sqlite"
  fi
fi

printf 'database_engine=%s\n' "$database_engine"
printf 'access_layer=%s\n' "$access_layer"
