# ───────────────────────────────────────────────────────────────────────────
# Bài 01 — Basics. Mô phỏng việc "tạo server" mà KHÔNG tốn phí cloud:
#   random_pet  → giả lập tên server sinh ra khi provision.
#   local_file  → giả lập "config" được ghi cho mỗi server.
# Mục tiêu là HIỂU resource / dependency / state, không phải bản thân file.
# ───────────────────────────────────────────────────────────────────────────

# LOCALS — giá trị tính toán dùng lại nhiều nơi (DRY), không phải input.
locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# RESOURCE — đối tượng Terraform quản lý.
# count = tạo N instance; mỗi cái truy cập qua chỉ số [count.index].
resource "random_pet" "server" {
  count = var.server_count

  prefix    = local.name_prefix # ví dụ: learn-tf-dev-xxx
  separator = "-"
  length    = 2
}

# DEPENDENCY NGẦM: local_file tham chiếu random_pet.server[...].id
# → Terraform tự biết phải tạo random_pet TRƯỚC. Không cần depends_on.
resource "local_file" "server_config" {
  count = var.server_count

  filename = "${path.module}/generated/${random_pet.server[count.index].id}.conf"
  content  = <<-EOT
    # Config sinh bởi Terraform — KHÔNG sửa tay (sửa tay = drift)
    server_name = ${random_pet.server[count.index].id}
    environment = ${var.environment}
    project     = ${var.project_name}
    index       = ${count.index}
  EOT
}
