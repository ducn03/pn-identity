-- ==============================================================================
-- PREMIER NUTS ERP - SAFE IDEMPOTENT MIGRATION (HR & COMPANY OVERVIEW SYNC)
-- Nguồn dữ liệu: File Excel Sơ Đồ Nhân Sự & Department/Responsibility (30/11/2026)
-- Quy tắc: Không DROP, không DELETE cứng dữ liệu hiện có (chỉ ALTER / UPSERT / Soft-Inactive)
-- ==============================================================================

-- 1. Bổ sung cột Company Overview (Sứ mệnh, Tầm nhìn, Giá trị cốt lõi, Slogan, Chi nhánh) vào M_COMPANY
ALTER TABLE M_COMPANY ADD COLUMN IF NOT EXISTS slogan VARCHAR(255);
ALTER TABLE M_COMPANY ADD COLUMN IF NOT EXISTS branch_name VARCHAR(100);
ALTER TABLE M_COMPANY ADD COLUMN IF NOT EXISTS description TEXT;
ALTER TABLE M_COMPANY ADD COLUMN IF NOT EXISTS vision TEXT;
ALTER TABLE M_COMPANY ADD COLUMN IF NOT EXISTS mission TEXT;
ALTER TABLE M_COMPANY ADD COLUMN IF NOT EXISTS core_values TEXT;

-- Cập nhật thông tin Company Overview từ sheet SỨ MỆNH & SƠ ĐỒ NHÂN SỰ
UPDATE M_COMPANY
SET
    slogan = 'Hạt cho người trẻ hiện đại',
    branch_name = 'Chi nhánh TP. Hồ Chí Minh',
    description = E'Premier Nuts ra đời bắt nguồn từ một lý do đơn giản: sống khỏe không cần phải khó đến vậy. Không bắt bạn đổi cả lối sống, không ép kiêng khem khắt khe — chỉ cần thêm một chút hạt dinh dưỡng vào ngày của bạn là đủ để bắt đầu.\n\nCái tên "Premier" nói lên tiêu chuẩn tụi mình theo đuổi: hạt ngon, chất lượng hàng đầu. Từ hạt chia, hạnh nhân, óc chó đến hạt điều, hạt bí... Premier Nuts muốn là người bạn đồng hành cho mọi loại hạt dinh dưỡng trong cuộc sống của bạn.',
    vision = 'Khi người trẻ Việt Nam nghĩ đến hạt dinh dưỡng cho một lối sống khỏe mạnh, tiện lợi - Premier Nuts muốn là cái tên đầu tiên hiện lên trong đầu.',
    mission = 'Tụi mình muốn biến việc chăm sóc sức khỏe từ một áp lực thành một thói quen nhẹ tênh, bắt đầu từ những loại hạt dinh dưỡng quen thuộc mỗi ngày, dành cho những người trẻ bận rộn nhưng vẫn muốn sống tử tế với bản thân.',
    core_values = E'• Tiện lợi thông minh – mọi sản phẩm và trải nghiệm đều hướng đến việc giúp bạn sống khỏe mà không cần thay đổi cả nhịp sống của mình.\n• Chân thật & minh bạch – nguồn gốc rõ ràng, công dụng được truyền tải đúng mức, không cường điệu.\n• Cân bằng, không cực đoan – cổ vũ lối sống khỏe nhẹ nhàng, không áp đặt chế độ kiêng khem khắt khe.\n• Đồng hành cùng người trẻ – Premier Nuts luôn ở bên bạn như một người bạn đồng hành thấu hiểu.',
    updated_at = CURRENT_TIMESTAMP
WHERE code = 'PREMIER_NUTS';

-- 2. Bổ sung cột thông tin chức danh & sơ đồ báo cáo cho T_USER
ALTER TABLE T_USER ADD COLUMN IF NOT EXISTS job_title VARCHAR(150);
ALTER TABLE T_USER ADD COLUMN IF NOT EXISTS team_name VARCHAR(100);
ALTER TABLE T_USER ADD COLUMN IF NOT EXISTS employment_type VARCHAR(30) DEFAULT 'FULL_TIME';
ALTER TABLE T_USER ADD COLUMN IF NOT EXISTS manager_id BIGINT;
ALTER TABLE T_USER ADD COLUMN IF NOT EXISTS responsibilities TEXT;
ALTER TABLE T_USER ADD COLUMN IF NOT EXISTS coordination VARCHAR(255);

-- 3. Tạo bảng M_COMPANY_RESOURCE (Liên kết công việc các phòng ban & Kênh chính thức)
CREATE TABLE IF NOT EXISTS M_COMPANY_RESOURCE (
    id BIGSERIAL PRIMARY KEY,
    company_id BIGINT NOT NULL,
    department_id BIGINT,
    category VARCHAR(30) NOT NULL DEFAULT 'WORKSPACE', -- WORKSPACE, CHANNEL
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    description VARCHAR(255),
    owner_name VARCHAR(150),
    url VARCHAR(500),
    note VARCHAR(255),
    display_order INT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 4. Cập nhật M_DEPARTMENT theo cơ cấu 5 phòng ban thực tế Chi nhánh HCM
UPDATE M_DEPARTMENT
SET name = 'Ban Giám Đốc (Management)',
    description = 'Định hướng chiến lược, mục tiêu kinh doanh, duyệt kế hoạch, ngân sách và quản lý nhân sự các phòng ban',
    status = 'ACTIVE',
    updated_at = CURRENT_TIMESTAMP
WHERE code = 'BGD';

UPDATE M_DEPARTMENT
SET name = 'Kế Toán & Hành Chính',
    description = 'Hạch toán, hóa đơn, chứng từ, đối chiếu thu chi với ngân sách đã duyệt, hồ sơ nhân sự và hợp đồng',
    status = 'ACTIVE',
    updated_at = CURRENT_TIMESTAMP
WHERE code = 'KETOAN';

-- Chuyển trạng thái INACTIVE cho các phòng ban nhà máy mẫu cũ chưa sử dụng tại chi nhánh HCM
UPDATE M_DEPARTMENT
SET status = 'INACTIVE',
    updated_at = CURRENT_TIMESTAMP
WHERE code IN ('KHO', 'SANXUAT', 'QC');

-- Thêm 3 phòng ban thực tế còn thiếu: MARKETING, OPERATIONS, TECHNOLOGY
INSERT INTO M_DEPARTMENT (company_id, code, name, description, status)
SELECT c.id, dept.code, dept.name, dept.description, 'ACTIVE'
FROM M_COMPANY c
CROSS JOIN (
    VALUES
        ('MARKETING', 'Marketing (Social Media, Thiết Kế & E-commerce)', 'Xây dựng kênh nội dung Social Media, quản lý thiết kế thương hiệu, vận hành sàn Shopee & TikTok Shop và thu mua'),
        ('OPERATIONS', 'Vận Hành (Operations - QC & Fulfillment)', 'Kiểm soát chất lượng hàng hóa nhận từ NCC (QC), quản lý kho, đóng gói đơn hàng theo quy cách và giao ĐVVC'),
        ('TECHNOLOGY', 'Công Nghệ Thông Tin (Technology / IT)', 'Phát triển & quản trị Website, hệ thống ERP, tên miền, hosting, email công ty, hỗ trợ kỹ thuật và bảo mật tài khoản')
) AS dept(code, name, description)
WHERE c.code = 'PREMIER_NUTS'
AND NOT EXISTS (
    SELECT 1 FROM M_DEPARTMENT d WHERE d.company_id = c.id AND d.code = dept.code
);

-- 5. Cập nhật M_PERMISSION: sửa dấu tiếng Việt cho HRM và bổ sung MARKETING, ECOMMERCE, PROCUREMENT
UPDATE M_PERMISSION
SET name = 'Xem hồ sơ nhân sự & hợp đồng',
    description = 'Tra cứu hồ sơ tài chính, hợp đồng lao động và ứng viên',
    updated_at = CURRENT_TIMESTAMP
WHERE code = 'HRM_VIEW';

UPDATE M_PERMISSION
SET name = 'Quản lý nhân sự & tuyển dụng',
    description = 'Cập nhật tài chính, hợp đồng lao động và chuyển đổi ứng viên',
    updated_at = CURRENT_TIMESTAMP
WHERE code = 'HRM_MANAGE';

INSERT INTO M_PERMISSION (code, name, module, description, status)
VALUES
    ('MARKETING_VIEW', 'Xem kế hoạch & nội dung Marketing', 'MARKETING', 'Tra cứu lịch đăng bài, tài nguyên thiết kế và chiến dịch Marketing', 'ACTIVE'),
    ('MARKETING_MANAGE', 'Quản lý nội dung & thiết kế Marketing', 'MARKETING', 'Lên lịch đăng, duyệt kịch bản, quản lý thiết kế và chiến dịch thương hiệu', 'ACTIVE'),
    ('ECOMMERCE_VIEW', 'Xem vận hành sàn Thương mại điện tử', 'ECOMMERCE', 'Tra cứu sản phẩm, tồn kho, đơn hàng và số liệu bán hàng Shopee/TikTok Shop', 'ACTIVE'),
    ('ECOMMERCE_MANAGE', 'Quản lý vận hành sàn TMĐT', 'ECOMMERCE', 'Vận hành sản phẩm, giá, tồn kho, khuyến mãi và đơn hàng Shopee/TikTok Shop', 'ACTIVE'),
    ('PROCUREMENT_VIEW', 'Xem hồ sơ thu mua & nhà cung cấp', 'PROCUREMENT', 'Tra cứu báo giá, đề xuất mua hàng và danh sách nhà cung cấp', 'ACTIVE'),
    ('PROCUREMENT_MANAGE', 'Quản lý thu mua & làm việc NCC', 'PROCUREMENT', 'Tạo đề xuất mua hàng, đặt PO, làm việc NCC nguyên liệu, bao bì và xử lý hàng lỗi', 'ACTIVE')
ON CONFLICT (code) DO NOTHING;

-- 6. Cập nhật M_ROLE: chuẩn hóa cấp bậc level và thêm các vai trò thực tế
UPDATE M_ROLE SET level = 2, updated_at = CURRENT_TIMESTAMP WHERE code = 'ROLE_DIRECTOR';
UPDATE M_ROLE
SET name = 'Quản Lý Chi Nhánh (Branch Manager)',
    description = 'Định hướng chiến lược, duyệt kế hoạch, ngân sách, theo dõi KPI và điều phối các phòng ban chi nhánh',
    level = 3,
    status = 'ACTIVE',
    updated_at = CURRENT_TIMESTAMP
WHERE code = 'ROLE_BRANCH_MANAGER';

UPDATE M_ROLE
SET name = 'Kế Toán & Hành Chính',
    description = 'Hạch toán, hóa đơn, chứng từ, đối chiếu thu chi, quản lý hồ sơ nhân sự và hợp đồng lao động',
    level = 5,
    status = 'ACTIVE',
    updated_at = CURRENT_TIMESTAMP
WHERE code = 'ROLE_KE_TOAN';

UPDATE M_ROLE
SET status = 'INACTIVE',
    updated_at = CURRENT_TIMESTAMP
WHERE code IN ('ROLE_KHO', 'ROLE_SAN_XUAT', 'ROLE_QC');

INSERT INTO M_ROLE (code, name, description, level, status)
VALUES
    ('ROLE_MARKETING_MANAGER', 'Quản Lý Social Media & Thiết Kế', 'Xây kênh content, duyệt kịch bản, quản lý toàn bộ thiết kế thương hiệu và điều phối team Media', 4, 'ACTIVE'),
    ('ROLE_MEDIA_EXECUTIVE', 'Chuyên Viên Media & Thiết Kế', 'Sản xuất kịch bản, quay dựng video TikTok/Instagram, thiết kế và soạn bài đăng Social Media', 5, 'ACTIVE'),
    ('ROLE_ECOMMERCE_EXECUTIVE', 'Chuyên Viên Thương Mại Điện Tử', 'Vận hành độc lập sàn Shopee/TikTok Shop: sản phẩm, giá, tồn kho, khuyến mãi, đơn hàng và báo cáo', 5, 'ACTIVE'),
    ('ROLE_QC_FULFILLMENT', 'Nhân Viên QC & Fulfillment', 'Kiểm soát chất lượng hàng hóa từ NCC, quản lý tồn kho, đóng gói theo quy cách và giao ĐVVC', 5, 'ACTIVE'),
    ('ROLE_IT_DEVELOPER', 'Kỹ Sư CNTT & Web', 'Phát triển website, quản trị hạ tầng số, tên miền, hosting, email công ty và hỗ trợ kỹ thuật', 5, 'ACTIVE')
ON CONFLICT (code) DO UPDATE
SET name = EXCLUDED.name,
    description = EXCLUDED.description,
    level = EXCLUDED.level,
    status = 'ACTIVE',
    updated_at = CURRENT_TIMESTAMP;

-- 7. Cập nhật T_ROLE_PERMISSION cho các vai trò chuẩn
INSERT INTO T_ROLE_PERMISSION (role_id, permission_id)
SELECT r.id, p.id
FROM (
    VALUES
        -- ROLE_ADMIN: Toàn bộ quyền mới bổ sung
        ('ROLE_ADMIN', 'HRM_VIEW'),
        ('ROLE_ADMIN', 'HRM_MANAGE'),
        ('ROLE_ADMIN', 'MARKETING_VIEW'),
        ('ROLE_ADMIN', 'MARKETING_MANAGE'),
        ('ROLE_ADMIN', 'ECOMMERCE_VIEW'),
        ('ROLE_ADMIN', 'ECOMMERCE_MANAGE'),
        ('ROLE_ADMIN', 'PROCUREMENT_VIEW'),
        ('ROLE_ADMIN', 'PROCUREMENT_MANAGE'),

        -- ROLE_DIRECTOR
        ('ROLE_DIRECTOR', 'MARKETING_VIEW'),
        ('ROLE_DIRECTOR', 'MARKETING_MANAGE'),
        ('ROLE_DIRECTOR', 'ECOMMERCE_VIEW'),
        ('ROLE_DIRECTOR', 'ECOMMERCE_MANAGE'),
        ('ROLE_DIRECTOR', 'PROCUREMENT_VIEW'),
        ('ROLE_DIRECTOR', 'PROCUREMENT_MANAGE'),
        ('ROLE_DIRECTOR', 'HRM_MANAGE'),

        -- ROLE_BRANCH_MANAGER (Đào Đức Minh)
        ('ROLE_BRANCH_MANAGER', 'DASHBOARD_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'DIRECTOR_APPROVE'),
        ('ROLE_BRANCH_MANAGER', 'COMPANY_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'COMPANY_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'HRM_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'HRM_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'FINANCE_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'QC_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'MARKETING_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'MARKETING_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'ECOMMERCE_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'ECOMMERCE_MANAGE'),
        ('ROLE_BRANCH_MANAGER', 'PROCUREMENT_VIEW'),
        ('ROLE_BRANCH_MANAGER', 'PROCUREMENT_MANAGE'),

        -- ROLE_KE_TOAN (Nguyễn Anh Minh - kiêm Hành chính & Hồ sơ nhân sự)
        ('ROLE_KE_TOAN', 'DASHBOARD_VIEW'),
        ('ROLE_KE_TOAN', 'COMPANY_VIEW'),
        ('ROLE_KE_TOAN', 'HRM_VIEW'),
        ('ROLE_KE_TOAN', 'HRM_MANAGE'),
        ('ROLE_KE_TOAN', 'PROCUREMENT_VIEW'),

        -- ROLE_MARKETING_MANAGER (Trần Hoàng Phúc)
        ('ROLE_MARKETING_MANAGER', 'DASHBOARD_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'COMPANY_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'USER_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'REPORT_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'MARKETING_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'MARKETING_MANAGE'),
        ('ROLE_MARKETING_MANAGER', 'ECOMMERCE_VIEW'),
        ('ROLE_MARKETING_MANAGER', 'PROCUREMENT_VIEW'),

        -- ROLE_MEDIA_EXECUTIVE (Trần Hữu Khánh Đăng)
        ('ROLE_MEDIA_EXECUTIVE', 'COMPANY_VIEW'),
        ('ROLE_MEDIA_EXECUTIVE', 'MARKETING_VIEW'),
        ('ROLE_MEDIA_EXECUTIVE', 'MARKETING_MANAGE'),

        -- ROLE_ECOMMERCE_EXECUTIVE (Vương Quốc Thịnh, Đỗ Hoàng Huy)
        ('ROLE_ECOMMERCE_EXECUTIVE', 'COMPANY_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'ECOMMERCE_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'ECOMMERCE_MANAGE'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'INVENTORY_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'MARKETING_VIEW'),
        ('ROLE_ECOMMERCE_EXECUTIVE', 'PROCUREMENT_VIEW'),

        -- ROLE_QC_FULFILLMENT (Vũ Văn Thiêm)
        ('ROLE_QC_FULFILLMENT', 'COMPANY_VIEW'),
        ('ROLE_QC_FULFILLMENT', 'QC_VIEW'),
        ('ROLE_QC_FULFILLMENT', 'QC_INSPECT'),
        ('ROLE_QC_FULFILLMENT', 'INVENTORY_VIEW'),
        ('ROLE_QC_FULFILLMENT', 'INVENTORY_IMPORT'),
        ('ROLE_QC_FULFILLMENT', 'INVENTORY_EXPORT'),
        ('ROLE_QC_FULFILLMENT', 'INVENTORY_AUDIT'),
        ('ROLE_QC_FULFILLMENT', 'ECOMMERCE_VIEW'),

        -- ROLE_IT_DEVELOPER
        ('ROLE_IT_DEVELOPER', 'COMPANY_VIEW'),
        ('ROLE_IT_DEVELOPER', 'DASHBOARD_VIEW'),
        ('ROLE_IT_DEVELOPER', 'HEALTH_VIEW'),
        ('ROLE_IT_DEVELOPER', 'LOG_VIEW'),
        ('ROLE_IT_DEVELOPER', 'USER_VIEW')
) AS mapping(role_code, perm_code)
JOIN M_ROLE r ON r.code = mapping.role_code
JOIN M_PERMISSION p ON p.code = mapping.perm_code
WHERE NOT EXISTS (
    SELECT 1 FROM T_ROLE_PERMISSION rp WHERE rp.role_id = r.id AND rp.permission_id = p.id
);

-- 8. Cập nhật tài khoản hệ thống & tạm ngừng các tài khoản mẫu cũ (không xóa cứng)
UPDATE T_USER
SET full_name = 'Quản Trị Hệ Thống',
    job_title = 'System Administrator',
    team_name = 'System',
    employment_type = 'SYSTEM',
    updated_at = CURRENT_TIMESTAMP
WHERE username = 'admin';

UPDATE T_USER
SET status = 'INACTIVE',
    updated_at = CURRENT_TIMESTAMP
WHERE username IN ('kho_truong', 'sanxuat_lead', 'branch_lead', 'director', 'ketoan_truong');

-- 9. Thêm / Cập nhật 8 nhân sự chính thức Premier Nuts (Chi nhánh HCM - 30/11/2026)
-- Mật khẩu mặc định cho tài khoản khởi tạo mới: admin123 (BCrypt)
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
    'FULL_TIME',
    u.responsibilities,
    u.coordination,
    'ACTIVE'
FROM M_COMPANY c
JOIN (
    VALUES
        (
            'minh.dao', 'BGD', 'ROLE_BRANCH_MANAGER',
            'Đào Đức Minh', 'ducminh.htdn@gmail.com', '0777086672',
            'Branch Manager', 'BOD',
            E'• Định hướng chiến lược, mục tiêu kinh doanh\n• Duyệt kế hoạch, ngân sách, khoản chi lớn\n• Theo dõi KPI, quản lý nhân sự các phòng ban',
            '—'
        ),
        (
            'minh.nguyen', 'KETOAN', 'ROLE_KE_TOAN',
            'Nguyễn Anh Minh', 'anhminhn820@gmail.com', '0949382374',
            'Accountant & Admin', 'BOD',
            E'• Hạch toán, hóa đơn, chứng từ\n• Đối chiếu thu – chi với ngân sách đã duyệt\n• Hồ sơ nhân sự, hợp đồng',
            'Báo cáo Đức Minh'
        ),
        (
            'phuc.tran', 'MARKETING', 'ROLE_MARKETING_MANAGER',
            'Trần Hoàng Phúc', 'hoangphuc16396@gmail.com', '0932324400',
            'Social Media & Design Manager', 'Social Media & Thiết kế',
            E'• Xây kênh content: bài post Facebook/Instagram, video clip TikTok/Instagram\n• Lên lịch đăng; duyệt kịch bản, caption, hình ảnh\n• Quản lý toàn bộ thiết kế của công ty (banner, nhãn, bao bì, ảnh sản phẩm)\n• Quản lý & giao việc cho Khánh Đăng',
            'Báo cáo Đức Minh; phối hợp Ecom (Quốc Thịnh, Hoàng Huy)'
        ),
        (
            'dang.tran', 'MARKETING', 'ROLE_MEDIA_EXECUTIVE',
            'Trần Hữu Khánh Đăng', 'khanhdange26@gmail.com', '0931357900',
            'Media Executive', 'Social Media & Thiết kế',
            E'• Kịch bản, quay dựng video clip TikTok/Instagram\n• Thiết kế & soạn bài đăng Facebook/Instagram theo lịch\n• Kiểm hình ảnh, thiết kế đúng quy định quảng cáo',
            'Báo cáo Hoàng Phúc; phối hợp Ecom'
        ),
        (
            'thinh.vuong', 'MARKETING', 'ROLE_ECOMMERCE_EXECUTIVE',
            'Vương Quốc Thịnh', 'vquocthinh0204@gmail.com', '0358538400',
            'E-commerce Executive · Shopee', 'E-commerce (Độc lập)',
            E'• Vận hành Shopee: sản phẩm, giá, tồn kho, đơn hàng\n• Chạy chương trình khuyến mãi sàn\n• Theo dõi số bán, báo cáo định kỳ; tự chịu trách nhiệm kết quả sàn',
            'Phối hợp Hoàng Phúc, Khánh Đăng (content, thiết kế); Văn Thiêm (đóng đơn)'
        ),
        (
            'huy.do', 'MARKETING', 'ROLE_ECOMMERCE_EXECUTIVE',
            'Đỗ Hoàng Huy', 'dohuy2204@gmail.com', '0976739433',
            'E-commerce Executive · TikTok Shop · kiêm Thu mua', 'E-commerce (Độc lập)',
            E'• Vận hành TikTok Shop: sản phẩm, giá, tồn kho, đơn hàng, khuyến mãi; tự chịu trách nhiệm kết quả sàn\n• Thu mua: NCC nguyên liệu, bao bì, giftbox, in ấn; xử lý hàng lỗi với NCC',
            'Phối hợp Hoàng Phúc, Khánh Đăng (content, thiết kế); Văn Thiêm (nhận hàng, đóng đơn)'
        ),
        (
            'thiem.vu', 'OPERATIONS', 'ROLE_QC_FULFILLMENT',
            'Vũ Văn Thiêm', 'vucompany2023@gmail.com', '0869397817',
            'QC & Fulfillment', 'QC & Giao hàng',
            E'• Kiểm chất lượng hàng nhận từ NCC\n• Đóng đơn theo quy cách, giao ĐVVC',
            'Quốc Thịnh, Hoàng Huy (đơn sàn, nhận hàng)'
        ),
        (
            'duc.nguyen', 'TECHNOLOGY', 'ROLE_ADMIN',
            'Nguyễn Đình Đức', 'dinhduclt03@gmail.com', '0937655080',
            'IT & Web Developer', 'IT',
            E'• Website; tên miền, hosting, email công ty\n• Hỗ trợ kỹ thuật, bảo mật tài khoản',
            'Hỗ trợ các phòng ban'
        )
) AS u(username, dept_code, role_code, full_name, email, phone, job_title, team_name, responsibilities, coordination) ON true
JOIN M_DEPARTMENT d ON d.company_id = c.id AND d.code = u.dept_code
JOIN M_ROLE r ON r.code = u.role_code
WHERE c.code = 'PREMIER_NUTS'
ON CONFLICT (username) DO UPDATE
SET
    department_id = EXCLUDED.department_id,
    role_id = EXCLUDED.role_id,
    full_name = EXCLUDED.full_name,
    email = EXCLUDED.email,
    phone = EXCLUDED.phone,
    job_title = EXCLUDED.job_title,
    team_name = EXCLUDED.team_name,
    employment_type = EXCLUDED.employment_type,
    responsibilities = EXCLUDED.responsibilities,
    coordination = EXCLUDED.coordination,
    status = 'ACTIVE',
    updated_at = CURRENT_TIMESTAMP;

-- 10. Thiết lập cây báo cáo quản lý trực tiếp (manager_id) theo SƠ ĐỒ NHÂN SỰ
UPDATE T_USER
SET manager_id = NULL
WHERE username = 'minh.dao';

UPDATE T_USER
SET manager_id = (SELECT id FROM T_USER WHERE username = 'minh.dao' LIMIT 1),
    updated_at = CURRENT_TIMESTAMP
WHERE username IN ('minh.nguyen', 'phuc.tran', 'thinh.vuong', 'huy.do', 'thiem.vu', 'duc.nguyen');

UPDATE T_USER
SET manager_id = (SELECT id FROM T_USER WHERE username = 'phuc.tran' LIMIT 1),
    updated_at = CURRENT_TIMESTAMP
WHERE username = 'dang.tran';

-- 11. Kế thừa permissions từ Role Template cho toàn bộ nhân sự ACTIVE
INSERT INTO T_USER_PERMISSION (user_id, permission_id)
SELECT u.id, rp.permission_id
FROM T_USER u
JOIN T_ROLE_PERMISSION rp ON rp.role_id = u.role_id
WHERE u.status = 'ACTIVE'
AND NOT EXISTS (
    SELECT 1 FROM T_USER_PERMISSION up WHERE up.user_id = u.id AND up.permission_id = rp.permission_id
);

-- Cấp thêm quyền trực tiếp PROCUREMENT_MANAGE cho Đỗ Hoàng Huy (kiêm Thu mua)
INSERT INTO T_USER_PERMISSION (user_id, permission_id)
SELECT u.id, p.id
FROM T_USER u
JOIN M_PERMISSION p ON p.code = 'PROCUREMENT_MANAGE'
WHERE u.username = 'huy.do'
AND NOT EXISTS (
    SELECT 1 FROM T_USER_PERMISSION up WHERE up.user_id = u.id AND up.permission_id = p.id
);

-- 12. Seed M_COMPANY_RESOURCE (Liên kết công việc các phòng ban & Kênh chính thức — KHÔNG lưu mật khẩu)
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
ON CONFLICT (code) DO UPDATE
SET
    department_id = EXCLUDED.department_id,
    category = EXCLUDED.category,
    name = EXCLUDED.name,
    description = EXCLUDED.description,
    owner_name = EXCLUDED.owner_name,
    url = EXCLUDED.url,
    note = EXCLUDED.note,
    display_order = EXCLUDED.display_order,
    status = 'ACTIVE',
    updated_at = CURRENT_TIMESTAMP;
