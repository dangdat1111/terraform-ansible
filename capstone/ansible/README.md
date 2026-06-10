# Capstone — Ansible (configure)

> 🚧 stub. Cấu hình các VM do Terraform tạo, bằng roles tái sử dụng.

## 🎯 Mục tiêu
- [ ] Roles: `common` (user/ssh/baseline), `web` (nginx), `app`, `db` (postgres), `monitoring`.
- [ ] `site.yml` map group (lb/web/db) → roles.
- [ ] Secrets DB bằng `ansible-vault` (xem [ansible/05-vault-secrets](../../ansible/05-vault-secrets/)).
- [ ] Rolling update `serial:` cho tier web.
- [ ] Đọc `inventory.ini` sinh từ Terraform.

→ Xem kiến trúc tổng: [../README.md](../README.md)
