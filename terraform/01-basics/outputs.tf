# OUTPUTS — giá trị "xuất ra" sau apply: để xem, để script đọc, hoặc cho
# module/khác đọc qua remote state. Đây là cách Terraform "trả kết quả".

output "server_names" {
  description = "Danh sách tên server đã sinh."
  value       = random_pet.server[*].id # splat: lấy .id của mọi phần tử
}

output "config_files" {
  description = "Đường dẫn các file config đã ghi."
  value       = local_file.server_config[*].filename
}

output "summary" {
  description = "Tóm tắt môi trường."
  value       = "${local.name_prefix}: ${var.server_count} server(s)"
}
