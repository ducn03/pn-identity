-- ==============================================================================
-- PREMIER NUTS ERP - DATABASE SCHEMA (schema-erp)
-- Database Engine : PostgreSQL
-- Database Name   : premiernutserp
-- Design Rules    :
--   1. Phân cấp doanh nghiệp: Đi từ Công ty (M_COMPANY) -> Phòng ban (M_DEPARTMENT) -> Nhân viên (T_USER)
--   2. Đặt tên VIẾT HOA:
--        M_ : Bảng Master (danh mục nền tảng: Company, Department, Role, Permission, Bank, CompanyResource)
--        T_ : Bảng Transaction (nghiệp vụ: User, Token, LoginLog, Finance, Contract, Candidate)
--   3. Chuẩn hóa audit: Mọi bảng (trừ bảng trung gian) đều có status, created_at, updated_at
--   4. ID tự sinh hoàn toàn (BIGSERIAL) - KHÔNG chèn cứng ID thủ công
--   5. Khóa ngoại logic ở mức ứng dụng (KHÔNG tạo ràng buộc FOREIGN KEY ở DB)
--   6. Khoan tạo INDEX theo yêu cầu
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. BẢNG MASTER: CÔNG TY / DOANH NGHIỆP (Đỉnh cấp cao nhất)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS M_COMPANY (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,            -- PREMIER_NUTS
    name VARCHAR(150) NOT NULL,
    slogan VARCHAR(255),                         -- Hạt cho người trẻ hiện đại
    branch_name VARCHAR(100),                    -- Chi nhánh TP. Hồ Chí Minh
    tax_code VARCHAR(50),                        -- Mã số thuế
    email VARCHAR(100),
    phone VARCHAR(20),
    address VARCHAR(255),
    website VARCHAR(100),
    description TEXT,                            -- Giới thiệu / Câu chuyện thương hiệu
    vision TEXT,                                 -- Tầm nhìn
    mission TEXT,                                -- Sứ mệnh
    core_values TEXT,                            -- Giá trị cốt lõi / Key Priorities
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, INACTIVE
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 2. BẢNG MASTER: PHÒNG BAN / BỘ PHẬN (Trực thuộc M_COMPANY)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS M_DEPARTMENT (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL,                  -- Khóa ngoại logic tới M_COMPANY.id (Không FK DB)
    code VARCHAR(50) NOT NULL,                   -- BGD, KETOAN, MARKETING, OPERATIONS, TECHNOLOGY
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, INACTIVE
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 3. BẢNG MASTER: VAI TRÒ HỆ THỐNG (ROLE TEMPLATES)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS M_ROLE (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT,                           -- Khóa ngoại logic tới M_COMPANY.id (NULL = Toàn hệ thống)
    code VARCHAR(50) NOT NULL UNIQUE,            -- ROLE_ADMIN, ROLE_DIRECTOR, ROLE_BRANCH_MANAGER...
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    level INT NOT NULL DEFAULT 99,               -- Cấp bậc phân quyền (1: Admin, 2: Director, 3: BranchManager, 4: DeptManager, 5: Executive)
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, INACTIVE
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 4. BẢNG MASTER: QUYỀN HẠN CHI TIẾT (ATOMIC PERMISSIONS)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS M_PERMISSION (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(100) NOT NULL UNIQUE,           -- INVENTORY_VIEW, USER_MANAGE, MARKETING_MANAGE...
    name VARCHAR(100) NOT NULL,
    module VARCHAR(50) NOT NULL,                 -- IDENTITY, INVENTORY, BRANCH, FINANCE, MARKETING, ECOMMERCE, PROCUREMENT, QC, HRM...
    description VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, INACTIVE
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 5. BẢNG MASTER: DANH MỤC NGÂN HÀNG (HỆ THỐNG VIETQR / NAPAS)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS M_BANK (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,            -- VCB, MB, TCB, BIDV, CTG, ACB, VPB...
    name VARCHAR(150) NOT NULL,                  -- Ngân hàng TMCP Ngoại thương Việt Nam
    short_name VARCHAR(50) NOT NULL,             -- Vietcombank, MBBank, Techcombank...
    bin VARCHAR(20),                             -- Mã BIN định danh VietQR (ví dụ 970436)
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, INACTIVE
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 5B. BẢNG MASTER: TÀI NGUYÊN & LIÊN KẾT CÔNG VIỆC PHÒNG BAN / KÊNH THƯƠNG HIỆU
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS M_COMPANY_RESOURCE (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL,                  -- Khóa ngoại logic tới M_COMPANY.id
    department_id BIGINT,                        -- Khóa ngoại logic tới M_DEPARTMENT.id
    category VARCHAR(30) NOT NULL DEFAULT 'WORKSPACE', -- WORKSPACE, CHANNEL
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    description VARCHAR(255),
    owner_name VARCHAR(150),
    url VARCHAR(500),
    note VARCHAR(255),
    display_order INT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, INACTIVE
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 6. BẢNG TRANSACTION: TÀI KHOẢN NHÂN VIÊN / NGƯỜI DÙNG
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_USER (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL,                  -- Khóa ngoại logic tới M_COMPANY.id
    department_id BIGINT,                        -- Khóa ngoại logic tới M_DEPARTMENT.id
    role_id BIGINT,                              -- Khóa ngoại logic tới M_ROLE.id (Template vai trò chính)
    manager_id BIGINT,                           -- Khóa ngoại logic tới T_USER.id (Người quản lý trực tiếp)
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    avatar_url VARCHAR(255),
    job_title VARCHAR(150),                      -- Chức vụ chi tiết (Branch Manager, Media Executive...)
    team_name VARCHAR(100),                      -- Nhóm / Team (BOD, Social Media & Thiết kế, E-commerce...)
    employment_type VARCHAR(30) DEFAULT 'FULL_TIME', -- FULL_TIME, PART_TIME, INTERN, PROBATION, SYSTEM
    responsibilities TEXT,                       -- Việc chính / Mô tả trách nhiệm
    coordination VARCHAR(255),                   -- Phối hợp liên phòng ban
    gender VARCHAR(10),                          -- MALE, FEMALE, OTHER
    dob DATE,                                    -- Ngày sinh
    citizen_id VARCHAR(20),                      -- Số CCCD/Hộ chiếu
    citizen_issue_date DATE,                     -- Ngày cấp
    citizen_issue_place VARCHAR(100),            -- Nơi cấp
    hometown VARCHAR(150),                       -- Quê quán / Nguyên quán
    permanent_address VARCHAR(255),              -- Địa chỉ thường trú
    current_address VARCHAR(255),                -- Chỗ ở hiện tại / Tạm trú
    emergency_contact_name VARCHAR(100),         -- Người liên hệ khẩn cấp
    emergency_contact_phone VARCHAR(20),         -- SĐT khẩn cấp
    last_login_at TIMESTAMP WITH TIME ZONE,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, INACTIVE, LOCKED
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 7. BẢNG KHUÔN MẪU: QUYỀN MẶC ĐỊNH THEO VAI TRÒ (ROLE PERMISSION TEMPLATE)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_ROLE_PERMISSION (
    id BIGSERIAL PRIMARY KEY,
    role_id BIGINT NOT NULL,                     -- Khóa ngoại logic tới M_ROLE.id (Role template)
    permission_id BIGINT NOT NULL,               -- Khóa ngoại logic tới M_PERMISSION.id
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_role_permission UNIQUE (role_id, permission_id)
);

-- ------------------------------------------------------------------------------
-- 8. BẢNG TRANSACTION: QUYỀN HẠN TRỰC TIẾP CỦA NGƯỜI DÙNG (USER DIRECT PERMISSIONS)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_USER_PERMISSION (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,                     -- Khóa ngoại logic tới T_USER.id
    permission_id BIGINT NOT NULL,               -- Khóa ngoại logic tới M_PERMISSION.id
    assigned_by BIGINT,                          -- Khóa ngoại logic tới T_USER.id người gán
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_user_permission UNIQUE (user_id, permission_id)
);

-- ------------------------------------------------------------------------------
-- 9. BẢNG TRANSACTION: QUẢN LÝ TOKEN & PHIÊN ĐĂNG NHẬP (Thay thế Redis)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_TOKEN (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,                     -- Khóa ngoại logic tới T_USER.id
    token VARCHAR(512) NOT NULL,
    token_type VARCHAR(20) NOT NULL DEFAULT 'REFRESH', -- ACCESS, REFRESH
    expired_at TIMESTAMP WITH TIME ZONE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, REVOKED, EXPIRED
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 10. BẢNG TRANSACTION: NHẬT KÝ ĐĂNG NHẬP HỆ THỐNG
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_LOGIN_LOG (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT,                              -- Khóa ngoại logic tới T_USER.id
    username VARCHAR(50) NOT NULL,
    ip_address VARCHAR(45),
    user_agent VARCHAR(255),
    failure_reason VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'SUCCESS', -- SUCCESS, FAILED
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 11. BẢNG TRANSACTION: THÔNG TIN TÀI CHÍNH, THUẾ & TÀI KHOẢN NGÂN HÀNG
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_USER_FINANCE (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE,              -- Khóa ngoại logic 1:1 tới T_USER.id
    bank_id BIGINT,                              -- Khóa ngoại logic tới M_BANK.id
    bank_account_no VARCHAR(50),                 -- Số tài khoản nhận lương
    bank_branch VARCHAR(100),                    -- Chi nhánh mở tài khoản
    tax_code VARCHAR(50),                        -- Mã số thuế cá nhân
    dependents_count INT NOT NULL DEFAULT 0,     -- Số người phụ thuộc giảm trừ gia cảnh
    social_insurance_no VARCHAR(50),             -- Số sổ BHXH
    health_insurance_no VARCHAR(50),             -- Số thẻ BHYT
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, INACTIVE
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 12. BẢNG TRANSACTION: HỢP ĐỒNG LAO ĐỘNG NHÂN SỰ (LABOR CONTRACTS)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_USER_CONTRACT (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL,                     -- Khóa ngoại logic 1:N tới T_USER.id
    contract_number VARCHAR(50) NOT NULL UNIQUE, -- Số HĐLĐ (ví dụ HDLD-2026-0001)
    contract_type VARCHAR(30) NOT NULL,          -- PROBATION, DEFINITE_1Y, DEFINITE_3Y, INDEFINITE, SEASONAL
    start_date DATE NOT NULL,                    -- Ngày bắt đầu hiệu lực
    end_date DATE,                               -- Ngày hết hạn (NULL nếu là không thời hạn)
    signed_date DATE,                            -- Ngày ký hợp đồng
    base_salary NUMERIC(15, 2) NOT NULL DEFAULT 0, -- Lương cơ bản đóng bảo hiểm
    allowance NUMERIC(15, 2) NOT NULL DEFAULT 0,   -- Phụ cấp thỏa thuận cố định
    note VARCHAR(255),                           -- Ghi chú bổ sung
    attachment_url VARCHAR(255),                 -- File đính kèm / scan hợp đồng
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, EXPIRED, TERMINATED
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 13. BẢNG TRANSACTION: ỨNG VIÊN & TUYỂN DỤNG NHÂN SỰ (ATS / CANDIDATES)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_CANDIDATE (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL,                  -- Khóa ngoại logic tới M_COMPANY.id
    department_id BIGINT,                        -- Phòng ban ứng tuyển
    role_id BIGINT,                              -- Vị trí/chức danh ứng tuyển (M_ROLE.id)
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    dob DATE,
    gender VARCHAR(10),                          -- MALE, FEMALE, OTHER
    citizen_id VARCHAR(20),                      -- Số CCCD nếu có sẵn
    cv_url VARCHAR(255),                         -- Link file PDF / Ảnh chụp CV
    source VARCHAR(50) DEFAULT 'DIRECT',         -- Nguồn: TOPCV, FACEBOOK, REFERRAL, TRUCTIEP
    interview_date TIMESTAMP WITH TIME ZONE,     -- Lịch hẹn phỏng vấn
    interviewer_id BIGINT,                       -- Người phỏng vấn (T_USER.id)
    interview_note TEXT,                         -- Đánh giá chuyên môn, kinh nghiệm, thái độ
    interview_score INT,                         -- Điểm đánh giá (1 - 10)
    expected_salary NUMERIC(15, 2),              -- Mức lương mong muốn
    stage VARCHAR(30) NOT NULL DEFAULT 'APPLIED', -- APPLIED, SCREENING, INTERVIEWING, OFFERED, PASSED, REJECTED, WITHDRAWN
    converted_user_id BIGINT,                    -- Ghi nhận user_id khi đã trúng tuyển thành nhân viên
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, INACTIVE
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 14. BẢNG MASTER: ÁNH XẠ SKU SÀN TMĐT -> TÊN HÀNG CHUẨN (pn-ecommerce)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS M_ECOM_SKU_MAPPING (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    channel VARCHAR(30) NOT NULL DEFAULT 'TIKTOK_SHOP',
    seller_sku VARCHAR(100) NOT NULL,
    canonical_code VARCHAR(50) NOT NULL,
    canonical_name VARCHAR(255) NOT NULL,
    unit VARCHAR(30) NOT NULL DEFAULT 'Gói',
    default_vat_rate NUMERIC(5, 4),
    note VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (company_id, channel, seller_sku)
);

-- ------------------------------------------------------------------------------
-- 15. BẢNG TRANSACTION: NHẬT KÝ NHẬP FILE EXCEL SÀN TMĐT (pn-ecommerce)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_ECOM_IMPORT_BATCH (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    channel VARCHAR(30) NOT NULL DEFAULT 'TIKTOK_SHOP',
    file_type VARCHAR(30) NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    period_from DATE,
    period_to DATE,
    total_rows INT NOT NULL DEFAULT 0,
    inserted_count INT NOT NULL DEFAULT 0,
    updated_count INT NOT NULL DEFAULT 0,
    discrepancy_count INT NOT NULL DEFAULT 0,
    summary_note TEXT,
    uploaded_by BIGINT,
    uploaded_by_name VARCHAR(120),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 16. BẢNG TRANSACTION: ĐƠN HÀNG & ĐỐI CHIẾU / LẬP HÓA ĐƠN SÀN TMĐT
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_ECOM_ORDER (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    channel VARCHAR(30) NOT NULL DEFAULT 'TIKTOK_SHOP',
    order_id VARCHAR(64) NOT NULL,
    order_status VARCHAR(60),
    order_substatus VARCHAR(60),
    cancel_return_type VARCHAR(60),
    cancel_reason VARCHAR(255),
    order_created_at TIMESTAMP WITH TIME ZONE,
    delivered_at TIMESTAMP WITH TIME ZONE,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    shipping_provider VARCHAR(100),
    tracking_id VARCHAR(100),
    payment_method VARCHAR(100),
    order_channel VARCHAR(80),
    creator_handle VARCHAR(120),
    total_quantity INT NOT NULL DEFAULT 0,
    original_price_total NUMERIC(18, 2) NOT NULL DEFAULT 0,
    seller_discount_total NUMERIC(18, 2) NOT NULL DEFAULT 0,
    platform_voucher_total NUMERIC(18, 2) NOT NULL DEFAULT 0,
    payment_discount_total NUMERIC(18, 2) NOT NULL DEFAULT 0,
    after_discount_total NUMERIC(18, 2) NOT NULL DEFAULT 0,
    shipping_fee_buyer NUMERIC(18, 2) NOT NULL DEFAULT 0,
    buyer_paid_total NUMERIC(18, 2) NOT NULL DEFAULT 0,
    order_refund_amount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    order_source_rows VARCHAR(120),
    order_batch_id BIGINT,
    has_income BOOLEAN NOT NULL DEFAULT FALSE,
    settled_at DATE,
    income_total_revenue NUMERIC(18, 2) NOT NULL DEFAULT 0,
    income_refund_after_discount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    net_platform_fee NUMERIC(18, 2),
    settlement_amount NUMERIC(18, 2),
    fees_detail_json TEXT,
    income_source_row INT,
    income_batch_id BIGINT,
    reconcile_status VARCHAR(40) NOT NULL DEFAULT 'DELIVERED_NO_INCOME',
    price_diff NUMERIC(18, 2) NOT NULL DEFAULT 0,
    settlement_diff NUMERIC(18, 2),
    has_discrepancy BOOLEAN NOT NULL DEFAULT FALSE,
    buyer_invoice_name VARCHAR(200),
    buyer_invoice_address VARCHAR(350),
    buyer_tax_code VARCHAR(50),
    buyer_verified BOOLEAN NOT NULL DEFAULT FALSE,
    tax_basis VARCHAR(30),
    vat_rate NUMERIC(5, 4),
    amount_before_vat NUMERIC(18, 2),
    vat_amount NUMERIC(18, 2),
    invoice_total_amount NUMERIC(18, 2),
    invoice_date DATE,
    invoice_number VARCHAR(60),
    invoice_note VARCHAR(300),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (company_id, channel, order_id)
);

-- ------------------------------------------------------------------------------
-- 17. BẢNG TRANSACTION: CHI TIẾT DÒNG SẢN PHẨM ĐƠN HÀNG SÀN TMĐT
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_ECOM_ORDER_ITEM (
    id BIGSERIAL PRIMARY KEY,
    order_record_id BIGINT NOT NULL,
    company_id BIGINT NOT NULL DEFAULT 1,
    channel VARCHAR(30) NOT NULL DEFAULT 'TIKTOK_SHOP',
    order_id VARCHAR(64) NOT NULL,
    line_no INT NOT NULL DEFAULT 1,
    platform_sku_id VARCHAR(64),
    seller_sku VARCHAR(100),
    canonical_code VARCHAR(50),
    product_name VARCHAR(300) NOT NULL,
    variation VARCHAR(100),
    unit VARCHAR(30) NOT NULL DEFAULT 'Gói',
    quantity INT NOT NULL DEFAULT 1,
    return_quantity INT NOT NULL DEFAULT 0,
    unit_original_price NUMERIC(18, 2) NOT NULL DEFAULT 0,
    subtotal_before_discount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    seller_discount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    platform_discount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    payment_discount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    subtotal_after_discount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    shipping_fee_buyer NUMERIC(18, 2) NOT NULL DEFAULT 0,
    item_buyer_paid NUMERIC(18, 2) NOT NULL DEFAULT 0,
    source_row_no INT,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 18. BẢNG TRANSACTION: LỊCH SỬ RÚT TIỀN TỪ SÀN TMĐT
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_ECOM_WITHDRAWAL (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    channel VARCHAR(30) NOT NULL DEFAULT 'TIKTOK_SHOP',
    tx_type VARCHAR(40) NOT NULL,
    reference_id VARCHAR(80) NOT NULL,
    requested_at DATE,
    succeeded_at DATE,
    amount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    tx_status VARCHAR(40),
    bank_account_masked VARCHAR(80),
    import_batch_id BIGINT,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (company_id, channel, reference_id)
);

-- ------------------------------------------------------------------------------
-- 19. BẢNG TRANSACTION: QUẢN LÝ CÔNG VIỆC / GIAO VIỆC (pn-ticket)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_TASK (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    code VARCHAR(30) NOT NULL UNIQUE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    priority VARCHAR(20) NOT NULL DEFAULT 'MEDIUM',
    task_status VARCHAR(30) NOT NULL DEFAULT 'TODO',
    progress_percent INT NOT NULL DEFAULT 0,
    creator_id BIGINT NOT NULL,
    assignee_id BIGINT NOT NULL,
    department_id BIGINT,
    due_date TIMESTAMP WITH TIME ZONE,
    submitted_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    review_note TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 20. BẢNG TRANSACTION: NỘP KẾT QUẢ CÔNG VIỆC (VERSIONED SUBMISSIONS)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_TASK_SUBMISSION (
    id BIGSERIAL PRIMARY KEY,
    task_id BIGINT NOT NULL,
    version_no INT NOT NULL DEFAULT 1,
    submitted_by BIGINT NOT NULL,
    note TEXT,
    external_links_json TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 21. BẢNG TRANSACTION: LƯU TRỮ TỆP ĐÍNH KÈM DÙNG CHUNG (MULTI-MODULE)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_FILE_OBJECT (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    owner_type VARCHAR(40) NOT NULL,
    owner_id BIGINT NOT NULL,
    original_filename VARCHAR(255) NOT NULL,
    stored_filename VARCHAR(255) NOT NULL,
    relative_path VARCHAR(500) NOT NULL,
    content_type VARCHAR(120),
    file_size BIGINT NOT NULL DEFAULT 0,
    uploaded_by BIGINT,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 22. BẢNG TRANSACTION: TRAO ĐỔI & NHẬT KÝ HOẠT ĐỘNG CÔNG VIỆC
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_TASK_COMMENT (
    id BIGSERIAL PRIMARY KEY,
    task_id BIGINT NOT NULL,
    author_id BIGINT NOT NULL,
    comment_type VARCHAR(30) NOT NULL DEFAULT 'COMMENT',
    content TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 23. BẢNG TRANSACTION: THÔNG BÁO 2 CHIỀU DÙNG CHUNG (MULTI-MODULE)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS T_NOTIFICATION (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    module VARCHAR(30) NOT NULL DEFAULT 'TICKET',
    recipient_id BIGINT NOT NULL,
    actor_id BIGINT,
    actor_name VARCHAR(120),
    type VARCHAR(40) NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    target_type VARCHAR(40) NOT NULL DEFAULT 'TASK',
    target_id BIGINT,
    target_url VARCHAR(255),
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    read_at TIMESTAMP WITH TIME ZONE,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- ==============================================================================
-- DỮ LIỆU KHỞI TẠO BAN ĐẦU (SEED DATA TỰ SINH ID TỰ ĐỘNG BỞI DATABASE)
-- Đồng bộ theo Sơ đồ Nhân sự & Company Overview Premier Nuts (30/11/2026)
-- ==============================================================================

-- 1. Seed M_COMPANY (ID tự sinh)
INSERT INTO M_COMPANY (code, name, slogan, branch_name, tax_code, email, phone, address, website, description, vision, mission, core_values, status)
VALUES (
    'PREMIER_NUTS',
    'Công Ty Cổ Phần Nông Sản Premier Nuts',
    'Hạt cho người trẻ hiện đại',
    'Chi nhánh TP. Hồ Chí Minh',
    '3502320150',
    'contact@premiernuts.vn',
    '0949382374',
    '131/53/3 đường số 6, khu phố 1, p. Linh Xuân, Thủ Đức, TP HCM',
    'https://premiernuts.vn',
    E'Premier Nuts ra đời bắt nguồn từ một lý do đơn giản: sống khỏe không cần phải khó đến vậy. Không bắt bạn đổi cả lối sống, không ép kiêng khem khắt khe — chỉ cần thêm một chút hạt dinh dưỡng vào ngày của bạn là đủ để bắt đầu.\n\nCái tên "Premier" nói lên tiêu chuẩn tụi mình theo đuổi: hạt ngon, chất lượng hàng đầu. Từ hạt chia, hạnh nhân, óc chó đến hạt điều, hạt bí... Premier Nuts muốn là người bạn đồng hành cho mọi loại hạt dinh dưỡng trong cuộc sống của bạn.',
    'Khi người trẻ Việt Nam nghĩ đến hạt dinh dưỡng cho một lối sống khỏe mạnh, tiện lợi - Premier Nuts muốn là cái tên đầu tiên hiện lên trong đầu.',
    'Tụi mình muốn biến việc chăm sóc sức khỏe từ một áp lực thành một thói quen nhẹ tênh, bắt đầu từ những loại hạt dinh dưỡng quen thuộc mỗi ngày, dành cho những người trẻ bận rộn nhưng vẫn muốn sống tử tế với bản thân.',
    E'• Tiện lợi thông minh – mọi sản phẩm và trải nghiệm đều hướng đến việc giúp bạn sống khỏe mà không cần thay đổi cả nhịp sống của mình.\n• Chân thật & minh bạch – nguồn gốc rõ ràng, công dụng được truyền tải đúng mức, không cường điệu.\n• Cân bằng, không cực đoan – cổ vũ lối sống khỏe nhẹ nhàng, không áp đặt chế độ kiêng khem khắt khe.\n• Đồng hành cùng người trẻ – Premier Nuts luôn ở bên bạn như một người bạn đồng hành thấu hiểu.',
    'ACTIVE'
) ON CONFLICT (code) DO NOTHING;

-- 2. Seed M_DEPARTMENT (5 phòng ban thực tế Chi nhánh HCM)
INSERT INTO M_DEPARTMENT (company_id, code, name, description, status)
SELECT c.id, dept.code, dept.name, dept.description, 'ACTIVE'
FROM M_COMPANY c
CROSS JOIN (
    VALUES
        ('BGD', 'Ban Giám Đốc (Management)', 'Định hướng chiến lược, mục tiêu kinh doanh, duyệt kế hoạch, ngân sách và quản lý nhân sự các phòng ban'),
        ('KETOAN', 'Kế Toán & Hành Chính', 'Hạch toán, hóa đơn, chứng từ, đối chiếu thu chi với ngân sách đã duyệt, hồ sơ nhân sự và hợp đồng'),
        ('MARKETING', 'Marketing (Social Media, Thiết Kế & E-commerce)', 'Xây dựng kênh nội dung Social Media, quản lý thiết kế thương hiệu, vận hành sàn Shopee & TikTok Shop và thu mua'),
        ('OPERATIONS', 'Vận Hành (Operations - QC & Fulfillment)', 'Kiểm soát chất lượng hàng hóa nhận từ NCC (QC), quản lý kho, đóng gói đơn hàng theo quy cách và giao ĐVVC'),
        ('TECHNOLOGY', 'Công Nghệ Thông Tin (Technology / IT)', 'Phát triển & quản trị Website, hệ thống ERP, tên miền, hosting, email công ty, hỗ trợ kỹ thuật và bảo mật tài khoản')
) AS dept(code, name, description)
WHERE c.code = 'PREMIER_NUTS'
AND NOT EXISTS (
    SELECT 1 FROM M_DEPARTMENT d WHERE d.company_id = c.id AND d.code = dept.code
);

-- 3. Seed M_ROLE (Template vai trò & phân cấp bậc chuẩn)
INSERT INTO M_ROLE (code, name, description, level, status)
VALUES
    ('ROLE_ADMIN', 'Quản Trị Viên Hệ Thống', 'Toàn quyền cấu hình, nhân sự và phân quyền Premier Nuts ERP', 1, 'ACTIVE'),
    ('ROLE_DIRECTOR', 'Ban Giám Đốc', 'Phê duyệt hạn mức, dự toán, xem toàn bộ báo cáo và điều hành', 2, 'ACTIVE'),
    ('ROLE_BRANCH_MANAGER', 'Quản Lý Chi Nhánh (Branch Manager)', 'Định hướng chiến lược, duyệt kế hoạch, ngân sách, theo dõi KPI và điều phối các phòng ban chi nhánh', 3, 'ACTIVE'),
    ('ROLE_MARKETING_MANAGER', 'Quản Lý Social Media & Thiết Kế', 'Xây kênh content, duyệt kịch bản, quản lý toàn bộ thiết kế thương hiệu và điều phối team Media', 4, 'ACTIVE'),
    ('ROLE_KE_TOAN', 'Kế Toán & Hành Chính', 'Hạch toán, hóa đơn, chứng từ, đối chiếu thu chi, quản lý hồ sơ nhân sự và hợp đồng lao động', 5, 'ACTIVE'),
    ('ROLE_MEDIA_EXECUTIVE', 'Chuyên Viên Media & Thiết Kế', 'Sản xuất kịch bản, quay dựng video TikTok/Instagram, thiết kế và soạn bài đăng Social Media', 5, 'ACTIVE'),
    ('ROLE_ECOMMERCE_EXECUTIVE', 'Chuyên Viên Thương Mại Điện Tử', 'Vận hành độc lập sàn Shopee/TikTok Shop: sản phẩm, giá, tồn kho, khuyến mãi, đơn hàng và báo cáo', 5, 'ACTIVE'),
    ('ROLE_QC_FULFILLMENT', 'Nhân Viên QC & Fulfillment', 'Kiểm soát chất lượng hàng hóa từ NCC, quản lý tồn kho, đóng gói theo quy cách và giao ĐVVC', 5, 'ACTIVE'),
    ('ROLE_IT_DEVELOPER', 'Kỹ Sư CNTT & Web', 'Phát triển website, quản trị hạ tầng số, tên miền, hosting, email công ty và hỗ trợ kỹ thuật', 5, 'ACTIVE')
ON CONFLICT (code) DO NOTHING;

-- 4. Seed M_PERMISSION (Quyền hạn chi tiết theo Module - 33 quyền)
INSERT INTO M_PERMISSION (code, name, module, description, status)
VALUES
    -- Phân hệ Tài Khoản & Nhân Sự (IDENTITY)
    ('USER_VIEW', 'Xem danh sách nhân sự', 'IDENTITY', 'Quyền tra cứu danh sách nhân sự trong công ty', 'ACTIVE'),
    ('USER_MANAGE', 'Thêm/sửa/khóa nhân sự', 'IDENTITY', 'Quyền quản trị tài khoản nhân viên', 'ACTIVE'),
    ('ROLE_ASSIGN', 'Phân quyền người dùng', 'IDENTITY', 'Quyền chọn vai trò và tùy biến permission', 'ACTIVE'),

    -- Phân hệ Kho Vận & Vật Tư (INVENTORY)
    ('INVENTORY_VIEW', 'Xem tồn kho hạt & vật tư', 'INVENTORY', 'Tra cứu số lượng tồn kho hạt nông sản và bao bì', 'ACTIVE'),
    ('INVENTORY_IMPORT', 'Nhập kho hạt mới', 'INVENTORY', 'Tạo phiếu nhập lô hạt nguyên liệu', 'ACTIVE'),
    ('INVENTORY_EXPORT', 'Xuất kho chế biến', 'INVENTORY', 'Tạo phiếu xuất kho phục vụ sản xuất và giao hàng', 'ACTIVE'),
    ('INVENTORY_AUDIT', 'Kiểm kê kho', 'INVENTORY', 'Đối soát và kiểm kê số lượng thực tế trong kho', 'ACTIVE'),

    -- Phân hệ Quản Lý Chi Nhánh (BRANCH)
    ('BRANCH_MANAGE', 'Quản lý chi nhánh', 'BRANCH', 'Điều hành hoạt động và phân bổ nguồn lực chi nhánh', 'ACTIVE'),
    ('BRANCH_INVENTORY_VIEW', 'Xem kho chi nhánh', 'BRANCH', 'Tra cứu số lượng tồn kho tại các điểm kho chi nhánh', 'ACTIVE'),

    -- Phân hệ Tài Chính Kế Toán (FINANCE)
    ('FINANCE_VIEW', 'Xem báo cáo tài chính', 'FINANCE', 'Tra cứu dòng tiền, công nợ và sổ quỹ doanh nghiệp', 'ACTIVE'),
    ('FINANCE_MANAGE', 'Quản lý thu chi & công nợ', 'FINANCE', 'Tạo phiếu thu chi, duyệt đối soát hóa đơn', 'ACTIVE'),

    -- Phân hệ Phân Xưởng Sản Xuất (MANUFACTURING)
    ('MANUFACTURING_VIEW', 'Xem kế hoạch sản xuất', 'MANUFACTURING', 'Tra cứu ca sản xuất, định mức rang sấy hạt', 'ACTIVE'),
    ('MANUFACTURING_EXECUTE', 'Thực thi lệnh chế biến', 'MANUFACTURING', 'Vận hành chuyền chế biến, rang sấy và đóng gói', 'ACTIVE'),

    -- Phân hệ Kiểm Định Chất Lượng (QC)
    ('QC_VIEW', 'Xem hồ sơ kiểm định', 'QC', 'Tra cứu kết quả kiểm định chất lượng lô hạt', 'ACTIVE'),
    ('QC_INSPECT', 'Đánh giá & phân hạng hạt', 'QC', 'Thực hiện kiểm định độ ẩm, sâu mọt và cấp chứng chỉ', 'ACTIVE'),

    -- Phân hệ Ban Giám Đốc & Quản Trị (MANAGEMENT)
    ('DIRECTOR_APPROVE', 'Phê duyệt cấp Giám Đốc', 'MANAGEMENT', 'Phê duyệt các hợp đồng, hạn mức và đơn hàng trọng điểm', 'ACTIVE'),
    ('REPORT_VIEW', 'Xem báo cáo thống kê toàn diện', 'MANAGEMENT', 'Xem dashboard số liệu tổng hợp doanh thu, tồn kho toàn công ty', 'ACTIVE'),

    -- Phân hệ Quản Trị Hệ Thống (SYSTEM)
    ('DASHBOARD_VIEW', 'Bảng điều khiển & Thống kê', 'SYSTEM', 'Xem các chỉ số thống kê và bàn làm việc tổng thể', 'ACTIVE'),
    ('LOG_VIEW', 'Nhật ký truy cập hệ thống', 'SYSTEM', 'Tra cứu lịch sử đăng nhập và kiểm toán an toàn', 'ACTIVE'),
    ('HEALTH_VIEW', 'Giám sát hệ thống', 'SYSTEM', 'Kiểm tra tình trạng sức khỏe máy chủ và cơ sở dữ liệu', 'ACTIVE'),

    -- Phân hệ Hồ Sơ Doanh Nghiệp (COMPANY)
    ('COMPANY_VIEW', 'Xem thông tin pháp nhân công ty', 'COMPANY', 'Tra cứu hồ sơ pháp lý và thông tin doanh nghiệp', 'ACTIVE'),
    ('COMPANY_MANAGE', 'Quản lý thông tin doanh nghiệp', 'COMPANY', 'Cập nhật mã số thuế, địa chỉ, hotline, tầm nhìn, sứ mệnh doanh nghiệp', 'ACTIVE'),

    -- Phân hệ Quản Trị Nhân Sự (HRM)
    ('HRM_VIEW', 'Xem hồ sơ nhân sự & hợp đồng', 'HRM', 'Tra cứu hồ sơ tài chính, hợp đồng lao động và ứng viên', 'ACTIVE'),
    ('HRM_MANAGE', 'Quản lý nhân sự & tuyển dụng', 'HRM', 'Cập nhật tài chính, hợp đồng lao động và chuyển đổi ứng viên', 'ACTIVE'),

    -- Phân hệ Marketing & Thiết Kế (MARKETING)
    ('MARKETING_VIEW', 'Xem kế hoạch & nội dung Marketing', 'MARKETING', 'Tra cứu lịch đăng bài, tài nguyên thiết kế và chiến dịch Marketing', 'ACTIVE'),
    ('MARKETING_MANAGE', 'Quản lý nội dung & thiết kế Marketing', 'MARKETING', 'Lên lịch đăng, duyệt kịch bản, quản lý thiết kế và chiến dịch thương hiệu', 'ACTIVE'),

    -- Phân hệ Thương Mại Điện Tử (ECOMMERCE)
    ('ECOMMERCE_VIEW', 'Xem vận hành sàn Thương mại điện tử', 'ECOMMERCE', 'Tra cứu sản phẩm, tồn kho, đơn hàng và số liệu bán hàng Shopee/TikTok Shop', 'ACTIVE'),
    ('ECOMMERCE_MANAGE', 'Quản lý vận hành sàn TMĐT', 'ECOMMERCE', 'Vận hành sản phẩm, giá, tồn kho, khuyến mãi và đơn hàng Shopee/TikTok Shop', 'ACTIVE'),

    -- Phân hệ Thu Mua & Nhà Cung Cấp (PROCUREMENT)
    ('PROCUREMENT_VIEW', 'Xem hồ sơ thu mua & nhà cung cấp', 'PROCUREMENT', 'Tra cứu báo giá, đề xuất mua hàng và danh sách nhà cung cấp', 'ACTIVE'),
    ('PROCUREMENT_MANAGE', 'Quản lý thu mua & làm việc NCC', 'PROCUREMENT', 'Tạo đề xuất mua hàng, đặt PO, làm việc NCC nguyên liệu, bao bì và xử lý hàng lỗi', 'ACTIVE'),

    -- Phân hệ Quản Lý Công Việc & Thông Báo (TICKET)
    ('TASK_VIEW', 'Xem công việc & thông báo', 'TICKET', 'Xem danh sách công việc được giao, cập nhật tiến độ và nộp kết quả', 'ACTIVE'),
    ('TASK_CREATE', 'Tạo & giao công việc mới', 'TICKET', 'Khởi tạo task, phân công người thực hiện và duyệt kết quả đã nộp', 'ACTIVE'),
    ('TASK_MANAGE', 'Quản lý toàn bộ công việc công ty', 'TICKET', 'Theo dõi, điều phối và chỉnh sửa công việc của tất cả phòng ban', 'ACTIVE')
ON CONFLICT (code) DO NOTHING;

-- 5. Seed T_ROLE_PERMISSION (Role Template)
INSERT INTO T_ROLE_PERMISSION (role_id, permission_id)
SELECT r.id, p.id
FROM (
    VALUES
        -- ROLE_ADMIN: Toàn bộ quyền
        ('ROLE_ADMIN', 'USER_VIEW'),
        ('ROLE_ADMIN', 'USER_MANAGE'),
        ('ROLE_ADMIN', 'ROLE_ASSIGN'),
        ('ROLE_ADMIN', 'INVENTORY_VIEW'),
        ('ROLE_ADMIN', 'INVENTORY_IMPORT'),
        ('ROLE_ADMIN', 'INVENTORY_EXPORT'),
        ('ROLE_ADMIN', 'INVENTORY_AUDIT'),
        ('ROLE_ADMIN', 'BRANCH_MANAGE'),
        ('ROLE_ADMIN', 'BRANCH_INVENTORY_VIEW'),
        ('ROLE_ADMIN', 'FINANCE_VIEW'),
        ('ROLE_ADMIN', 'FINANCE_MANAGE'),
        ('ROLE_ADMIN', 'MANUFACTURING_VIEW'),
        ('ROLE_ADMIN', 'MANUFACTURING_EXECUTE'),
        ('ROLE_ADMIN', 'QC_VIEW'),
        ('ROLE_ADMIN', 'QC_INSPECT'),
        ('ROLE_ADMIN', 'DIRECTOR_APPROVE'),
        ('ROLE_ADMIN', 'REPORT_VIEW'),
        ('ROLE_ADMIN', 'DASHBOARD_VIEW'),
        ('ROLE_ADMIN', 'LOG_VIEW'),
        ('ROLE_ADMIN', 'HEALTH_VIEW'),
        ('ROLE_ADMIN', 'COMPANY_VIEW'),
        ('ROLE_ADMIN', 'COMPANY_MANAGE'),
        ('ROLE_ADMIN', 'HRM_VIEW'),
        ('ROLE_ADMIN', 'HRM_MANAGE'),
        ('ROLE_ADMIN', 'MARKETING_VIEW'),
        ('ROLE_ADMIN', 'MARKETING_MANAGE'),
        ('ROLE_ADMIN', 'ECOMMERCE_VIEW'),
        ('ROLE_ADMIN', 'ECOMMERCE_MANAGE'),
        ('ROLE_ADMIN', 'PROCUREMENT_VIEW'),
        ('ROLE_ADMIN', 'PROCUREMENT_MANAGE'),
        ('ROLE_ADMIN', 'TASK_VIEW'),
        ('ROLE_ADMIN', 'TASK_CREATE'),
        ('ROLE_ADMIN', 'TASK_MANAGE'),

        -- ROLE_DIRECTOR
        ('ROLE_DIRECTOR', 'USER_VIEW'),
        ('ROLE_DIRECTOR', 'INVENTORY_VIEW'),
        ('ROLE_DIRECTOR', 'INVENTORY_IMPORT'),
        ('ROLE_DIRECTOR', 'INVENTORY_EXPORT'),
        ('ROLE_DIRECTOR', 'INVENTORY_AUDIT'),
        ('ROLE_DIRECTOR', 'BRANCH_MANAGE'),
        ('ROLE_DIRECTOR', 'BRANCH_INVENTORY_VIEW'),
        ('ROLE_DIRECTOR', 'FINANCE_VIEW'),
        ('ROLE_DIRECTOR', 'FINANCE_MANAGE'),
        ('ROLE_DIRECTOR', 'MANUFACTURING_VIEW'),
        ('ROLE_DIRECTOR', 'MANUFACTURING_EXECUTE'),
        ('ROLE_DIRECTOR', 'QC_VIEW'),
        ('ROLE_DIRECTOR', 'QC_INSPECT'),
        ('ROLE_DIRECTOR', 'DIRECTOR_APPROVE'),
        ('ROLE_DIRECTOR', 'REPORT_VIEW'),
        ('ROLE_DIRECTOR', 'COMPANY_VIEW'),
        ('ROLE_DIRECTOR', 'COMPANY_MANAGE'),
        ('ROLE_DIRECTOR', 'HRM_VIEW'),
        ('ROLE_DIRECTOR', 'HRM_MANAGE'),
        ('ROLE_DIRECTOR', 'MARKETING_VIEW'),
        ('ROLE_DIRECTOR', 'MARKETING_MANAGE'),
        ('ROLE_DIRECTOR', 'ECOMMERCE_VIEW'),
        ('ROLE_DIRECTOR', 'ECOMMERCE_MANAGE'),
        ('ROLE_DIRECTOR', 'PROCUREMENT_VIEW'),
        ('ROLE_DIRECTOR', 'PROCUREMENT_MANAGE'),
        ('ROLE_DIRECTOR', 'TASK_VIEW'),
        ('ROLE_DIRECTOR', 'TASK_CREATE'),
        ('ROLE_DIRECTOR', 'TASK_MANAGE'),

        -- ROLE_BRANCH_MANAGER (Đào Đức Minh)
        ('ROLE_BRANCH_MANAGER', 'DASHBOARD_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'DIRECTOR_APPROVE'),
        ('ROLE_BRANCH_MANAGER', 'BRANCH_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'BRANCH_INVENTORY_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'COMPANY_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'COMPANY_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'USER_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'HRM_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'HRM_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'FINANCE_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'INVENTORY_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'INVENTORY_IMPORT'),
        ('ROLE_BRANCH_MANAGER', 'INVENTORY_EXPORT'),
        ('ROLE_BRANCH_MANAGER', 'QC_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'MARKETING_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'MARKETING_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'ECOMMERCE_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'ECOMMERCE_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'PROCUREMENT_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'PROCUREMENT_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'REPORT_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'TASK_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'TASK_CREATE'),
        ('ROLE_BRANCH_MANAGER', 'TASK_MANAGE'),

        -- ROLE_MARKETING_MANAGER (Trần Hoàng Phúc)
        ('ROLE_MARKETING_MANAGER', 'DASHBOARD_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'COMPANY_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'USER_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'REPORT_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'MARKETING_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'MARKETING_MANAGE'),
        ('ROLE_MARKETING_MANAGER', 'ECOMMERCE_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'PROCUREMENT_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'TASK_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'TASK_CREATE'),
        ('ROLE_MARKETING_MANAGER', 'TASK_MANAGE'),

        -- ROLE_KE_TOAN (Nguyễn Anh Minh)
        ('ROLE_KE_TOAN', 'DASHBOARD_VIEW'),
        ('ROLE_KE_TOAN', 'COMPANY_VIEW'),
        ('ROLE_KE_TOAN', 'USER_VIEW'),
        ('ROLE_KE_TOAN', 'FINANCE_VIEW'),
        ('ROLE_KE_TOAN', 'FINANCE_MANAGE'),
        ('ROLE_KE_TOAN', 'HRM_VIEW'),
        ('ROLE_KE_TOAN', 'HRM_MANAGE'),
        ('ROLE_KE_TOAN', 'INVENTORY_VIEW'),
        ('ROLE_KE_TOAN', 'PROCUREMENT_VIEW'),
        ('ROLE_KE_TOAN', 'REPORT_VIEW'),
        ('ROLE_KE_TOAN', 'ECOMMERCE_VIEW'),
        ('ROLE_KE_TOAN', 'ECOMMERCE_MANAGE'),
        ('ROLE_KE_TOAN', 'TASK_VIEW'),
        ('ROLE_KE_TOAN', 'TASK_CREATE'),

        -- ROLE_MEDIA_EXECUTIVE (Trần Hữu Khánh Đăng)
        ('ROLE_MEDIA_EXECUTIVE', 'COMPANY_VIEW'),
        ('ROLE_MEDIA_EXECUTIVE', 'MARKETING_VIEW'),
        ('ROLE_MEDIA_EXECUTIVE', 'MARKETING_MANAGE'),
        ('ROLE_MEDIA_EXECUTIVE', 'TASK_VIEW'),

        -- ROLE_ECOMMERCE_EXECUTIVE (Vương Quốc Thịnh, Đỗ Hoàng Huy)
        ('ROLE_ECOMMERCE_EXECUTIVE', 'COMPANY_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'ECOMMERCE_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'ECOMMERCE_MANAGE'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'INVENTORY_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'MARKETING_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'PROCUREMENT_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'TASK_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'TASK_CREATE'),

        -- ROLE_QC_FULFILLMENT (Vũ Văn Thiêm)
        ('ROLE_QC_FULFILLMENT', 'COMPANY_VIEW'),
        ('ROLE_QC_FULFILLMENT', 'QC_VIEW'),
        ('ROLE_QC_FULFILLMENT', 'QC_INSPECT'),
        ('ROLE_QC_FULFILLMENT', 'INVENTORY_VIEW'),
        ('ROLE_QC_FULFILLMENT', 'INVENTORY_IMPORT'),
        ('ROLE_QC_FULFILLMENT', 'INVENTORY_EXPORT'),
        ('ROLE_QC_FULFILLMENT', 'INVENTORY_AUDIT'),
        ('ROLE_QC_FULFILLMENT', 'ECOMMERCE_VIEW'),
        ('ROLE_QC_FULFILLMENT', 'TASK_VIEW'),

        -- ROLE_IT_DEVELOPER
        ('ROLE_IT_DEVELOPER', 'COMPANY_VIEW'),
        ('ROLE_IT_DEVELOPER', 'DASHBOARD_VIEW'),
        ('ROLE_IT_DEVELOPER', 'HEALTH_VIEW'),
        ('ROLE_IT_DEVELOPER', 'LOG_VIEW'),
        ('ROLE_IT_DEVELOPER', 'USER_VIEW'),
        ('ROLE_IT_DEVELOPER', 'TASK_VIEW'),
        ('ROLE_IT_DEVELOPER', 'TASK_CREATE')
) AS mapping(role_code, perm_code)
JOIN M_ROLE r ON r.code = mapping.role_code
JOIN M_PERMISSION p ON p.code = mapping.perm_code
WHERE NOT EXISTS (
    SELECT 1 FROM T_ROLE_PERMISSION rp WHERE rp.role_id = r.id AND rp.permission_id = p.id
);

-- 6. Seed T_USER (Tài khoản hệ thống + 8 nhân sự chính thức Premier Nuts HCM)
-- Password mặc định: admin123 (BCrypt hash)
INSERT INTO T_USER (
    company_id, department_id, role_id, username, password_hash,
    full_name, email, phone, job_title, team_name, employment_type,
    responsibilities, coordination, status
)
SELECT
    c.id,
    d.id,
    r.id,
    u.username,
    '$2a$10$/sIGVKgW6Yjt4Wvz66LoxuRnaqv36NqCO1YQhmIXrJWJz1n72x.Cm',
    u.full_name,
    u.email,
    u.phone,
    u.job_title,
    u.team_name,
    u.employment_type,
    u.responsibilities,
    u.coordination,
    'ACTIVE'
FROM M_COMPANY c
JOIN (
    VALUES
        (
            'admin', 'BGD', 'ROLE_ADMIN',
            'Quản Trị Hệ Thống', 'admin@premiernuts.vn', '0901234567',
            'System Administrator', 'System', 'SYSTEM',
            'Tài khoản quản trị tối cao hệ thống Premier Nuts ERP',
            '—'
        ),
        (
            'minh.dao', 'BGD', 'ROLE_BRANCH_MANAGER',
            'Đào Đức Minh', 'ducminh.htdn@gmail.com', '0777086672',
            'Branch Manager', 'BOD', 'FULL_TIME',
            E'• Định hướng chiến lược, mục tiêu kinh doanh\n• Duyệt kế hoạch, ngân sách, khoản chi lớn\n• Theo dõi KPI, quản lý nhân sự các phòng ban',
            '—'
        ),
        (
            'minh.nguyen', 'KETOAN', 'ROLE_KE_TOAN',
            'Nguyễn Anh Minh', 'anhminhn820@gmail.com', '0949382374',
            'Accountant & Admin', 'BOD', 'FULL_TIME',
            E'• Hạch toán, hóa đơn, chứng từ\n• Đối chiếu thu – chi với ngân sách đã duyệt\n• Hồ sơ nhân sự, hợp đồng',
            'Báo cáo Đức Minh'
        ),
        (
            'phuc.tran', 'MARKETING', 'ROLE_MARKETING_MANAGER',
            'Trần Hoàng Phúc', 'hoangphuc16396@gmail.com', '0932324400',
            'Social Media & Design Manager', 'Social Media & Thiết kế', 'FULL_TIME',
            E'• Xây kênh content: bài post Facebook/Instagram, video clip TikTok/Instagram\n• Lên lịch đăng; duyệt kịch bản, caption, hình ảnh\n• Quản lý toàn bộ thiết kế của công ty (banner, nhãn, bao bì, ảnh sản phẩm)\n• Quản lý & giao việc cho Khánh Đăng',
            'Báo cáo Đức Minh; phối hợp Ecom (Quốc Thịnh, Hoàng Huy)'
        ),
        (
            'dang.tran', 'MARKETING', 'ROLE_MEDIA_EXECUTIVE',
            'Trần Hữu Khánh Đăng', 'khanhdange26@gmail.com', '0931357900',
            'Media Executive', 'Social Media & Thiết kế', 'FULL_TIME',
            E'• Kịch bản, quay dựng video clip TikTok/Instagram\n• Thiết kế & soạn bài đăng Facebook/Instagram theo lịch\n• Kiểm hình ảnh, thiết kế đúng quy định quảng cáo',
            'Báo cáo Hoàng Phúc; phối hợp Ecom'
        ),
        (
            'thinh.vuong', 'MARKETING', 'ROLE_ECOMMERCE_EXECUTIVE',
            'Vương Quốc Thịnh', 'vquocthinh0204@gmail.com', '0358538400',
            'E-commerce Executive · Shopee', 'E-commerce (Độc lập)', 'FULL_TIME',
            E'• Vận hành Shopee: sản phẩm, giá, tồn kho, đơn hàng\n• Chạy chương trình khuyến mãi sàn\n• Theo dõi số bán, báo cáo định kỳ; tự chịu trách nhiệm kết quả sàn',
            'Phối hợp Hoàng Phúc, Khánh Đăng (content, thiết kế); Văn Thiêm (đóng đơn)'
        ),
        (
            'huy.do', 'MARKETING', 'ROLE_ECOMMERCE_EXECUTIVE',
            'Đỗ Hoàng Huy', 'dohuy2204@gmail.com', '0976739433',
            'E-commerce Executive · TikTok Shop · kiêm Thu mua', 'E-commerce (Độc lập)', 'FULL_TIME',
            E'• Vận hành TikTok Shop: sản phẩm, giá, tồn kho, đơn hàng, khuyến mãi; tự chịu trách nhiệm kết quả sàn\n• Thu mua: NCC nguyên liệu, bao bì, giftbox, in ấn; xử lý hàng lỗi với NCC',
            'Phối hợp Hoàng Phúc, Khánh Đăng (content, thiết kế); Văn Thiêm (nhận hàng, đóng đơn)'
        ),
        (
            'thiem.vu', 'OPERATIONS', 'ROLE_QC_FULFILLMENT',
            'Vũ Văn Thiêm', 'vucompany2023@gmail.com', '0869397817',
            'QC & Fulfillment', 'QC & Giao hàng', 'FULL_TIME',
            E'• Kiểm chất lượng hàng nhận từ NCC\n• Đóng đơn theo quy cách, giao ĐVVC',
            'Quốc Thịnh, Hoàng Huy (đơn sàn, nhận hàng)'
        ),
        (
            'duc.nguyen', 'TECHNOLOGY', 'ROLE_ADMIN',
            'Nguyễn Đình Đức', 'dinhduclt03@gmail.com', '0937655080',
            'IT & Web Developer', 'IT', 'FULL_TIME',
            E'• Website; tên miền, hosting, email công ty\n• Hỗ trợ kỹ thuật, bảo mật tài khoản',
            'Hỗ trợ các phòng ban'
        )
) AS u(username, dept_code, role_code, full_name, email, phone, job_title, team_name, employment_type, responsibilities, coordination) ON true
JOIN M_DEPARTMENT d ON d.company_id = c.id AND d.code = u.dept_code
JOIN M_ROLE r ON r.code = u.role_code
WHERE c.code = 'PREMIER_NUTS'
ON CONFLICT (username) DO NOTHING;

-- Gán quản lý trực tiếp theo sơ đồ báo cáo
UPDATE T_USER
SET manager_id = (SELECT id FROM T_USER WHERE username = 'minh.dao' LIMIT 1)
WHERE username IN ('minh.nguyen', 'phuc.tran', 'thinh.vuong', 'huy.do', 'thiem.vu', 'duc.nguyen')
AND manager_id IS NULL;

UPDATE T_USER
SET manager_id = (SELECT id FROM T_USER WHERE username = 'phuc.tran' LIMIT 1)
WHERE username = 'dang.tran'
AND manager_id IS NULL;

-- 7. Seed T_USER_PERMISSION (Kế thừa trực tiếp permissions từ template Role + quyền đặc thù)
INSERT INTO T_USER_PERMISSION (user_id, permission_id)
SELECT u.id, rp.permission_id
FROM T_USER u
JOIN T_ROLE_PERMISSION rp ON rp.role_id = u.role_id
WHERE NOT EXISTS (
    SELECT 1 FROM T_USER_PERMISSION up WHERE up.user_id = u.id AND up.permission_id = rp.permission_id
);

INSERT INTO T_USER_PERMISSION (user_id, permission_id)
SELECT u.id, p.id
FROM T_USER u
JOIN M_PERMISSION p ON p.code = 'PROCUREMENT_MANAGE'
WHERE u.username = 'huy.do'
AND NOT EXISTS (
    SELECT 1 FROM T_USER_PERMISSION up WHERE up.user_id = u.id AND up.permission_id = p.id
);

-- 8. Seed M_COMPANY_RESOURCE (Liên kết công việc các phòng ban & Kênh chính thức)
INSERT INTO M_COMPANY_RESOURCE (company_id, department_id, category, code, name, description, owner_name, url, note, display_order, status)
SELECT c.id, d.id, res.category, res.code, res.name, res.description, res.owner_name, res.url, res.note, res.display_order, 'ACTIVE'
FROM M_COMPANY c
CROSS JOIN (
    VALUES
        ('MARKETING', 'WORKSPACE', 'DRIVE_DESIGN', 'Thư mục Thiết kế', 'Thư mục file thiết kế: banner, nhãn, ảnh sản phẩm', 'Trần Hữu Khánh Đăng', 'https://drive.google.com/drive/folders/1Uddy1tRlmyV2XG3KJDQv5Tg0rN5x5WpS', 'Google Drive', 1),
        ('MARKETING', 'WORKSPACE', 'MARKETING_PLAN', 'Kế hoạch Marketing', 'File kế hoạch & theo dõi công việc Marketing', 'Trần Hoàng Phúc', 'https://docs.google.com/spreadsheets/d/1w4cspAu2QCT_Rjn7ncbhvdE92DY7T9doGv5ZFQd4Ors/edit?gid=1730000002#gid=1730000002', 'Google Sheets', 2),
        ('MARKETING', 'WORKSPACE', 'STUDIO_LAYOUT', 'Layout Studio Livestream', 'Mặt bằng, khung hình, phối cảnh studio livestream', 'Trần Hoàng Phúc', 'https://claude.ai/artifact/NVp7hKemaxmKuqZM3QbxAd', 'Layout tham khảo', 3),
        ('MARKETING', 'WORKSPACE', 'CHIA_CAMPAIGN', 'Kế hoạch Campaign Hạt Chia', 'Timeline và theo dõi chiến dịch Hạt Chia', 'Trần Hoàng Phúc · Khánh Đăng', 'https://docs.google.com/spreadsheets/d/1PEOvcfBHKdA0KwWSnuQg4O6Nibs09L7656TVJ6LpMnw/edit?gid=0#gid=0', 'Google Sheets', 4),
        ('MARKETING', 'WORKSPACE', 'GIFT_PACKAGING_SPEC', 'Quy cách Bao bì Quà tặng', 'Tài liệu kích thước hộp và túi quà tặng', 'Trần Hữu Khánh Đăng', 'https://docs.google.com/document/d/1A5OUvlDhHs1mXDlCLsoqRT4AXqBa0bCjikhMGWcGdIA/edit?tab=t.0', 'Google Docs', 5),
        ('MARKETING', 'CHANNEL', 'CHANNEL_SHOPEE', 'Gian hàng Shopee Official', 'Kênh bán hàng thương mại điện tử Shopee Premier Nuts', 'Vương Quốc Thịnh', 'https://vn.shp.ee/w2tFaqc9', 'Đăng nhập bằng Email công ty', 10),
        ('MARKETING', 'CHANNEL', 'CHANNEL_TIKTOK', 'Kênh TikTok @premiernutsvn', 'Kênh truyền thông & TikTok Shop Premier Nuts Vietnam', 'Đỗ Hoàng Huy · Hoàng Phúc', 'https://www.tiktok.com/@premiernutsvn', 'Xác thực OTP qua TikTok Shop', 11),
        ('TECHNOLOGY', 'CHANNEL', 'CHANNEL_WEBSITE', 'Website Chính Thức', 'Trang thông tin & giới thiệu sản phẩm Premier Nuts', 'Nguyễn Đình Đức', 'https://premiernuts.vn', 'Quản trị bởi Technology / IT', 12)
) AS res(dept_code, category, code, name, description, owner_name, url, note, display_order)
LEFT JOIN M_DEPARTMENT d ON d.company_id = c.id AND d.code = res.dept_code
WHERE c.code = 'PREMIER_NUTS'
ON CONFLICT (code) DO NOTHING;

-- 9. Seed M_BANK (Danh mục ngân hàng phổ biến tại Việt Nam)
INSERT INTO M_BANK (code, name, short_name, bin, status)
VALUES
    ('VCB', 'Ngân hàng TMCP Ngoại thương Việt Nam', 'Vietcombank', '970436', 'ACTIVE'),
    ('MB', 'Ngân hàng TMCP Quân đội', 'MBBank', '970422', 'ACTIVE'),
    ('TCB', 'Ngân hàng TMCP Kỹ thương Việt Nam', 'Techcombank', '970407', 'ACTIVE'),
    ('BIDV', 'Ngân hàng TMCP Đầu tư và Phát triển Việt Nam', 'BIDV', '970418', 'ACTIVE'),
    ('CTG', 'Ngân hàng TMCP Công thương Việt Nam', 'VietinBank', '970415', 'ACTIVE'),
    ('ACB', 'Ngân hàng TMCP Á Châu', 'ACB', '970416', 'ACTIVE'),
    ('VPB', 'Ngân hàng TMCP Việt Nam Thịnh Vượng', 'VPBank', '970432', 'ACTIVE'),
    ('VBA', 'Ngân hàng Nông nghiệp và Phát triển Nông thôn Việt Nam', 'Agribank', '970405', 'ACTIVE'),
    ('TPB', 'Ngân hàng TMCP Tiên Phong', 'TPBank', '970423', 'ACTIVE'),
    ('STB', 'Ngân hàng TMCP Sài Gòn Thương Tín', 'Sacombank', '970403', 'ACTIVE')
ON CONFLICT (code) DO NOTHING;

-- 10. Seed M_ECOM_SKU_MAPPING (Bảng ánh xạ SKU chuẩn TikTok Shop Premier Nuts)
INSERT INTO M_ECOM_SKU_MAPPING (company_id, channel, seller_sku, canonical_code, canonical_name, unit, note, status)
SELECT c.id, 'TIKTOK_SHOP', m.seller_sku, m.canonical_code, m.canonical_name, m.unit, m.note, 'ACTIVE'
FROM M_COMPANY c
CROSS JOIN (
    VALUES
        ('HC250', 'HC250', 'Hạt chia Premier Nuts 250g', 'Gói', 'Mã cũ trên TikTok Shop'),
        ('CHIA250', 'HC250', 'Hạt chia Premier Nuts 250g', 'Gói', 'Mã mới trên TikTok Shop'),
        ('HC500', 'HC500', 'Hạt chia Premier Nuts 500g', 'Gói', 'Mã cũ trên TikTok Shop'),
        ('CHIA500', 'HC500', 'Hạt chia Premier Nuts 500g', 'Gói', 'Mã mới trên TikTok Shop'),
        ('GRA100', 'GRA100', 'Granola truyền thống 100g', 'Gói', 'Granola Vị Truyền Thống 100g'),
        ('GRA250', 'GRA250', 'Granola truyền thống 250g', 'Gói', 'Granola Vị Truyền Thống 250g'),
        ('GRA500', 'GRA500', 'Granola truyền thống 500g', 'Gói', 'Granola Vị Truyền Thống 500g'),
        ('YEN100', 'YEN100', 'Yến mạch cán dẹt Úc 100g', 'Gói', 'Yến Mạch Cán Dẹt Úc 100g'),
        ('YEN250', 'YEN250', 'Yến mạch cán dẹt Úc 250g', 'Gói', 'Yến Mạch Cán Dẹt Úc 250g'),
        ('YEN500', 'YEN500', 'Yến mạch cán dẹt Úc 500g', 'Gói', 'Yến Mạch Cán Dẹt Úc 500g')
) AS m(seller_sku, canonical_code, canonical_name, unit, note)
WHERE c.code = 'PREMIER_NUTS'
ON CONFLICT (company_id, channel, seller_sku) DO NOTHING;
