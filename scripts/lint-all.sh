#!/usr/bin/env bash
# Lint toàn repo nếu công cụ có sẵn (bỏ qua nếu chưa cài).
#   terraform fmt · tflint · ansible-lint
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "── terraform fmt"
terraform fmt -check -recursive "$ROOT" || echo "  (chạy: terraform fmt -recursive)"

if command -v tflint >/dev/null 2>&1; then
  while IFS= read -r dir; do echo "── tflint $dir"; (cd "$dir" && tflint) || true; done \
    < <(find "$ROOT" -name '*.tf' -not -path '*/.terraform/*' -exec dirname {} \; | sort -u)
else
  echo "── tflint: chưa cài (brew install tflint)"
fi

if command -v ansible-lint >/dev/null 2>&1; then
  echo "── ansible-lint"; (cd "$ROOT" && ansible-lint) || true
else
  echo "── ansible-lint: chưa cài (pipx install ansible-lint)"
fi
