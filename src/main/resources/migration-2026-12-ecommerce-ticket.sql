-- ==============================================================================
-- PREMIER NUTS ERP - MIGRATION 2026-12: E-COMMERCE RECONCILIATION & TICKET/TASK
-- Safe & Idempotent Migration (CREATE TABLE IF NOT EXISTS / ON CONFLICT DO NOTHING)
-- Database: premiernutserp (PostgreSQL 18, UTF-8)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. E-COMMERCE TABLES (pn-ecommerce :9004)
-- ------------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS M_ECOM_SKU_MAPPING (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    channel VARCHAR(30) NOT NULL DEFAULT 'TIKTOK_SHOP',   -- TIKTOK_SHOP, SHOPEE
    seller_sku VARCHAR(100) NOT NULL,                      -- HC250, CHIA250, GRA100...
    canonical_code VARCHAR(50) NOT NULL,                   -- HC250, HC500, GRA100...
    canonical_name VARCHAR(255) NOT NULL,                  -- Hạt chia Premier Nuts 250g
    unit VARCHAR(30) NOT NULL DEFAULT 'Gói',
    default_vat_rate NUMERIC(5, 4),
    note VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (company_id, channel, seller_sku)
);

CREATE TABLE IF NOT EXISTS T_ECOM_IMPORT_BATCH (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    channel VARCHAR(30) NOT NULL DEFAULT 'TIKTOK_SHOP',
    file_type VARCHAR(30) NOT NULL,                        -- ORDER_SKU_LIST, INCOME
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

CREATE TABLE IF NOT EXISTS T_ECOM_ORDER (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    channel VARCHAR(30) NOT NULL DEFAULT 'TIKTOK_SHOP',
    order_id VARCHAR(64) NOT NULL,

    -- Thông tin từ file Đơn hàng (OrderSKUList)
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

    -- Tổng hợp tiền ở cấp đơn hàng (VND)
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

    -- Thông tin từ file Thu nhập (Income)
    has_income BOOLEAN NOT NULL DEFAULT FALSE,
    settled_at DATE,
    income_total_revenue NUMERIC(18, 2) NOT NULL DEFAULT 0,
    income_refund_after_discount NUMERIC(18, 2) NOT NULL DEFAULT 0,
    net_platform_fee NUMERIC(18, 2),                       -- Đảo dấu (-Tổng phí)
    settlement_amount NUMERIC(18, 2),                      -- Tổng số tiền quyết toán
    fees_detail_json TEXT,                                 -- JSON chi tiết từng loại phí
    income_source_row INT,
    income_batch_id BIGINT,

    -- Trạng thái đối chiếu tự động
    reconcile_status VARCHAR(40) NOT NULL DEFAULT 'DELIVERED_NO_INCOME',
    -- SETTLED, DELIVERED_NO_INCOME, CANCELLED_REFUNDED, CANCELLED_NO_INCOME, IN_TRANSIT
    price_diff NUMERIC(18, 2) NOT NULL DEFAULT 0,
    settlement_diff NUMERIC(18, 2),
    has_discrepancy BOOLEAN NOT NULL DEFAULT FALSE,

    -- Thông tin Kế toán lập hóa đơn (BẢO TOÀN 100% KHI RE-IMPORT)
    buyer_invoice_name VARCHAR(200),
    buyer_invoice_address VARCHAR(350),
    buyer_tax_code VARCHAR(50),
    buyer_verified BOOLEAN NOT NULL DEFAULT FALSE,
    tax_basis VARCHAR(30),                                 -- VAT_INCLUDED, VAT_EXCLUDED, NO_VAT
    vat_rate NUMERIC(5, 4),                                -- 0.0000, 0.0500, 0.0800, 0.1000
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

CREATE TABLE IF NOT EXISTS T_ECOM_ORDER_ITEM (
    id BIGSERIAL PRIMARY KEY,
    order_record_id BIGINT NOT NULL,                       -- Khóa ngoại logic tới T_ECOM_ORDER.id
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

CREATE TABLE IF NOT EXISTS T_ECOM_WITHDRAWAL (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    channel VARCHAR(30) NOT NULL DEFAULT 'TIKTOK_SHOP',
    tx_type VARCHAR(40) NOT NULL,                          -- Earnings, Withdrawal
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
-- 2. TASK, FILE STORAGE & NOTIFICATION TABLES (pn-ticket :9003 - Phương án A)
-- ------------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS T_TASK (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    code VARCHAR(30) NOT NULL UNIQUE,                      -- PN-0001
    title VARCHAR(255) NOT NULL,
    description TEXT,
    priority VARCHAR(20) NOT NULL DEFAULT 'MEDIUM',        -- LOW, MEDIUM, HIGH, URGENT
    task_status VARCHAR(30) NOT NULL DEFAULT 'TODO',
    -- TODO, IN_PROGRESS, IN_REVIEW, CHANGES_REQUESTED, DONE, CANCELLED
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

CREATE TABLE IF NOT EXISTS T_TASK_SUBMISSION (
    id BIGSERIAL PRIMARY KEY,
    task_id BIGINT NOT NULL,
    version_no INT NOT NULL DEFAULT 1,
    submitted_by BIGINT NOT NULL,
    note TEXT,
    external_links_json TEXT,                              -- JSON array [{label, url}]
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS T_FILE_OBJECT (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    owner_type VARCHAR(40) NOT NULL,                       -- TASK, TASK_SUBMISSION, CONTRACT, ECOM_IMPORT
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

CREATE TABLE IF NOT EXISTS T_TASK_COMMENT (
    id BIGSERIAL PRIMARY KEY,
    task_id BIGINT NOT NULL,
    author_id BIGINT NOT NULL,
    comment_type VARCHAR(30) NOT NULL DEFAULT 'COMMENT',   -- COMMENT, STATUS_CHANGE, REVIEW_APPROVED, REVIEW_REJECTED
    content TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS T_NOTIFICATION (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL DEFAULT 1,
    module VARCHAR(30) NOT NULL DEFAULT 'TICKET',          -- TICKET, HRM, ECOMMERCE
    recipient_id BIGINT NOT NULL,
    actor_id BIGINT,
    actor_name VARCHAR(120),
    type VARCHAR(40) NOT NULL,
    -- TASK_ASSIGNED, TASK_SUBMITTED, TASK_APPROVED, TASK_CHANGES_REQUESTED, TASK_COMMENTED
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

-- ------------------------------------------------------------------------------
-- 3. SEED PBAC PERMISSIONS FOR TASK MODULE
-- ------------------------------------------------------------------------------

INSERT INTO M_PERMISSION (code, name, module, description, status)
VALUES
    ('TASK_VIEW', 'Xem công việc & thông báo', 'TICKET', 'Xem danh sách công việc được giao, cập nhật tiến độ và nộp kết quả', 'ACTIVE'),
    ('TASK_CREATE', 'Tạo & giao công việc mới', 'TICKET', 'Khởi tạo task, phân công người thực hiện và duyệt kết quả đã nộp', 'ACTIVE'),
    ('TASK_MANAGE', 'Quản lý toàn bộ công việc công ty', 'TICKET', 'Theo dõi, điều phối và chỉnh sửa công việc của tất cả phòng ban', 'ACTIVE')
ON CONFLICT (code) DO NOTHING;

-- Gán quyền mẫu theo vai trò
INSERT INTO T_ROLE_PERMISSION (role_id, permission_id)
SELECT r.id, p.id
FROM (
    VALUES
        ('ROLE_ADMIN', 'TASK_VIEW'),
        ('ROLE_ADMIN', 'TASK_CREATE'),
        ('ROLE_ADMIN', 'TASK_MANAGE'),
        ('ROLE_DIRECTOR', 'TASK_VIEW'),
        ('ROLE_DIRECTOR', 'TASK_CREATE'),
        ('ROLE_DIRECTOR', 'TASK_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'TASK_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'TASK_CREATE'),
        ('ROLE_BRANCH_MANAGER', 'TASK_MANAGE'),
        ('ROLE_MARKETING_MANAGER', 'TASK_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'TASK_CREATE'),
        ('ROLE_MARKETING_MANAGER', 'TASK_MANAGE'),
        ('ROLE_KE_TOAN', 'TASK_VIEW'),
        ('ROLE_KE_TOAN', 'TASK_CREATE'),
        ('ROLE_KE_TOAN', 'ECOMMERCE_VIEW'),
        ('ROLE_KE_TOAN', 'ECOMMERCE_MANAGE'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'TASK_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'TASK_CREATE'),
        ('ROLE_MEDIA_EXECUTIVE', 'TASK_VIEW'),
        ('ROLE_QC_FULFILLMENT', 'TASK_VIEW'),
        ('ROLE_IT_DEVELOPER', 'TASK_VIEW'),
        ('ROLE_IT_DEVELOPER', 'TASK_CREATE')
) AS rp(role_code, perm_code)
JOIN M_ROLE r ON r.code = rp.role_code
JOIN M_PERMISSION p ON p.code = rp.perm_code
WHERE NOT EXISTS (
    SELECT 1 FROM T_ROLE_PERMISSION existing
    WHERE existing.role_id = r.id AND existing.permission_id = p.id
);

-- Đồng bộ quyền mới cho tất cả user hiện có dựa trên role_id của họ
INSERT INTO T_USER_PERMISSION (user_id, permission_id)
SELECT u.id, rp.permission_id
FROM T_USER u
JOIN T_ROLE_PERMISSION rp ON rp.role_id = u.role_id
JOIN M_PERMISSION p ON p.id = rp.permission_id
WHERE p.code IN ('TASK_VIEW', 'TASK_CREATE', 'TASK_MANAGE', 'ECOMMERCE_VIEW', 'ECOMMERCE_MANAGE')
AND NOT EXISTS (
    SELECT 1 FROM T_USER_PERMISSION up
    WHERE up.user_id = u.id AND up.permission_id = rp.permission_id
);

-- ------------------------------------------------------------------------------
-- 4. SEED SKU MAPPINGS THỰC TẾ CỦA PREMIER NUTS TRÊN TIKTOK SHOP
-- ------------------------------------------------------------------------------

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
