# Capstone — Terraform (provision)

> 🚧 stub. Provision fleet VM cho dự án 3-tier rồi xuất inventory cho Ansible.

## 🎯 Mục tiêu
- [ ] Module hóa "vm" để tạo lb / web1 / web2 / db.
- [ ] Cấu hình network nội bộ + SSH key.
- [ ] Dùng remote state (MinIO) như [terraform/02-state-backend](../../terraform/02-state-backend/).
- [ ] Output → render `../ansible/inventory.ini` (qua `local_file` hoặc `terraform output`).

→ Xem kiến trúc tổng: [../README.md](../README.md)
