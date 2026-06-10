# INPUT VARIABLES — tham số hóa config để tái sử dụng ở nhiều môi trường.
# Mỗi biến nên có type + description; default biến nó thành tùy chọn.

variable "project_name" {
  description = "Tên dự án, dùng làm tiền tố cho tài nguyên."
  type        = string
  default     = "learn-tf"

  # Validation: bắt lỗi sớm ngay lúc plan thay vì lỗi mơ hồ khi apply.
  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name chỉ gồm chữ thường, số và dấu gạch ngang."
  }
}

variable "environment" {
  description = "Môi trường triển khai (dev/staging/prod)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment phải là một trong: dev, staging, prod."
  }
}

variable "server_count" {
  description = "Số 'server' (giả lập) cần tạo."
  type        = number
  default     = 2
}
