-- ============================================================
--  CoreStock Smart Inventory Management System
--  MySQL Database Schema | XAMPP 127.0.0.1:3306
-- ============================================================

CREATE DATABASE IF NOT EXISTS inventory_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE inventory_db;

CREATE TABLE IF NOT EXISTS companies (
    company_id INT          NOT NULL AUTO_INCREMENT,
    name       VARCHAR(150) NOT NULL UNIQUE,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (company_id)
);

CREATE TABLE IF NOT EXISTS users (
    user_id    INT          NOT NULL AUTO_INCREMENT,
    company_id INT,
    username   VARCHAR(50)  NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(150),
    role       ENUM('admin','staff') NOT NULL DEFAULT 'staff',
    is_active  TINYINT(1)   NOT NULL DEFAULT 1,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    CONSTRAINT fk_user_company FOREIGN KEY (company_id)
        REFERENCES companies (company_id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS categories (
    category_id INT          NOT NULL AUTO_INCREMENT,
    company_id  INT,
    name        VARCHAR(100) NOT NULL,
    description TEXT,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (category_id),
    CONSTRAINT fk_category_company FOREIGN KEY (company_id)
        REFERENCES companies (company_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id  INT          NOT NULL AUTO_INCREMENT,
    company_id   INT,
    name         VARCHAR(150) NOT NULL,
    contact_name VARCHAR(100),
    phone        VARCHAR(30),
    email        VARCHAR(150),
    address      TEXT,
    created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (supplier_id),
    CONSTRAINT fk_supplier_company FOREIGN KEY (company_id)
        REFERENCES companies (company_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS products (
    product_id          INT            NOT NULL AUTO_INCREMENT,
    company_id          INT,
    category_id         INT,
    supplier_id         INT,
    name                VARCHAR(150)   NOT NULL,
    description         TEXT,
    quantity            INT            NOT NULL DEFAULT 0,
    price               DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    low_stock_threshold INT            NOT NULL DEFAULT 10,
    created_at          DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (product_id),
    CONSTRAINT fk_product_company FOREIGN KEY (company_id)
        REFERENCES companies (company_id) ON DELETE CASCADE,
    CONSTRAINT fk_product_category FOREIGN KEY (category_id)
        REFERENCES categories (category_id) ON DELETE SET NULL,
    CONSTRAINT fk_product_supplier FOREIGN KEY (supplier_id)
        REFERENCES suppliers (supplier_id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS sales (
    sale_id      INT            NOT NULL AUTO_INCREMENT,
    company_id   INT,
    user_id      INT,
    product_id   INT,
    product_name VARCHAR(150),
    quantity_sold INT           NOT NULL DEFAULT 0,
    unit_price   DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    sale_date    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    notes        TEXT,
    PRIMARY KEY (sale_id),
    CONSTRAINT fk_sale_company FOREIGN KEY (company_id)
        REFERENCES companies (company_id) ON DELETE CASCADE,
    CONSTRAINT fk_sale_user FOREIGN KEY (user_id)
        REFERENCES users (user_id) ON DELETE SET NULL,
    CONSTRAINT fk_sale_product FOREIGN KEY (product_id)
        REFERENCES products (product_id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS inventory_logs (
    log_id          INT          NOT NULL AUTO_INCREMENT,
    product_id      INT          NOT NULL,
    user_id         INT,
    change_type     ENUM('add','remove','adjust','sale') NOT NULL,
    quantity_before INT          NOT NULL,
    quantity_change INT          NOT NULL,
    quantity_after  INT          NOT NULL,
    note            VARCHAR(255),
    logged_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (log_id),
    CONSTRAINT fk_log_product FOREIGN KEY (product_id)
        REFERENCES products (product_id) ON DELETE CASCADE,
    CONSTRAINT fk_log_user FOREIGN KEY (user_id)
        REFERENCES users (user_id) ON DELETE SET NULL
);

-- Migration support for existing databases
SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'email');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE users ADD COLUMN email VARCHAR(150) AFTER full_name', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'company_id');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE users ADD COLUMN company_id INT NULL AFTER user_id', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'categories' AND COLUMN_NAME = 'company_id');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE categories ADD COLUMN company_id INT NULL AFTER category_id', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'suppliers' AND COLUMN_NAME = 'company_id');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE suppliers ADD COLUMN company_id INT NULL AFTER supplier_id', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'products' AND COLUMN_NAME = 'company_id');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE products ADD COLUMN company_id INT NULL AFTER product_id', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sales' AND COLUMN_NAME = 'company_id');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE sales ADD COLUMN company_id INT NULL AFTER sale_id', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sales' AND COLUMN_NAME = 'product_id');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE sales ADD COLUMN product_id INT NULL AFTER user_id', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sales' AND COLUMN_NAME = 'product_name');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE sales ADD COLUMN product_name VARCHAR(150) AFTER product_id', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sales' AND COLUMN_NAME = 'quantity_sold');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE sales ADD COLUMN quantity_sold INT NOT NULL DEFAULT 0 AFTER product_name', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sales' AND COLUMN_NAME = 'unit_price');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE sales ADD COLUMN unit_price DECIMAL(10, 2) NOT NULL DEFAULT 0.00 AFTER quantity_sold', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @column_exists = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sales' AND COLUMN_NAME = 'total_amount');
SET @sql = IF(@column_exists = 0, 'ALTER TABLE sales ADD COLUMN total_amount DECIMAL(12, 2) NOT NULL DEFAULT 0.00 AFTER sale_date', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @old_sale_items_exists = (
    SELECT COUNT(*) FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sale_items'
);
SET @sql = IF(
    @old_sale_items_exists > 0,
    'UPDATE sales s JOIN sale_items si ON s.sale_id = si.sale_id LEFT JOIN products p ON si.product_id = p.product_id SET s.product_id = si.product_id, s.product_name = COALESCE(s.product_name, p.name), s.quantity_sold = si.quantity_sold, s.unit_price = si.unit_price, s.total_amount = si.subtotal WHERE s.product_id IS NULL OR s.product_name IS NULL',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @old_sold_items_exists = (
    SELECT COUNT(*) FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sold_items'
);
SET @sql = IF(
    @old_sold_items_exists > 0,
    'UPDATE sales s JOIN sold_items si ON s.sale_id = si.sale_id LEFT JOIN products p ON si.product_id = p.product_id SET s.product_id = si.product_id, s.product_name = COALESCE(s.product_name, p.name), s.quantity_sold = si.quantity_sold, s.unit_price = si.unit_price, s.total_amount = si.subtotal WHERE s.product_id IS NULL OR s.product_name IS NULL',
    'SELECT 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

UPDATE sales s
LEFT JOIN products p ON s.product_id = p.product_id
SET s.product_name = p.name
WHERE (s.product_name IS NULL OR s.product_name = '')
  AND p.name IS NOT NULL;

INSERT IGNORE INTO companies (name) VALUES ('CoreStock Demo Company');
SET @demo_company_id = (SELECT company_id FROM companies WHERE name = 'CoreStock Demo Company');

UPDATE users SET company_id = @demo_company_id WHERE company_id IS NULL;
UPDATE categories SET company_id = @demo_company_id WHERE company_id IS NULL;
UPDATE suppliers SET company_id = @demo_company_id WHERE company_id IS NULL;
UPDATE products SET company_id = @demo_company_id WHERE company_id IS NULL;
UPDATE sales SET company_id = @demo_company_id WHERE company_id IS NULL;

CREATE OR REPLACE VIEW v_low_stock AS
SELECT p.company_id, p.product_id, p.name, p.quantity, p.low_stock_threshold, p.price,
       c.name AS category
FROM products p
LEFT JOIN categories c ON p.category_id = c.category_id
WHERE p.quantity <= p.low_stock_threshold;

CREATE OR REPLACE VIEW v_inventory_summary AS
SELECT company_id,
       COUNT(*) AS total_skus,
       COALESCE(SUM(quantity * price), 0) AS total_value,
       SUM(quantity <= low_stock_threshold) AS low_stock_count
FROM products
GROUP BY company_id;

CREATE OR REPLACE VIEW v_sales_report AS
SELECT s.company_id, s.sale_id, s.sale_date, u.full_name AS recorded_by,
       COALESCE(s.product_name, p.name) AS product_name, s.quantity_sold, s.unit_price,
       s.total_amount AS subtotal, s.total_amount
FROM sales s
LEFT JOIN users u ON s.user_id = u.user_id
LEFT JOIN products p ON s.product_id = p.product_id
ORDER BY s.sale_date DESC;

CREATE OR REPLACE VIEW v_inventory_logs AS
SELECT p.company_id, l.log_id, l.product_id, p.name AS product_name,
       l.user_id, COALESCE(u.full_name, 'System') AS user_name,
       l.change_type, l.quantity_before, l.quantity_change,
       l.quantity_after, l.note, l.logged_at
FROM inventory_logs l
JOIN products p ON l.product_id = p.product_id
LEFT JOIN users u ON l.user_id = u.user_id
ORDER BY l.logged_at DESC;

-- Seed demo company data
INSERT IGNORE INTO users (company_id, username, password, full_name, email, role) VALUES
(@demo_company_id, 'admin',  'admin123',  'Gian Gustilo', 'admin@corestock.test', 'admin'),
(@demo_company_id, 'staff1', 'staff123',  'Juan Dela Cruz', 'staff@corestock.test', 'staff');

INSERT INTO categories (company_id, name, description)
SELECT @demo_company_id, 'Electronics', 'Gadgets, cables, and electronic accessories'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE company_id = @demo_company_id AND name = 'Electronics');
INSERT INTO categories (company_id, name, description)
SELECT @demo_company_id, 'Office Supplies', 'Pens, paper, and desk items'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE company_id = @demo_company_id AND name = 'Office Supplies');
INSERT INTO categories (company_id, name, description)
SELECT @demo_company_id, 'Peripherals', 'Keyboards, mice, and input devices'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE company_id = @demo_company_id AND name = 'Peripherals');
INSERT INTO categories (company_id, name, description)
SELECT @demo_company_id, 'Storage', 'USB drives, hard drives, memory cards'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE company_id = @demo_company_id AND name = 'Storage');
INSERT INTO categories (company_id, name, description)
SELECT @demo_company_id, 'Networking', 'Routers, switches, and LAN equipment'
WHERE NOT EXISTS (SELECT 1 FROM categories WHERE company_id = @demo_company_id AND name = 'Networking');

INSERT INTO suppliers (company_id, name, contact_name, phone, email, address)
SELECT @demo_company_id, 'TechSource PH', 'Maria Santos', '09171234567', 'maria@techsource.ph', 'Cebu City'
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE company_id = @demo_company_id AND name = 'TechSource PH');
INSERT INTO suppliers (company_id, name, contact_name, phone, email, address)
SELECT @demo_company_id, 'Global Supplies', 'Pedro Reyes', '09281234567', 'pedro@globalsupply.ph', 'Mandaue City'
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE company_id = @demo_company_id AND name = 'Global Supplies');
INSERT INTO suppliers (company_id, name, contact_name, phone, email, address)
SELECT @demo_company_id, 'Prime Gadgets', 'Ana Villanueva', '09391234567', 'ana@primegadgets.ph', 'Lapu-Lapu City'
WHERE NOT EXISTS (SELECT 1 FROM suppliers WHERE company_id = @demo_company_id AND name = 'Prime Gadgets');
