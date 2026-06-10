# Lộ trình học Terraform & Ansible (production-oriented)

Workspace học **Terraform** và **Ansible** từ bản chất đến nâng cao, theo cách các công ty lớn vận hành thật, để áp dụng vào dự án production.

- **Thực hành trên:** VirtualBox VM (local, miễn phí) — xem [`00-setup/`](00-setup/).
- **Tư duy:** học local nhưng **mọi pattern đều ánh xạ về AWS/GCP/Azure** — xem [`docs/cloud-mapping.md`](docs/cloud-mapping.md).
- **Trình tự:** Terraform vững → Ansible vững → capstone kết hợp.
- **Ngôn ngữ:** giải thích bằng tiếng Việt, code/lệnh giữ tiếng Anh.

## Cách dùng repo

1. Bắt đầu ở [`00-setup/`](00-setup/) để cài môi trường và **verify VirtualBox** chạy được.
2. Đọc lý thuyết nền ở [`docs/`](docs/) trước mỗi phần.
3. Học tuần tự theo số thứ tự. Mỗi bài là 1 thư mục tự chứa, có `README.md` theo [template](docs/_TEMPLATE.md): **Mục tiêu → Bản chất → Lab → Production note → Challenge → Pitfalls**.
4. Mỗi bài chạy được độc lập (`terraform plan` / `ansible-playbook --check`) — làm tay, đừng chỉ đọc.

## Lộ trình

### Phần 0 — Môi trường
- [`00-setup/`](00-setup/) — cài VirtualBox, Vagrant, Terraform, Ansible, MinIO; verify host.

### Phần 1 — Terraform
| # | Bài | Nội dung chính |
|---|-----|----------------|
| 01 | [basics](terraform/01-basics/) | provider, resource, variable, output, vòng đời state |
| 02 | [state-backend](terraform/02-state-backend/) | local → remote state (MinIO/S3 + lockfile), state ops |
| 03 | [expressions](terraform/03-expressions/) | locals, functions, count, for_each, dynamic block |
| 04 | [modules](terraform/04-modules/) | viết module tái sử dụng, input/output, versioning, sources |
| 05 | [multi-env](terraform/05-multi-env/) | dev/staging/prod: workspaces vs dir-per-env, giữ DRY |
| 06 | [vm-provisioning](terraform/06-vm-provisioning/) | tạo VirtualBox VM bằng Terraform |
| 07 | [advanced](terraform/07-advanced/) | data sources, import, moved/removed, lifecycle, drift |
| 08 | [ecosystem](terraform/08-ecosystem/) | tflint, terraform-docs, Terragrunt, `terraform test`, CI |

### Phần 2 — Ansible
| # | Bài | Nội dung chính |
|---|-----|----------------|
| 01 | [basics](ansible/01-basics/) | inventory, ad-hoc command, module, idempotency |
| 02 | [playbooks](ansible/02-playbooks/) | tasks, handlers, variables, facts, register |
| 03 | [roles](ansible/03-roles/) | cấu trúc role chuẩn, galaxy, dependencies |
| 04 | [templates-vars](ansible/04-templates-vars/) | Jinja2, group_vars/host_vars, variable precedence |
| 05 | [vault-secrets](ansible/05-vault-secrets/) | ansible-vault, quản lý secret |
| 06 | [advanced](ansible/06-advanced/) | loops, conditionals, blocks, error handling, strategy, delegation |
| 07 | [ecosystem](ansible/07-ecosystem/) | ansible-lint, Molecule, dynamic inventory, AWX, CI |

### Phần 3 — Capstone
- [`capstone/`](capstone/) — dự án 3-tier (LB + web + app + db) trên fleet VirtualBox VM: Terraform provision, Ansible cấu hình.

## Tài liệu nền
- [docs/terraform-concepts.md](docs/terraform-concepts.md) · [docs/ansible-concepts.md](docs/ansible-concepts.md)
- [docs/production-patterns.md](docs/production-patterns.md) — cách công ty lớn làm
- [docs/cloud-mapping.md](docs/cloud-mapping.md) — ánh xạ lab ↔ AWS/GCP/Azure
- [docs/00-glossary.md](docs/00-glossary.md) · [docs/cheatsheets/](docs/cheatsheets/)

> ⚠️ **An toàn:** không commit `*.tfstate`, `*.tfvars` chứa secret, hay vault password (đã chặn trong `.gitignore`). `terraform apply`/`destroy` và `ansible-playbook` (không `--check`) thay đổi hệ thống thật — luôn `plan`/`--check --diff` trước.
