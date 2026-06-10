# Cloud mapping — Lab VirtualBox ↔ AWS / GCP / Azure

Ta thực hành trên VirtualBox cho rẻ và nhanh, nhưng **mục tiêu là production cloud**. Bảng này ánh xạ mỗi thứ trong lab sang khái niệm tương đương ở 3 cloud lớn, để khi lên production bạn chỉ cần đổi provider + tên resource, còn **tư duy giữ nguyên**.

## Hạ tầng tính toán & mạng
| Lab (VirtualBox/local) | AWS | GCP | Azure |
|------------------------|-----|-----|-------|
| VirtualBox VM | EC2 instance | Compute Engine VM | Virtual Machine |
| Box image (Vagrant) / .ova | AMI | Machine image | Managed image |
| Host-only / internal network | VPC + Subnet | VPC + Subnet | VNet + Subnet |
| VirtualBox port forwarding | Security Group + route | Firewall rule | NSG |
| HAProxy/nginx trên 1 VM | ALB / NLB | Cloud Load Balancing | Load Balancer / App Gateway |
| Nhiều VM giống nhau | Auto Scaling Group | Managed Instance Group | VM Scale Set |
| SSH key tay | EC2 key pair | OS Login / SSH key | SSH key |

## State, storage, secrets
| Lab | AWS | GCP | Azure |
|-----|-----|-----|-------|
| MinIO bucket (state backend) | S3 bucket | GCS bucket | Storage Account container |
| S3 native lockfile (MinIO) | S3 `use_lockfile` (hoặc DynamoDB cũ) | GCS (locking sẵn) | Blob lease |
| ansible-vault | Secrets Manager / SSM Parameter Store | Secret Manager | Key Vault |
| File trên VM | EBS volume | Persistent Disk | Managed Disk |

## Danh tính & quyền (IAM)
| Lab | AWS | GCP | Azure |
|-----|-----|-----|-------|
| User SSH + sudo | IAM user/role | IAM member + role | RBAC role assignment |
| Credential env var | IAM access key / **OIDC role** (CI) | Service Account key / **WIF** | Service Principal / **Managed Identity** |
| (production) credential ngắn hạn | AssumeRole / OIDC | Workload Identity Federation | Managed Identity |

## Terraform provider tương ứng
| Lab | Production |
|-----|------------|
| `terra-farm/virtualbox` / `dmacvicar/libvirt` | `hashicorp/aws`, `hashicorp/google`, `hashicorp/azurerm` |
| `kreuzwerker/docker` (lab phụ) | (container) `aws_ecs_*`, `google_cloud_run_*`, `azurerm_container_*` |
| `hashicorp/random`, `null`, `local` (bài 01) | dùng được ở mọi cloud — không phụ thuộc provider |

## Điều KHÔNG đổi khi lên cloud (giá trị cốt lõi bạn đang học)
- Vòng đời `init → plan → apply`, cách đọc plan, ý nghĩa replace (`-/+`).
- State là source of truth; remote state + locking; mã hóa state.
- Module hóa + versioning + tách môi trường dev/staging/prod.
- Ansible: inventory/role/handler/vault/idempotency, dry-run `--check`.
- Pattern Terraform-provision + Ansible-configure, hoặc immutable image (Packer).

> Khi chuyển lab sang cloud: đổi block `provider` + đổi tên `resource`, giữ nguyên cấu trúc module/biến/output. Đó là lý do ta học pattern chứ không học thuộc tên resource.

## Liên quan
- [production-patterns.md](production-patterns.md) · [terraform-concepts.md](terraform-concepts.md) · [ansible-concepts.md](ansible-concepts.md)
