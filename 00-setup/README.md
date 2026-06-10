# 00 - Setup môi trường

> Cài đặt và **verify** toàn bộ công cụ trước khi vào bài học. Đừng bỏ qua bước verify VirtualBox — nó quyết định lab chạy được hay không.

## 🎯 Mục tiêu
- [ ] Cài Terraform, Ansible, Vagrant, VirtualBox, (tùy chọn) tflint/terraform-docs, MinIO.
- [ ] Verify VirtualBox tạo được 1 VM Linux trên máy.
- [ ] Nếu VirtualBox không chạy (máy Apple Silicon) → chọn fallback.

## ⚠️ Đọc trước: máy này là macOS Apple Silicon (arm64)
VirtualBox trên Apple Silicon mới ở mức **developer preview**, chỉ chạy guest ARM và thường **không ổn định**. Khả năng cao bạn cần fallback. Quyết theo cây sau:

```
Máy của bạn là gì?
├─ Mac Intel (x86_64) ........... VirtualBox chạy tốt → dùng VirtualBox + Vagrant
├─ Mac Apple Silicon (arm64) .... VirtualBox preview hay lỗi → ƯU TIÊN fallback:
│     • Multipass (Canonical)  → VM Ubuntu nhẹ, lệnh đơn giản  ← khuyến nghị
│     • Lima / colima          → VM Linux qua QEMU
│     • UTM (QEMU GUI)         → giống VirtualBox nhất về trải nghiệm
└─ Có máy/server Linux riêng .... tốt nhất: VirtualBox/KVM chạy mượt
```

> Mọi fallback đều cho ra **VM Linux có SSH** — Ansible/Terraform target gần như không đổi, chỉ khác cách tạo VM. Tài liệu sẽ ghi cả 2 đường (VirtualBox và Multipass) ở các bài cần VM.

**Kiểm tra kiến trúc máy:**
```bash
uname -m        # arm64 = Apple Silicon · x86_64 = Intel
```

## 1. Công cụ cốt lõi (đã có sẵn / cần cài)

| Công cụ | Kiểm tra | Cài (macOS, Homebrew) |
|---------|----------|------------------------|
| Terraform | `terraform version` | `brew install terraform` *(máy này đã có v1.15.5)* |
| Python 3 | `python3 --version` | đã có (3.9.6) |
| Docker | `docker --version` | đã có — dùng cho MinIO & lab docker |
| Ansible | `ansible --version` | `pipx install --include-deps ansible` *(hoặc `pip3 install ansible`)* |
| Vagrant | `vagrant --version` | `brew install --cask vagrant` |
| VirtualBox | `VBoxManage --version` | `brew install --cask virtualbox` |
| tflint *(tùy chọn)* | `tflint --version` | `brew install tflint` |
| terraform-docs *(tùy chọn)* | `terraform-docs --version` | `brew install terraform-docs` |
| ansible-lint *(tùy chọn)* | `ansible-lint --version` | `pipx install ansible-lint` |

> Khuyến nghị `pipx` cho Ansible để khỏi đụng Python hệ thống: `brew install pipx && pipx ensurepath`.

## 2. Verify VirtualBox (đường chính)
```bash
VBoxManage --version            # in ra version => OK
vagrant --version

# Test nhanh bằng Vagrant (tạo 1 VM rồi xóa)
mkdir -p /tmp/vbox-test && cd /tmp/vbox-test
vagrant init bento/ubuntu-22.04 --minimal
vagrant up                      # nếu UP thành công => VirtualBox chạy tốt
vagrant ssh -c "uname -a"
vagrant destroy -f && cd - && rm -rf /tmp/vbox-test
```
- **Thành công** → dùng VirtualBox cho toàn bộ lab.
- **Lỗi** (hay gặp trên Apple Silicon) → chuyển mục 3.

## 3. Fallback: Multipass (khuyến nghị cho Apple Silicon)
```bash
brew install --cask multipass
multipass launch --name test 22.04      # tạo VM Ubuntu
multipass exec test -- uname -a
multipass list
multipass delete test && multipass purge
```
VM có IP riêng + SSH → khai báo vào Ansible inventory như host thật. Các bài cần VM sẽ kèm hướng dẫn Multipass song song.

## 4. MinIO (cho bài terraform/02-state-backend — remote state)
Chạy bằng Docker khi tới bài đó:
```bash
docker run -d --name minio -p 9000:9000 -p 9001:9001 \
  -e MINIO_ROOT_USER=minioadmin -e MINIO_ROOT_PASSWORD=minioadmin \
  quay.io/minio/minio server /data --console-address ":9001"
# Console: http://localhost:9001  (minioadmin / minioadmin)
```
> Chỉ cần khi học state backend; chưa cần ở bài 01.

## 5. Cấu hình SSH cho Ansible (khi đã có VM)
- Tạo key dùng riêng cho lab: `ssh-keygen -t ed25519 -f ~/.ssh/lab_ed25519 -N ""`.
- Thêm public key vào VM (Vagrant tự lo; Multipass dùng `cloud-init` hoặc `ssh-copy-id`).
- Verify: `ansible all -i inventory -m ping` (sau khi vào bài Ansible).

## ✅ Checklist hoàn tất setup
- [ ] `terraform version` OK
- [ ] `ansible --version` OK
- [ ] Tạo + xóa được 1 VM Linux (VirtualBox **hoặc** Multipass)
- [ ] (Để dành) Docker chạy được MinIO khi tới bài 02

→ Xong thì sang [terraform/01-basics](../terraform/01-basics/).
