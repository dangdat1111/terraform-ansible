#!/usr/bin/env bash
# In trạng thái các công cụ cần cho repo (xem 00-setup/ để cài).
echo "Kiến trúc máy : $(uname -m)   (arm64 = Apple Silicon → xem fallback trong 00-setup)"
check () { if command -v "$1" >/dev/null 2>&1; then printf "  ✓ %-16s %s\n" "$1" "$("${@:2}" 2>&1 | head -1)"; else printf "  ✗ %-16s chưa cài\n" "$1"; fi; }

echo "Công cụ:"
check terraform     terraform version
check ansible       ansible --version
check ansible-playbook ansible-playbook --version
check vagrant       vagrant --version
check VBoxManage    VBoxManage --version
check multipass     multipass version
check docker        docker --version
check tflint        tflint --version
check terraform-docs terraform-docs --version
check ansible-lint  ansible-lint --version
