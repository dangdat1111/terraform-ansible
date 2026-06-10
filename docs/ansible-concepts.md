# Ansible — Bản chất

Đọc trước khi vào `ansible/01-basics`.

## 1. Ansible giải quyết vấn đề gì?
Sau khi có VM (do Terraform tạo), bạn cần *cấu hình bên trong*: cài package, sửa file config, chạy service, deploy app. Làm tay trên 50 máy → không khả thi, dễ sai khác. Ansible **tự động hóa cấu hình** trên nhiều máy cùng lúc, một cách lặp lại được.

So với Terraform: Terraform **provision** (tạo hạ tầng), Ansible **configure** (cấu hình hệ điều hành/app). Chúng bổ trợ nhau, không thay thế.

## 2. Hai đặc tính cốt lõi

### Agentless (push model)
Không cần cài agent trên máy đích. Control node SSH vào host, đẩy module (đoạn code nhỏ) lên, chạy, lấy kết quả về, rồi xóa. Chỉ cần SSH + Python trên máy đích. → dễ triển khai, ít thứ phải bảo trì.

### Idempotency
Module Ansible được thiết kế để **chạy nhiều lần ra cùng kết quả**. Ví dụ `apt: name=nginx state=present`: lần 1 cài nginx (changed), lần 2 thấy đã có → không làm gì (ok). Nhờ vậy playbook an toàn khi chạy lặp lại.

> Cảnh báo: `command`/`shell` module **không** tự idempotent — bạn phải tự kiểm soát bằng `creates`, `removes`, hoặc `when`. Ưu tiên module chuyên dụng hơn `shell`.

## 3. Inventory → Play → Task
- **Inventory**: ai là máy đích, gom theo **group** (`[web]`, `[db]`). Có thể static (file INI/YAML) hoặc dynamic (sinh từ cloud API — xem `ansible/07-ecosystem`).
- **Play**: ghép một group host với một danh sách task (`hosts: web`).
- **Task**: một lời gọi module. Chạy tuần tự, dừng nếu lỗi (mặc định).
- **Playbook**: file YAML gồm nhiều play.

## 4. Variables, Facts, Templates
- **Facts**: Ansible tự "soi" máy đích (OS, IP, RAM...) → dùng trong điều kiện/template.
- **Variables** đến từ nhiều nguồn với **thứ tự ưu tiên** rõ ràng (group_vars < host_vars < ... < extra-vars). Hiểu precedence là chìa khóa tránh bug khó hiểu (xem `ansible/04-templates-vars`).
- **Jinja2 template**: sinh file config động (`nginx.conf.j2` → render theo biến từng host).

## 5. Handlers & notify
File config đổi → cần restart service. Đặt `notify: restart nginx`; **handler** chỉ chạy 1 lần ở cuối play *nếu* có task notify nó. Tránh restart vô ích → giữ idempotency.

## 6. Role — đóng gói để tái sử dụng
Khi playbook lớn lên, gom theo **role** với cấu trúc chuẩn (`tasks/`, `handlers/`, `templates/`, `defaults/`, `vars/`, `files/`). Role là đơn vị chia sẻ qua Ansible Galaxy. Tương tự "module" của Terraform về mặt tái sử dụng.

## 7. Mô hình tư duy đúng
| Bạn nghĩ | Thực tế Ansible |
|----------|-----------------|
| "Script bash chạy lệnh" | "Khai báo *trạng thái mong muốn* qua module idempotent" |
| "Cứ chạy lại là nguy hiểm" | "Playbook tốt chạy lại bao nhiêu lần cũng an toàn" |
| "Cần cài agent" | "Agentless — chỉ cần SSH + Python ở máy đích" |

## Tiếp theo
- Lab: [ansible/01-basics](../ansible/01-basics/)
- Production: [production-patterns.md](production-patterns.md) · Cloud: [cloud-mapping.md](cloud-mapping.md)
