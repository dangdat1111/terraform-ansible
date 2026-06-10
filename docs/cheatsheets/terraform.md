# Terraform cheatsheet

## Vòng đời cơ bản
```bash
terraform init                  # tải provider/module, cấu hình backend
terraform init -upgrade         # nâng version provider trong ràng buộc
terraform fmt -recursive        # format chuẩn
terraform validate              # kiểm tra cú pháp/cấu hình (sau init)
terraform plan                  # xem diff
terraform plan -out=tf.plan     # lưu plan để apply đúng cái đã review
terraform apply                 # áp dụng (hỏi xác nhận)
terraform apply tf.plan         # áp dụng plan đã lưu (không hỏi lại)
terraform apply -auto-approve   # KHÔNG dùng ở prod
terraform destroy               # xóa toàn bộ — cân nhắc kỹ
```

## Nhắm mục tiêu & biến
```bash
terraform plan  -var 'name=web' -var-file=dev.tfvars
terraform apply -target=aws_instance.web      # chỉ 1 resource (dùng hạn chế)
terraform plan  -replace=aws_instance.web     # ép tạo lại (thay cho taint)
```

## State
```bash
terraform state list                          # liệt kê resource trong state
terraform state show aws_instance.web         # chi tiết 1 resource
terraform state mv  A B                        # đổi địa chỉ trong state
terraform state rm  aws_instance.web           # gỡ khỏi state (không xóa thật)
terraform import aws_instance.web i-0abc...    # đưa resource có sẵn vào state
terraform output            # in outputs
terraform output -raw url   # lấy 1 giá trị thô (dùng trong script)
terraform refresh           # (cũ) đồng bộ state với thực tế; nay dùng -refresh-only
terraform plan -refresh-only                  # chỉ phát hiện drift
```

## Khác
```bash
terraform console           # REPL thử expression/function
terraform show              # state/plan dạng đọc được
terraform graph             # xuất DAG (dot)
terraform workspace list|new|select <name>
terraform providers         # cây provider đang dùng
```

## Mẹo đọc plan
- `+` create · `~` update in-place · `-` destroy · `-/+` replace (XÓA rồi tạo — coi chừng mất data) · `<=` data read.
- Luôn check số cuối: `Plan: X to add, Y to change, Z to destroy.`
