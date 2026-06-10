# 02 - State & Remote Backend

> Vì sao state quan trọng, chuyển từ local sang remote (MinIO/S3 + lockfile), các thao tác state.

**Trạng thái:** 🚧 stub — sẽ điền dần theo tiến độ học. Viết theo [template](../../docs/_TEMPLATE.md): Mục tiêu → Bản chất → Lab → Production note → Challenge → Pitfalls.

## 🎯 Mục tiêu (dự kiến)
- [ ] Hiểu state lock & vì sao cần khi team >1 người
- [ ] Cấu hình `backend "s3"` trỏ MinIO + `use_lockfile = true`
- [ ] Thao tác: `state list/show/mv/rm`, `import`, `-refresh-only` (drift)
- [ ] Mã hóa state & versioning (ánh xạ S3/GCS/Azure)

→ Trước: [01-basics](../01-basics/) · Tiếp: [03-expressions](../03-expressions/)
