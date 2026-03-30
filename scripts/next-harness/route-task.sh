#!/usr/bin/env bash
set -euo pipefail

# Route a natural-language task to the most likely next-harness skill.
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
json_output="false"

if [[ "${1:-}" == "--json" ]]; then
  json_output="true"
  shift
fi

target_dir="${1:-.}"
task_text="${2:-}"

if [[ ! -d "$target_dir" ]]; then
  echo "target directory does not exist: $target_dir" >&2
  exit 1
fi

if [[ -z "$task_text" ]]; then
  echo "usage: route-task.sh <target-dir> <task-text>" >&2
  exit 1
fi

project_state="$("$script_dir/detect-project.sh" "$target_dir")"
db_state="$("$script_dir/detect-db.sh" "$target_dir")"
task_lc="$(printf '%s' "$task_text" | tr '[:upper:]' '[:lower:]')"

selected_skill="next-harness"
reason="default routing entry point"
primary_tool="detect_project"
verification_path="confirm the chosen specialized skill matches the dominant problem"

has_next="false"
has_agents_md="false"
has_known_db="false"
if [[ "$project_state" == *"has_next=true"* ]]; then
  has_next="true"
fi
if [[ "$project_state" == *"has_agents_md=true"* ]]; then
  has_agents_md="true"
fi
if [[ "$db_state" != *"database_engine=unknown"* || "$db_state" != *"access_layer=unknown"* ]]; then
  has_known_db="true"
fi

if [[ "$task_lc" == *"create a new next.js app"* || "$task_lc" == *"create a new nextjs app"* || "$task_lc" == *"scaffold"* || "$task_lc" == *"initialize"* ]]; then
  selected_skill="next-harness-init"
  reason="task describes project creation or scaffolding"
  primary_tool="official_cli"
  verification_path="boot the scaffolded app and then run next-harness-optimize"
elif [[ "$has_next" == "true" && "$has_agents_md" == "false" ]]; then
  selected_skill="next-harness-optimize"
  reason="repository looks like a next project without AGENTS bootstrap"
  primary_tool="optimize_script"
  verification_path="confirm AGENTS bootstrap and dev workspaces were created"
elif [[ "$task_lc" == *"review page"* || "$task_lc" == *"human validation"* || "$task_lc" == *"dev page"* ]]; then
  selected_skill="next-harness-dev-pages"
  reason="task asks for a temporary human-reviewed page"
  primary_tool="dev_pages_workspace"
  verification_path="open the generated review surface and validate the stated question"
elif [[ "$task_lc" == *"debug job"* || "$task_lc" == *"job endpoint"* || "$task_lc" == *"/dev/jobs"* ]]; then
  selected_skill="next-harness-dev-jobs"
  reason="task asks for a temporary controlled endpoint"
  primary_tool="dev_jobs_workspace"
  verification_path="call the generated endpoint through its documented request path"
elif [[ "$task_lc" == *"lighthouse"* || "$task_lc" == *"core web vitals"* || "$task_lc" == *"web vitals"* || "$task_lc" == *"page speed"* || "$task_lc" == *"page-performance"* || "$task_lc" == *"performance audit"* || "$task_lc" == *"页面性能"* || "$task_lc" == *"性能评测"* || "$task_lc" == *"性能审计"* ]]; then
  selected_skill="next-harness-audit-performance"
  reason="task is dominated by page-performance evaluation"
  primary_tool="lighthouse"
  verification_path="re-run Lighthouse against the same page and compare the score and metric changes"
elif [[ "$task_lc" == *"database"* || "$task_lc" == *"migration"* || "$task_lc" == *"record"* || "$task_lc" == *"query"* || "$task_lc" == *"schema"* || "$task_lc" == *"prisma"* || "$task_lc" == *"drizzle"* ]]; then
  selected_skill="next-harness-debug-data"
  reason="task is dominated by data or schema concerns"
  primary_tool="direct_db_access"
  verification_path="re-check the same records, schema, or queries against live data"
elif [[ "$has_known_db" == "true" && ( "$task_lc" == *"seed"* || "$task_lc" == *"model"* || "$task_lc" == *"orm"* ) ]]; then
  selected_skill="next-harness-debug-data"
  reason="task references data-layer concerns in a repository with a detected database stack"
  primary_tool="direct_db_access"
  verification_path="re-check the same records, schema, or queries against live data"
elif [[ "$task_lc" == *"api route"* || "$task_lc" == *"route returns"* || "$task_lc" == *"status code"* || "$task_lc" == *"header"* || "$task_lc" == *"http"* ]]; then
  selected_skill="next-harness-debug-route"
  reason="task is dominated by route or HTTP behavior"
  primary_tool="curl"
  verification_path="re-run the same request and compare the response contract"
elif [[ "$task_lc" == *" ui "* || "$task_lc" == ui\ * || "$task_lc" == *\ ui || "$task_lc" == *"interaction"* || "$task_lc" == *"button"* || "$task_lc" == *"click"* || "$task_lc" == *"rendering"* || "$task_lc" == *"screen"* ]]; then
  selected_skill="next-harness-debug-ui"
  reason="task is dominated by visible UI behavior"
  primary_tool="playwright"
  verification_path="replay the browser interaction that originally failed"
elif [[ "$task_lc" == *"runtime error"* || "$task_lc" == *"build"* || "$task_lc" == *"compile"* || "$task_lc" == *"exception"* || "$task_lc" == *"render fails"* ]]; then
  selected_skill="next-harness-debug-runtime"
  reason="task is dominated by runtime or framework failure"
  primary_tool="nextjs_mcp"
  verification_path="re-run framework diagnostics and rebuild the affected path"
fi

if [[ "$json_output" == "true" ]]; then
  escaped_reason="${reason//\"/\\\"}"
  escaped_verification_path="${verification_path//\"/\\\"}"
  printf '{"selected_skill":"%s","reason":"%s","primary_tool":"%s","verification_path":"%s"}\n' \
    "$selected_skill" \
    "$escaped_reason" \
    "$primary_tool" \
    "$escaped_verification_path"
else
  printf 'selected_skill=%s\n' "$selected_skill"
  printf 'reason=%s\n' "$reason"
  printf 'primary_tool=%s\n' "$primary_tool"
  printf 'verification_path=%s\n' "$verification_path"
fi
