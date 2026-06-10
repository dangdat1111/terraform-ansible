# Glossary — Thuật ngữ Terraform & Ansible

Thuật ngữ giữ nguyên tiếng Anh (chuẩn ngành), giải thích tiếng Việt.

## Khái niệm chung (IaC)
| Thuật ngữ | Giải thích |
|-----------|------------|
| **IaC** (Infrastructure as Code) | Quản lý hạ tầng bằng file cấu hình versioned thay vì bấm tay trên console. |
| **Declarative** | Khai báo *trạng thái mong muốn*, tool tự tính cách đạt tới (Terraform). |
| **Imperative / Procedural** | Mô tả *các bước* cần thực hiện (Ansible nghiêng về kiểu này nhưng module thì idempotent). |
| **Idempotency** | Chạy nhiều lần cho cùng kết quả; lần 2 trở đi không đổi gì nếu trạng thái đã đúng. |
| **Provisioning** | Tạo hạ tầng (VM, network, disk) — thế mạnh Terraform. |
| **Configuration management** | Cấu hình *bên trong* máy đã có (cài package, sửa file, chạy service) — thế mạnh Ansible. |
| **Drift** | Hạ tầng thực tế lệch khỏi định nghĩa trong code (ai đó sửa tay). |

## Terraform
| Thuật ngữ | Giải thích |
|-----------|------------|
| **Provider** | Plugin nói chuyện với 1 API (aws, google, azurerm, virtualbox, docker, random...). |
| **Resource** | Một đối tượng hạ tầng Terraform quản lý (`resource "aws_instance" "web"`). |
| **Data source** | Đọc thông tin có sẵn (không tạo), `data "..." "..."`. |
| **State** | File ghi nhận mapping giữa code ↔ object thật. Source of truth của Terraform. |
| **Backend** | Nơi lưu state (local, s3, gcs, azurerm, remote/Terraform Cloud). |
| **Plan** | Diff giữa state hiện tại và mong muốn — preview trước khi apply. |
| **Apply** | Thực thi plan để đạt trạng thái mong muốn. |
| **Module** | Gói resource tái sử dụng, có input (variables) và output. |
| **Workspace** | Nhiều state tách biệt trong cùng config (thường dùng cho môi trường). |
| **Provisioner** | Chạy script trên/khi tạo resource (`remote-exec`, `local-exec`) — dùng hạn chế. |
| **`for_each` / `count`** | Tạo nhiều instance của 1 resource. `for_each` ổn định hơn `count`. |
| **Lifecycle** | `create_before_destroy`, `prevent_destroy`, `ignore_changes`. |
| **Lock file** (`.terraform.lock.hcl`) | Pin version provider — production nên commit. |
| **State lock** | Khóa state khi apply để tránh 2 người ghi đồng thời. |

## Ansible
| Thuật ngữ | Giải thích |
|-----------|------------|
| **Control node** | Máy chạy Ansible (đẩy lệnh đi). Ansible là **agentless**, dùng SSH. |
| **Managed node / host** | Máy đích được cấu hình. |
| **Inventory** | Danh sách host + nhóm (static file hoặc dynamic script/plugin). |
| **Module** | Đơn vị công việc idempotent (`apt`, `copy`, `service`, `template`...). |
| **Task** | Một lời gọi module trong playbook. |
| **Play** | Map một nhóm host tới một tập task. |
| **Playbook** | File YAML gồm nhiều play. |
| **Handler** | Task chỉ chạy khi được `notify` (ví dụ restart service khi config đổi). |
| **Role** | Cách đóng gói tasks/handlers/templates/vars tái sử dụng theo cấu trúc chuẩn. |
| **Facts** | Thông tin tự thu thập về host (`ansible_facts`), qua `setup` module. |
| **Vars precedence** | Thứ tự ưu tiên biến (extra-vars > task > block > role...). |
| **Vault** | Mã hóa secret trong file (`ansible-vault`). |
| **Galaxy** | Registry chia sẻ role/collection (`ansible-galaxy`). |
| **Collection** | Gói phân phối modules/roles/plugins (namespace `community.general`...). |
| **Strategy** | Cách chạy task qua các host: `linear` (mặc định), `free`, `host_pinned`. |
| **Delegation** | Chạy task trên host khác (`delegate_to`). |
| **Check mode** | Dry-run (`--check`), xem thay đổi mà không áp dụng. |

## Liên quan
- [terraform-concepts.md](terraform-concepts.md) · [ansible-concepts.md](ansible-concepts.md) · [cloud-mapping.md](cloud-mapping.md)
