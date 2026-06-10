# Production patterns — Cách công ty lớn vận hành Terraform & Ansible

Tổng hợp các pattern thực chiến. Mỗi bài lab sẽ chỉ ra phần liên quan.

## Terraform ở quy mô lớn

### 1. Remote state + locking (bắt buộc khi team > 1 người)
- State local không chia sẻ được và dễ ghi đè nhau. Production dùng **remote backend**: S3 (AWS), GCS (GCP), azurerm (Azure), hoặc Terraform/HCP Cloud.
- **Locking** chặn 2 người apply cùng lúc. S3 backend (TF ≥ 1.10) hỗ trợ `use_lockfile = true` (native, không cần DynamoDB).
- State phải **mã hóa at-rest** + bật **versioning** để rollback.
- Lab tái hiện bằng MinIO (S3-compatible) — xem `terraform/02-state-backend`.

### 2. Tách môi trường (dev / staging / prod)
Hai trường phái:
- **Directory-per-environment** (phổ biến & khuyến nghị ở công ty lớn): mỗi env một thư mục + backend riêng + file `*.tfvars` riêng. Rõ ràng, khó "apply nhầm prod".
- **Workspaces**: nhiều state trong cùng config. Gọn nhưng dễ nhầm env, ít dùng cho prod nghiêm túc.
- Logic chung gói thành **module**, các env chỉ truyền biến khác nhau (giữ DRY). Công cụ như **Terragrunt** giúp giảm lặp backend/config.

### 3. Module hóa + versioning
- Hạ tầng đóng gói thành module có version (`source = "git::...?ref=v1.2.0"` hoặc registry). Đổi module → bump version → test ở dev trước.
- Có **private module registry** nội bộ cho các team dùng chung.

### 4. CI/CD cho Terraform (GitOps)
Luồng chuẩn trên pull request:
```
fmt check → validate → tflint → plan (post lên PR để review) → [approve] → apply (từ plan đã lưu)
```
- Apply **không chạy từ máy cá nhân** mà từ CI/CD với credential ngắn hạn (OIDC), có log audit.
- Tools: **Atlantis**, Terraform/HCP Cloud, GitHub Actions, GitLab CI.

### 5. Secrets
- Không hardcode secret vào `.tf`/`.tfvars` commit. Lấy từ Vault / AWS Secrets Manager / SSM / env var lúc chạy.
- Nhớ: secret vẫn nằm trong **state** → đó là lý do state phải mã hóa và hạn chế quyền đọc.

### 6. Drift detection & policy
- Chạy `terraform plan` định kỳ (cron/CI) để phát hiện drift (ai sửa tay).
- **Policy as code**: OPA/Sentinel/`tflint` chặn cấu hình sai (vd: SG mở 0.0.0.0/0, thiếu tag).
- `terraform test` (TF ≥ 1.6) để test module.

### 7. Pin version
Commit `.terraform.lock.hcl`, đặt `required_version` cho Terraform và version provider — tránh "máy tôi chạy được, CI thì không".

## Ansible ở quy mô lớn

### 1. Tổ chức bằng roles + collections
- Mọi logic gói thành **role** tái sử dụng; phụ thuộc khai báo trong `requirements.yml`, kéo qua `ansible-galaxy`.
- Layout chuẩn: `inventories/<env>/`, `group_vars/`, `host_vars/`, `roles/`, `site.yml`.

### 2. Tách môi trường qua inventory
Mỗi env một inventory riêng (`inventories/prod/`, `inventories/staging/`) với `group_vars` riêng → cùng playbook, khác biến/host.

### 3. Secrets bằng Vault
- `ansible-vault` mã hóa file biến nhạy cảm; password lấy từ file ngoài repo hoặc secret manager.
- Production thường tích hợp **HashiCorp Vault** để lấy secret runtime thay vì lưu trong repo.

### 4. Idempotency + check mode trong CI
- Pipeline chạy `ansible-lint` → `--syntax-check` → `--check --diff` (dry-run) → apply.
- Test role bằng **Molecule** (tạo container/VM tạm, chạy role, kiểm tra idempotency: lần 2 phải 0 changed).

### 5. Vận hành an toàn
- `--limit` để giới hạn host, `serial:` để rolling update (cập nhật từng batch, không downtime toàn bộ).
- `--check --diff` trên prod trước khi chạy thật.
- **AWX / Ansible Automation Platform**: chạy tập trung, RBAC, schedule, audit log, self-service.

## Terraform + Ansible kết hợp (pattern phổ biến)
1. **Terraform** tạo VM/network và **xuất inventory** (output → file inventory cho Ansible, hoặc dynamic inventory đọc tag).
2. **Ansible** đọc inventory đó và cấu hình máy.
3. Ranh giới: Terraform lo *hạ tầng bất biến* (immutable-ish), Ansible lo *cấu hình/app*. Một số nơi đi theo hướng **immutable infrastructure**: dùng **Packer** build image sẵn (Ansible chạy lúc build image), Terraform chỉ deploy image → giảm cấu hình runtime.

→ Capstone áp dụng pattern (1)+(2): xem [capstone/](../capstone/).

## Liên quan
- [cloud-mapping.md](cloud-mapping.md) — pattern này trông thế nào trên AWS/GCP/Azure.
