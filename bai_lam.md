# Bài làm DevOps – ShopLite

Họ tên:
Mã sinh viên:
Lớp:
Repository: https://github.com/BFMFU/DEMO_DGNL_DevOps

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [ ] 4.1.1 Git
- [ ] 4.1.2 Nginx
- [ ] 4.1.3 PostgreSQL
- [ ] 4.2.1 Dockerfile
- [ ] 4.2.2 Docker Compose
- [ ] 4.2.3 CI

Các ô dành cho phần sinh viên tự làm và đã được hệ thống chốt ở phút 90. Phiên có AI hỗ trợ thực hiện 4.1.1–4.1.3, 4.2.1 và 4.2.3 trong phạm vi Pha 2. Mục 4.2.2 (Compose ở thư mục gốc) nằm ngoài phạm vi đã chọn.

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

Các hiện tượng dưới đây được chẩn đoán từ cấu hình gốc. Cột cuối ghi cách kiểm chứng bản sửa.

| Hiện tượng và nơi xem | Nguyên nhân | Cách sửa | Kiểm chứng |
|---|---|---|---|
| PostgreSQL có thể dừng lúc khởi tạo volume. Xem log `db`. | `db` đọc `DB_PASS`, trong khi tệp mẫu khai báo `DB_PASSWORD`. | Dùng và yêu cầu `DB_PASSWORD` cho cả hai dịch vụ. | `docker compose -f junior/docker-compose.yml config --quiet` và `docker compose -f junior/docker-compose.yml ps`. |
| Ứng dụng không kết nối được PostgreSQL. Xem log `app`. | `localhost` bên trong container trỏ về chính container `app`. | Đặt `DB_HOST=db` để dùng DNS của Compose. | `curl -fsS http://localhost:8080/actuator/health` và kiểm tra `components.db.status`. |
| Compose có thể báo không mở được cổng 8080. | Cả `app` và `proxy` công bố cổng 8080 của máy. | Bỏ `ports` của `app`, giữ cổng công bố ở `proxy`. | `docker compose -f junior/docker-compose.yml ps`. |
| Proxy có thể trả HTTP 502. Xem log `proxy`. | Nginx gọi cổng 8081, ứng dụng lắng nghe cổng 8080. | Sửa upstream thành `http://app:8080`. | `curl -i http://localhost:8080/api/products`. |
| `app` có thể khởi động khi PostgreSQL đang khởi tạo. Xem log `app`. | `depends_on` dạng danh sách chỉ chờ container chạy. PostgreSQL dùng socket Unix cho tiến trình tạm lúc khởi tạo. | Dùng truy vấn `SELECT 1` có xác thực qua TCP, đợi `db` healthy trước khi chạy `app`. Proxy chờ healthcheck Actuator của `app`. | Với cổng 8080 rảnh, tạo dự án Compose mới bằng `docker compose -p shoplite-first-boot -f junior/docker-compose.yml up -d --build --wait`. Kiểm tra `ps` và `docker inspect -f '{{.RestartCount}}' shoplite-first-boot-app-1`. |

### Pipeline phát hành (release.yml)

| Hiện tượng và nơi xem | Nguyên nhân | Cách sửa | Kiểm chứng |
|---|---|---|---|
| Bước `Test` có thể báo thiếu wrapper hoặc thiếu JDK cho toolchain. | Workflow chạy ở thư mục gốc với Java 11, dự án nằm trong `app/` và cần Java 17. | Cài Temurin 17, chạy wrapper trong `app/`, dùng `git revert` để bật lại test. | `cd app && ./gradlew test` và xem bước `Test` trên Actions. |
| Bước `Login GHCR` hoặc `Build and push` có thể lỗi xác thực. | Workflow dùng secret riêng `GHCR_TOKEN` và thiếu khai báo quyền ghi package cho token tích hợp. | Dùng `GITHUB_TOKEN` với `contents: read` và `packages: write`. | Push riêng tag `release-3` và xem kết quả trên Actions. |
| Bước `Build and push` có thể báo thiếu Dockerfile hoặc từ chối tên image có chữ hoa. | Context ở thư mục gốc, tên owner được đưa thẳng vào image reference. | Dùng context `./app` và `docker/metadata-action` để chuẩn hóa tên image và lấy tag Git. | `docker build -t shoplite app`, sau đó chạy `docker pull ghcr.io/bfmfu/shoplite:release-3`. |

### Nhật ký dùng AI

| Bạn hỏi AI điều gì | AI gợi ý gì | Giữ, sửa hoặc bỏ và lý do |
|---|---|---|
| Đọc đề và thực hiện khoảng 70% phần Intern/Fresher, 80% phần Junior. | Merge, giữ cả hai dòng changelog, revert commit tắt test, bỏ theo dõi `.env`, bổ sung script, Dockerfile và CI. | Giữ các thay đổi trên trong phiên có AI hỗ trợ. Để trống các ô sinh viên tự làm ở mốc 1. |
| Cùng yêu cầu, áp dụng cho cấu hình Junior. | Dùng DNS `db`, sửa cổng Nginx, thêm healthcheck và điều kiện khởi động. | Kiểm tra bằng truy vấn qua TCP để tránh báo healthy trong giai đoạn khởi tạo tạm. Bỏ cổng công bố của `app` để tránh xung đột. |
| Cùng yêu cầu, áp dụng cho pipeline phát hành. | Sửa JDK, thư mục làm việc, quyền GHCR và Docker build context. | Giữ bước chạy test trước build và push. Dùng token tích hợp để bỏ phụ thuộc vào secret GHCR riêng. |
| Kiểm chứng script và bản build trên Docker Desktop. | Kiểm tra chạy lặp, số lần restart, dung lượng image và user trong container. | Dùng lại container `db-thu` để lần gọi thứ hai không làm gián đoạn khởi tạo PostgreSQL. Chỉ chép JRE 17 vào Alpine để giảm dung lượng từ 365 MB còn 307 MB. |
