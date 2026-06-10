# Khai báo phiên bản Terraform tối thiểu và các provider cần dùng.
# Production: LUÔN pin version (giữ "máy tôi chạy" = "CI chạy") và commit .terraform.lock.hcl.
terraform {
  required_version = ">= 1.6"

  required_providers {
    # random: sinh giá trị ngẫu nhiên ổn định (lưu trong state).
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    # local: đọc/ghi file trên máy — dùng để "thấy" output mà không cần cloud.
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}
