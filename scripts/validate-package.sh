#!/usr/bin/env bash
# Packs the package with npm and checks that the tarball contains every file
# the CLI needs. Extend FILES_TO_CHECK when adding a module under src/.
set -euo pipefail

FILES_TO_CHECK=(
  dist/cli.js
  dist/program.js
  dist/api.js
  dist/auth.js
  dist/config.js
  dist/query.js
  dist/commands/config.js
  dist/commands/login.js
  dist/commands/mcp.js
  dist/commands/search.js
  dist/commands/serve.js
  LICENSE
  README.md
)

if ! tarball=$(npm pack --quiet) || [ -z "$tarball" ]; then
  echo "❌ npm pack failed"
  exit 1
fi
tarball=$(printf '%s\n' "$tarball" | tail -n 1)
if [ ! -f "$tarball" ]; then
  echo "❌ npm pack package file not found: $tarball"
  exit 1
fi
trap 'rm -f "$tarball"' EXIT

if ! contents=$(tar -tf "$tarball"); then
  echo "❌ Failed to list tarball contents"
  exit 1
fi

missing=()
for file in "${FILES_TO_CHECK[@]}"; do
  if ! grep -qxF "package/$file" <<<"$contents"; then
    missing+=("$file")
  fi
done

if [ "${#missing[@]}" -gt 0 ]; then
  echo "❌ The following files are NOT included in the package: ${missing[*]}"
  exit 1
fi
echo "✅ Package content looks good"
