#!/usr/bin/env bash
set -euo pipefail

# Apply a patch strictly: skip only if already applied, fail on any conflict.
patch_file=${1:?Usage: apply-patch.sh PATCH_FILE}
if [[ ! -f $patch_file ]]; then
  echo "Patch file not found: $patch_file" >&2
  exit 1
fi

patch_name=$(basename "$patch_file")

if git apply --check "$patch_file" >/dev/null 2>&1; then
  git apply "$patch_file"
  echo "Applied patch: $patch_name"
elif git apply --reverse --check "$patch_file" >/dev/null 2>&1; then
  echo "Patch already applied (skipped): $patch_name"
elif patch --batch --forward --dry-run -p1 -F 3 < "$patch_file" >/dev/null 2>&1; then
  patch --batch --forward -p1 -F 3 < "$patch_file"
  echo "Applied patch with fuzz<=3: $patch_name"
elif patch --batch --reverse --dry-run -p1 -F 3 < "$patch_file" >/dev/null 2>&1; then
  echo "Patch already applied (skipped): $patch_name"
else
  echo "Failed to apply patch cleanly: $patch_name" >&2
  patch --batch --forward --dry-run -p1 -F 3 < "$patch_file" >&2 || true
  exit 1
fi
