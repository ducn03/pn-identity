# Premier Nuts Identity Service (`pn-identity`)

Dịch vụ Xác thực JWT, Quản trị Doanh nghiệp, Phòng ban, Vai trò, Phân quyền PBAC, Nhân sự và Nhật ký đăng nhập của hệ sinh thái **Premier Nuts ERP**.

## Cổng Mạng & Kiến Trúc
- **Port**: `9001` (truy cập từ Frontend qua API Gateway `:9000`)
- **Database**: PostgreSQL 18 (`premiernutserp`) — Schema & Seed gốc tại `src/main/resources/schema-erp.sql`
- **Kiến trúc**: Modular Vertical Slice (`core`, `security`, `jpa`, `features/{auth,company,log,permission,role,user}`)

## Khởi Chạy
```powershell
.\mvnw.cmd spring-boot:run
```
