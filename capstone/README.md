# Capstone — Dự án 3-tier kết hợp Terraform + Ansible

> 🚧 stub — làm sau khi xong Phần 1 (Terraform) và Phần 2 (Ansible). Đây là nơi ghép mọi thứ lại theo pattern thực tế.

Mô phỏng kiến trúc 3-tier trên fleet VirtualBox VM, áp dụng pattern production (xem [docs/production-patterns.md](../docs/production-patterns.md) và [docs/cloud-mapping.md](../docs/cloud-mapping.md)).

## 🎯 Mục tiêu
- [ ] **Terraform** provision fleet VM + network, rồi **xuất inventory** cho Ansible.
- [ ] **Ansible** cấu hình từng tier bằng roles.
- [ ] Thấy rõ ranh giới: Terraform = hạ tầng, Ansible = cấu hình/app.
- [ ] Áp remote state (MinIO), tách env, secrets bằng vault.

## 🏗️ Kiến trúc (dự kiến)
```
            [ lb ]  HAProxy/nginx  (↔ ALB/Cloud LB)
              │
       ┌──────┴──────┐
    [ web1 ]      [ web2 ]   nginx + app   (↔ EC2/GCE/Azure VM trong ASG/MIG)
       └──────┬──────┘
            [ db ]   PostgreSQL            (↔ RDS/Cloud SQL)
```

## 📂 Cấu trúc
- [`terraform/`](terraform/) — tạo VM (lb, web1, web2, db) + network, output inventory.
- [`ansible/`](ansible/) — roles: `common`, `web`, `app`, `db`, `monitoring`; `site.yml`.

## 🔗 Luồng chạy (dự kiến)
1. `cd terraform && terraform apply` → tạo VM + sinh `../ansible/inventory.ini`.
2. `cd ../ansible && ansible-playbook -i inventory.ini site.yml --check --diff` → rồi chạy thật.
3. Truy cập app qua IP của `lb`.

→ Quay lại [README gốc](../README.md).
