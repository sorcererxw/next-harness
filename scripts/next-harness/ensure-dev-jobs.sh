#!/usr/bin/env bash
set -euo pipefail

# Create or verify temporary /dev/jobs workspace conventions.
target_dir="${1:-.}"
jobs_dir="$target_dir/dev/jobs"
readme_path="$jobs_dir/README.md"
index_path="$jobs_dir/index.md"
router="unknown"

if [[ -d "$target_dir/app" || -d "$target_dir/src/app" ]]; then
  router="app"
elif [[ -d "$target_dir/pages" || -d "$target_dir/src/pages" || -d "$target_dir/pages/api" || -d "$target_dir/src/pages/api" ]]; then
  router="pages"
fi

mkdir -p "$jobs_dir"

cat > "$readme_path" <<'EOF'
# /dev/jobs

Use `/dev/jobs/*` for temporary controlled debug endpoints or task routes.

- keep each endpoint narrow and temporary
- make the intended invocation path explicit
- remove the endpoint when it is no longer needed
EOF

cat > "$index_path" <<'EOF'
# dev/jobs index

Temporary controlled debug endpoints should be linked from this file.

## Temporary controlled debug endpoints

- Add one line per temporary endpoint.
- Include the invocation path or curl command.
- Include the exact purpose and cleanup condition.
EOF

if [[ "$router" == "app" ]]; then
  cat >> "$index_path" <<'EOF'

## Recommended app-router mapping

- public endpoint path: `/api/dev/jobs/<slug>`
- copy target: `app/api/dev/jobs/<slug>/route.ts`
- start from: `dev/jobs/template.route.ts`
EOF
elif [[ "$router" == "pages" ]]; then
  cat >> "$index_path" <<'EOF'

## Recommended pages-router mapping

- public endpoint path: `/api/dev/jobs/<slug>`
- copy target: `pages/api/dev/jobs/<slug>.ts`
- start from: `dev/jobs/template.api.ts`
EOF
else
  cat >> "$index_path" <<'EOF'

## Recommended mapping

- public endpoint path: `/api/dev/jobs/<slug>`
- choose the route layout that matches the repository router
EOF
fi

if [[ "$router" == "app" ]]; then
  cat > "$jobs_dir/template.route.ts" <<'EOF'
export async function GET() {
  return Response.json({
    ok: true,
    message: "Temporary debug endpoint",
  });
}
EOF
elif [[ "$router" == "pages" ]]; then
  cat > "$jobs_dir/template.api.ts" <<'EOF'
export default function handler(_req, res) {
  res.status(200).json({
    ok: true,
    message: "Temporary debug endpoint",
  });
}
EOF
fi

printf 'dev_jobs_dir=%s\n' "$jobs_dir"
