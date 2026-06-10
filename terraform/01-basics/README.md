# 01 - Terraform Basics

> Bài mẫu, chạy 100% local (provider `random` + `local`) — không cần cloud, không tốn phí. Học vòng đời `init → plan → apply`, resource, variable, output, và **state**. Đây cũng là **bài chuẩn** để các bài sau viết theo.

## 🎯 Mục tiêu
Học xong bạn làm được:
- [ ] Giải thích `init / plan / apply / destroy` làm gì.
- [ ] Phân biệt **config** (.tf) vs **state** (.tfstate) vs **thực tế**.
- [ ] Viết `resource`, `variable` (kèm `validation`), `output`, `locals`.
- [ ] Hiểu **dependency ngầm** qua tham chiếu (không cần `depends_on`).
- [ ] Đọc được số liệu trong plan (`add / change / destroy`).

## 📖 Bản chất
- **Declarative:** bạn khai báo trạng thái mong muốn; Terraform tính cách đạt tới.
- **State là source of truth:** sau `apply`, `terraform.tfstate` ghi nhận cái đã tạo. Lần plan sau, Terraform so *config ↔ state ↔ thực tế* để ra diff.
- **Dependency graph:** `local_file` tham chiếu `random_pet.server[*].id` ⇒ Terraform tự tạo `random_pet` trước. Tham chiếu = phụ thuộc, đó là cách dựng đồ thị.
- Ở bài này, `random_pet` đóng vai "server được provision", `local_file` đóng vai "config ghi cho server". Bản chất resource/state giống hệt khi sau này bạn đổi sang `aws_instance`.

Đọc thêm: [docs/terraform-concepts.md](../../docs/terraform-concepts.md).

## 🧪 Lab

### Bước 0 — (tùy chọn) tạo file biến
```bash
cd terraform/01-basics
cp terraform.tfvars.example terraform.tfvars   # rồi chỉnh server_count nếu muốn
```

### Bước 1 — init (tải provider, dựng backend local)
```bash
terraform init
```
Mong đợi: tải `hashicorp/random`, `hashicorp/local`, tạo `.terraform/` và `.terraform.lock.hcl`.

### Bước 2 — format & validate
```bash
terraform fmt -recursive
terraform validate          # => "Success! The configuration is valid."
```

### Bước 3 — plan (xem diff trước khi đụng gì)
```bash
terraform plan
```
Mong đợi: `Plan: N to add, 0 to change, 0 to destroy.` (N = 2 × server_count: mỗi server 1 `random_pet` + 1 `local_file`).

### Bước 4 — apply
```bash
terraform apply        # gõ 'yes' để xác nhận
ls generated/          # xem các file .conf đã sinh
terraform output       # xem outputs
```

### Bước 5 — quan sát state & idempotency
```bash
terraform state list                 # liệt kê resource trong state
terraform state show random_pet.server[0]
terraform plan                       # chạy lại => "No changes" (idempotent)
```

### Bước 6 — thử "drift" (rất quan trọng để hiểu state)
```bash
echo "hacked = true" >> generated/$(terraform output -raw server_names | awk '{print $1}' 2>/dev/null || echo x).conf
terraform plan        # Terraform phát hiện file lệch khỏi config => đòi sửa lại
```
> Bài học: sửa tay tài nguyên = **drift**; `plan` luôn kéo về đúng config.

### Bước 7 — dọn dẹp
```bash
terraform destroy      # gõ 'yes'
```

## 🏢 Production note
- Ở prod, `random`/`local` đổi thành provider cloud (`aws`/`google`/`azurerm`), nhưng **vòng đời và state không đổi** — xem [cloud-mapping](../../docs/cloud-mapping.md).
- **`count` vs `for_each`:** bài này dùng `count` cho đơn giản. Nhược điểm: xóa phần tử giữa danh sách làm dịch chỉ số ⇒ Terraform tưởng phải tạo lại nhiều thứ. Production ưu tiên **`for_each`** (key ổn định) — học ở [03-expressions](../03-expressions/).
- **Pin version + commit `.terraform.lock.hcl`** để CI và máy local nhất quán.
- `terraform.tfvars` chứa giá trị môi trường ⇒ không commit nếu có dữ liệu nhạy cảm (đã chặn trong `.gitignore`).

## 🧗 Challenge
1. Đổi `server_count` thành 4, chạy `plan` — đoán số `to add/destroy` trước khi xem.
2. Thêm output `config_count` đếm số file (gợi ý: hàm `length()`).
3. Đổi `count` sang `for_each` với `toset(["web","db","cache"])` và quan sát địa chỉ resource đổi từ `[0]` sang `["web"]` (so sánh `terraform state list`).

## ⚠️ Pitfalls
- **Quên `init`** sau khi thêm provider → lỗi "provider not installed".
- **`-/+` (replace) trong plan** = XÓA rồi tạo lại — với tài nguyên có data (DB, disk) là mất dữ liệu. Luôn đọc kỹ.
- **Sửa state bằng tay** (`.tfstate`) → hỏng mapping. Dùng `terraform state ...` thay vì mở file.
- **Dùng `count` với list hay đổi thứ tự** → thay thế ngoài ý muốn. Cân nhắc `for_each`.

## 🔗 Tham khảo
- Provider [random](https://registry.terraform.io/providers/hashicorp/random/latest/docs) · [local](https://registry.terraform.io/providers/hashicorp/local/latest/docs)
- Tiếp theo → [terraform/02-state-backend](../02-state-backend/)
