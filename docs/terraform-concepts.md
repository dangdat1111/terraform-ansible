# Terraform — Bản chất

Đọc trước khi vào `terraform/01-basics`. Đây là phần "vì sao", các bài lab là phần "làm".

## 1. Terraform giải quyết vấn đề gì?
Trước IaC: tạo hạ tầng bằng cách bấm tay trên web console → không lặp lại được, không review được, không biết ai đổi gì. Terraform cho phép **mô tả hạ tầng mong muốn bằng code** (HCL), rồi tự động tạo/sửa/xóa để khớp mô tả đó.

Điểm cốt lõi: Terraform **declarative**. Bạn không viết "tạo VM rồi gắn disk rồi mở port"; bạn khai báo "tôi muốn 1 VM có disk và port này", Terraform tự tính thứ tự.

## 2. Vòng đời: `init → plan → apply → destroy`
- **`init`** — tải provider plugin + module, cấu hình backend. Chạy lại khi đổi provider/module/backend.
- **`plan`** — so sánh 3 thứ: (1) **config** (.tf bạn viết), (2) **state** (Terraform nghĩ thực tế đang thế nào), (3) **thực tế** (refresh từ API). In ra diff: `+` tạo, `~` sửa, `-` xóa, `-/+` thay thế.
- **`apply`** — thực thi diff đó. Nên `apply` từ một plan đã lưu (`-out`) ở production để "cái review = cái chạy".
- **`destroy`** — xóa mọi thứ trong state.

> Quy tắc vàng: **luôn đọc plan trước khi apply.** `-/+` (replace) là dấu hiệu nguy hiểm — có thể xóa rồi tạo lại tài nguyên (mất data).

## 3. State — trái tim của Terraform
State (`terraform.tfstate`) là file JSON ánh xạ **tên resource trong code ↔ ID object thật** + lưu thuộc tính + dependency. Vì sao cần?
- Để biết resource nào đã tạo (API nhiều khi không cho query theo "tên" của bạn).
- Để tính diff nhanh và biết thứ tự xóa.
- Để lưu giá trị tính toán/sensitive.

Hệ quả quan trọng:
- **State chứa secret dạng plaintext** (mật khẩu DB, key...) → không bao giờ commit, phải mã hóa khi lưu remote.
- **State là source of truth** — sửa tay hạ tầng gây *drift*; `terraform plan` sẽ phát hiện.
- Nhiều người dùng chung → cần **remote state + locking** (xem `terraform/02-state-backend`), nếu không sẽ ghi đè nhau.

## 4. Dependency graph
Terraform dựng đồ thị phụ thuộc (DAG) từ **tham chiếu** giữa resource. Khi `resource B` dùng `resource_a.id`, Terraform tự biết tạo A trước B và song song hóa phần độc lập. Hiếm khi cần `depends_on` thủ công — chỉ dùng khi phụ thuộc *ngầm* (không qua tham chiếu trực tiếp).

## 5. Provider & Registry
Provider là plugin dịch HCL ↔ API. Khai báo trong `required_providers` + pin version. Provider chạy local, dùng credential bạn cấp (env var, profile...). Module tái sử dụng được kéo từ Terraform Registry, Git, local path.

## 6. Mô hình tư duy đúng
| Bạn nghĩ | Thực tế Terraform |
|----------|-------------------|
| "Chạy lệnh tạo VM" | "Khai báo trạng thái, Terraform tính diff" |
| "File .tf là sự thật" | "**State** là sự thật về cái đã tạo; .tf là *mong muốn*" |
| "Sửa tay rồi apply là được" | "Sửa tay → drift → plan sẽ đòi sửa lại theo code" |

## Tiếp theo
- Lab: [terraform/01-basics](../terraform/01-basics/)
- Production: [production-patterns.md](production-patterns.md) · Cloud: [cloud-mapping.md](cloud-mapping.md)
