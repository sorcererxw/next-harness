#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TEST_TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TEST_TMPDIR"' EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

assert_contains() {
  local haystack="$1"
  local needle="$2"
  if [[ "$haystack" != *"$needle"* ]]; then
    fail "expected output to contain '$needle' but got: $haystack"
  fi
}

assert_file_contains() {
  local path="$1"
  local needle="$2"
  [[ -f "$path" ]] || fail "expected file to exist: $path"
  if ! grep -Fq "$needle" "$path"; then
    fail "expected $path to contain '$needle'"
  fi
}

assert_json_contains() {
  local haystack="$1"
  local needle="$2"
  if [[ "$haystack" != *"$needle"* ]]; then
    fail "expected json output to contain '$needle' but got: $haystack"
  fi
}

test_detect_project_for_next_app() {
  local project_dir="$TEST_TMPDIR/project-detect"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0",
    "react": "19.0.0"
  }
}
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/detect-project.sh" "$project_dir")"
  assert_contains "$output" "package_manager=unknown"
  assert_contains "$output" "has_next=true"
  assert_contains "$output" "router=app"
}

test_detect_project_for_monorepo_pnpm() {
  local project_dir="$TEST_TMPDIR/project-monorepo"
  mkdir -p "$project_dir/src/pages"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0",
    "tailwindcss": "4.0.0"
  }
}
EOF
  : > "$project_dir/pnpm-lock.yaml"
  cat > "$project_dir/pnpm-workspace.yaml" <<'EOF'
packages:
  - apps/*
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/detect-project.sh" "$project_dir")"
  assert_contains "$output" "package_manager=pnpm"
  assert_contains "$output" "router=pages"
  assert_contains "$output" "has_tailwind=true"
  assert_contains "$output" "repo_mode=monorepo"
}

test_detect_db_for_prisma_postgres() {
  local project_dir="$TEST_TMPDIR/project-db"
  mkdir -p "$project_dir/prisma"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "@prisma/client": "6.0.0",
    "pg": "8.0.0"
  }
}
EOF
  cat > "$project_dir/prisma/schema.prisma" <<'EOF'
datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/detect-db.sh" "$project_dir")"
  assert_contains "$output" "database_engine=postgres"
  assert_contains "$output" "access_layer=prisma"
}

test_optimize_project_creates_bootstrap_and_workspaces() {
  local project_dir="$TEST_TMPDIR/project-optimize"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0"
  }
}
EOF

  "$ROOT_DIR/scripts/next-harness/optimize-project.sh" "$project_dir" >/dev/null

  assert_file_contains "$project_dir/AGENTS.md" "## Next Harness"
  assert_file_contains "$project_dir/AGENTS.md" 'prefer invoking `next-harness`'
  [[ -d "$project_dir/dev/pages" ]] || fail "expected dev/pages to exist"
  [[ -d "$project_dir/dev/jobs" ]] || fail "expected dev/jobs to exist"
  [[ -f "$project_dir/dev/pages/template.app-page.tsx" ]] || fail "expected app router page template to exist"
  [[ -f "$project_dir/dev/jobs/template.route.ts" ]] || fail "expected app router route template to exist"
}

test_optimize_project_preserves_existing_agents_content() {
  local project_dir="$TEST_TMPDIR/project-optimize-existing"
  mkdir -p "$project_dir"
  cat > "$project_dir/AGENTS.md" <<'EOF'
# Project Rules

## Existing Section

Keep this content.
EOF

  "$ROOT_DIR/scripts/next-harness/optimize-project.sh" "$project_dir" >/dev/null

  assert_file_contains "$project_dir/AGENTS.md" "# Project Rules"
  assert_file_contains "$project_dir/AGENTS.md" "## Existing Section"
  assert_file_contains "$project_dir/AGENTS.md" "Keep this content."
  assert_file_contains "$project_dir/AGENTS.md" "## Next Harness"
}

test_optimize_project_replaces_existing_next_harness_section() {
  local project_dir="$TEST_TMPDIR/project-optimize-replace"
  mkdir -p "$project_dir"
  cat > "$project_dir/AGENTS.md" <<'EOF'
# Project Rules

## Next Harness

outdated bootstrap text

## Local Notes

keep this too
EOF

  "$ROOT_DIR/scripts/next-harness/optimize-project.sh" "$project_dir" >/dev/null

  local section_count
  section_count="$(grep -c '^## Next Harness$' "$project_dir/AGENTS.md")"
  [[ "$section_count" -eq 1 ]] || fail "expected one Next Harness section, got $section_count"
  if grep -Fq "outdated bootstrap text" "$project_dir/AGENTS.md"; then
    fail "expected outdated bootstrap text to be replaced"
  fi
  assert_file_contains "$project_dir/AGENTS.md" "## Local Notes"
  assert_file_contains "$project_dir/AGENTS.md" "keep this too"
}

test_init_project_outputs_official_npx_command() {
  local output
  output="$("$ROOT_DIR/scripts/next-harness/init-project.sh" my-app)"
  assert_contains "$output" "npx create-next-app@latest my-app"
  assert_contains "$output" "--ts"
  assert_contains "$output" "--eslint"
  assert_contains "$output" "--app"
}

test_init_project_outputs_pnpm_dlx_command() {
  local output
  output="$("$ROOT_DIR/scripts/next-harness/init-project.sh" my-app pnpm)"
  assert_contains "$output" "pnpm dlx create-next-app@latest my-app"
  assert_contains "$output" "--use-pnpm"
}

test_init_project_infers_pnpm_from_cwd() {
  local project_dir="$TEST_TMPDIR/project-init-pnpm"
  mkdir -p "$project_dir"
  : > "$project_dir/pnpm-lock.yaml"

  local output
  output="$(cd "$project_dir" && "$ROOT_DIR/scripts/next-harness/init-project.sh" my-app)"
  assert_contains "$output" "pnpm dlx create-next-app@latest my-app"
  assert_contains "$output" "--use-pnpm"
}

test_route_task_classifies_init() {
  local project_dir="$TEST_TMPDIR/project-route-init"
  mkdir -p "$project_dir"
  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" "$project_dir" "create a new next.js app")"
  assert_contains "$output" "selected_skill=next-harness-init"
}

test_route_task_classifies_optimize_without_agents() {
  local project_dir="$TEST_TMPDIR/project-route-optimize"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0"
  }
}
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" "$project_dir" "fix this project")"
  assert_contains "$output" "selected_skill=next-harness-optimize"
}

test_route_task_classifies_runtime() {
  local project_dir="$TEST_TMPDIR/project-route-runtime"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0"
  }
}
EOF
  cat > "$project_dir/AGENTS.md" <<'EOF'
## Next Harness
bootstrap
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" "$project_dir" "the app has a runtime error during build")"
  assert_contains "$output" "selected_skill=next-harness-debug-runtime"
  assert_contains "$output" "primary_tool=nextjs_mcp"
  assert_contains "$output" "verification_path=re-run framework diagnostics and rebuild the affected path"
}

test_route_task_classifies_ui() {
  local project_dir="$TEST_TMPDIR/project-route-ui"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0"
  }
}
EOF
  cat > "$project_dir/AGENTS.md" <<'EOF'
## Next Harness
bootstrap
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" "$project_dir" "the button click interaction is broken in the ui")"
  assert_contains "$output" "selected_skill=next-harness-debug-ui"
  assert_contains "$output" "primary_tool=playwright"
  assert_contains "$output" "verification_path=replay the browser interaction that originally failed"
}

test_route_task_classifies_route() {
  local project_dir="$TEST_TMPDIR/project-route-route"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0"
  }
}
EOF
  cat > "$project_dir/AGENTS.md" <<'EOF'
## Next Harness
bootstrap
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" "$project_dir" "the api route returns the wrong status code")"
  assert_contains "$output" "selected_skill=next-harness-debug-route"
  assert_contains "$output" "primary_tool=curl"
  assert_contains "$output" "verification_path=re-run the same request and compare the response contract"
}

test_route_task_classifies_data() {
  local project_dir="$TEST_TMPDIR/project-route-data"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0"
  }
}
EOF
  cat > "$project_dir/AGENTS.md" <<'EOF'
## Next Harness
bootstrap
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" "$project_dir" "the database records look wrong after migration")"
  assert_contains "$output" "selected_skill=next-harness-debug-data"
  assert_contains "$output" "primary_tool=direct_db_access"
  assert_contains "$output" "verification_path=re-check the same records, schema, or queries against live data"
}

test_route_task_classifies_data_from_db_stack_context() {
  local project_dir="$TEST_TMPDIR/project-route-data-context"
  mkdir -p "$project_dir/app" "$project_dir/prisma"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0",
    "@prisma/client": "6.0.0",
    "pg": "8.0.0"
  }
}
EOF
  cat > "$project_dir/prisma/schema.prisma" <<'EOF'
datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}
EOF
  cat > "$project_dir/AGENTS.md" <<'EOF'
## Next Harness
bootstrap
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" "$project_dir" "the prisma layer looks suspicious")"
  assert_contains "$output" "selected_skill=next-harness-debug-data"
}

test_route_task_classifies_dev_pages() {
  local project_dir="$TEST_TMPDIR/project-route-pages"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0"
  }
}
EOF
  cat > "$project_dir/AGENTS.md" <<'EOF'
## Next Harness
bootstrap
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" "$project_dir" "create a temporary review page for human validation")"
  assert_contains "$output" "selected_skill=next-harness-dev-pages"
}

test_route_task_classifies_dev_jobs() {
  local project_dir="$TEST_TMPDIR/project-route-jobs"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0"
  }
}
EOF
  cat > "$project_dir/AGENTS.md" <<'EOF'
## Next Harness
bootstrap
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" "$project_dir" "create a temporary debug job endpoint")"
  assert_contains "$output" "selected_skill=next-harness-dev-jobs"
}

test_route_task_supports_json_output() {
  local project_dir="$TEST_TMPDIR/project-route-json"
  mkdir -p "$project_dir/app"
  cat > "$project_dir/package.json" <<'EOF'
{
  "name": "demo",
  "dependencies": {
    "next": "16.0.0"
  }
}
EOF
  cat > "$project_dir/AGENTS.md" <<'EOF'
## Next Harness
bootstrap
EOF

  local output
  output="$("$ROOT_DIR/scripts/next-harness/route-task.sh" --json "$project_dir" "the api route returns the wrong status code")"
  assert_json_contains "$output" '"selected_skill":"next-harness-debug-route"'
  assert_json_contains "$output" '"primary_tool":"curl"'
  assert_json_contains "$output" '"verification_path":"re-run the same request and compare the response contract"'
}

test_ensure_dev_pages_creates_index() {
  local project_dir="$TEST_TMPDIR/project-pages"
  mkdir -p "$project_dir/app"

  "$ROOT_DIR/scripts/next-harness/ensure-dev-pages.sh" "$project_dir" >/dev/null

  [[ -d "$project_dir/dev/pages" ]] || fail "expected dev/pages to exist"
  assert_file_contains "$project_dir/dev/pages/README.md" "/dev/pages/*"
  assert_file_contains "$project_dir/dev/pages/index.md" "Temporary UI validation pages"
  assert_file_contains "$project_dir/dev/pages/index.md" "/dev/review/<slug>"
  assert_file_contains "$project_dir/dev/pages/index.md" "app/dev/review/<slug>/page.tsx"
  assert_file_contains "$project_dir/dev/pages/template.app-page.tsx" "export default function DevReviewPage"
}

test_ensure_dev_jobs_creates_index() {
  local project_dir="$TEST_TMPDIR/project-jobs"
  mkdir -p "$project_dir/pages/api"

  "$ROOT_DIR/scripts/next-harness/ensure-dev-jobs.sh" "$project_dir" >/dev/null

  [[ -d "$project_dir/dev/jobs" ]] || fail "expected dev/jobs to exist"
  assert_file_contains "$project_dir/dev/jobs/README.md" "/dev/jobs/*"
  assert_file_contains "$project_dir/dev/jobs/index.md" "Temporary controlled debug endpoints"
  assert_file_contains "$project_dir/dev/jobs/index.md" "/api/dev/jobs/<slug>"
  assert_file_contains "$project_dir/dev/jobs/index.md" "pages/api/dev/jobs/<slug>.ts"
  assert_file_contains "$project_dir/dev/jobs/template.api.ts" "export default function handler"
}

main() {
  test_detect_project_for_next_app
  test_detect_project_for_monorepo_pnpm
  test_detect_db_for_prisma_postgres
  test_optimize_project_creates_bootstrap_and_workspaces
  test_optimize_project_preserves_existing_agents_content
  test_optimize_project_replaces_existing_next_harness_section
  test_init_project_outputs_official_npx_command
  test_init_project_outputs_pnpm_dlx_command
  test_init_project_infers_pnpm_from_cwd
  test_route_task_classifies_init
  test_route_task_classifies_optimize_without_agents
  test_route_task_classifies_runtime
  test_route_task_classifies_ui
  test_route_task_classifies_route
  test_route_task_classifies_data
  test_route_task_classifies_data_from_db_stack_context
  test_route_task_classifies_dev_pages
  test_route_task_classifies_dev_jobs
  test_route_task_supports_json_output
  test_ensure_dev_pages_creates_index
  test_ensure_dev_jobs_creates_index
  echo "PASS: next-harness smoke tests"
}

main "$@"
