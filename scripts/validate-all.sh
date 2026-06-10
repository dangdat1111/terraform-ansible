#!/usr/bin/env bash
# Chạy fmt-check + validate cho mọi thư mục Terraform có file .tf.
# Dùng để kiểm tra nhanh trước khi commit. Cần: terraform.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0

# Tìm mọi dir chứa .tf (bỏ .terraform, examples ẩn)
while IFS= read -r dir; do
  echo "── $dir"
  ( cd "$dir"
    terraform fmt -check -recursive >/dev/null 2>&1 || { echo "  ✗ fmt cần chạy: terraform fmt"; exit 1; }
    terraform init -backend=false -input=false >/dev/null 2>&1 || { echo "  ✗ init lỗi"; exit 1; }
    terraform validate >/dev/null 2>&1 || { echo "  ✗ validate lỗi"; exit 1; }
    echo "  ✓ ok"
  ) || fail=1
done < <(find "$ROOT" -name '*.tf' -not -path '*/.terraform/*' -exec dirname {} \; | sort -u)

[ "$fail" -eq 0 ] && echo "✅ Tất cả Terraform hợp lệ." || { echo "❌ Có lỗi ở trên."; exit 1; }
