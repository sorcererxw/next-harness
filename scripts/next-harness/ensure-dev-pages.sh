#!/usr/bin/env bash
set -euo pipefail

# Create or verify temporary /dev/pages workspace conventions.
target_dir="${1:-.}"
pages_dir="$target_dir/dev/pages"
readme_path="$pages_dir/README.md"
index_path="$pages_dir/index.md"
router="unknown"

if [[ -d "$target_dir/app" || -d "$target_dir/src/app" ]]; then
  router="app"
elif [[ -d "$target_dir/pages" || -d "$target_dir/src/pages" ]]; then
  router="pages"
fi

mkdir -p "$pages_dir"

cat > "$readme_path" <<'EOF'
# /dev/pages

Use `/dev/pages/*` for temporary human-reviewed UI validation pages.

- keep pages discoverable from a local index or README
- make the review question explicit
- remove the page when it is no longer needed
EOF

cat > "$index_path" <<'EOF'
# dev/pages index

Temporary UI validation pages should be linked from this file.

## Temporary UI validation pages

- Add one line per temporary page.
- Include the route or path.
- Include the exact review question for the human reviewer.
EOF

if [[ "$router" == "app" ]]; then
  cat >> "$index_path" <<'EOF'

## Recommended app-router mapping

- public review path: `/dev/review/<slug>`
- copy target: `app/dev/review/<slug>/page.tsx`
- start from: `dev/pages/template.app-page.tsx`
EOF
elif [[ "$router" == "pages" ]]; then
  cat >> "$index_path" <<'EOF'

## Recommended pages-router mapping

- public review path: `/dev/review/<slug>`
- copy target: `pages/dev/review/<slug>.tsx`
- start from: `dev/pages/template.pages-page.tsx`
EOF
else
  cat >> "$index_path" <<'EOF'

## Recommended mapping

- public review path: `/dev/review/<slug>`
- choose the route layout that matches the repository router
EOF
fi

if [[ "$router" == "app" ]]; then
  cat > "$pages_dir/template.app-page.tsx" <<'EOF'
export default function DevReviewPage() {
  return (
    <main>
      <h1>Temporary UI validation page</h1>
      <p>Use this page to validate a focused UI question before merging changes.</p>
    </main>
  );
}
EOF
elif [[ "$router" == "pages" ]]; then
  cat > "$pages_dir/template.pages-page.tsx" <<'EOF'
export default function DevReviewPage() {
  return (
    <main>
      <h1>Temporary UI validation page</h1>
      <p>Use this page to validate a focused UI question before merging changes.</p>
    </main>
  );
}
EOF
fi

printf 'dev_pages_dir=%s\n' "$pages_dir"
