-- ============================================================
-- E-COMMERCE STORE - RELATIONAL DATABASE (MySQL)
-- Deliverable: single .sql file with CREATE DATABASE + TABLEs
-- Engine: InnoDB, Charset: utf8mb4
-- ============================================================

/* 1) Create database and use it */
CREATE DATABASE IF NOT EXISTS ecommerce_store
  CHARACTER SET = utf8mb4
  COLLATE = utf8mb4_unicode_ci;
USE ecommerce_store;

-- ------------------------------------------------------------
-- 2) Aux / Lookup tables
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS roles (
  role_id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_name VARCHAR(50) NOT NULL UNIQUE,
  description VARCHAR(255),
  PRIMARY KEY (role_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_statuses (
  status_id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  status_key VARCHAR(50) NOT NULL UNIQUE, -- e.g. 'pending','processing','shipped','delivered','cancelled','refunded'
  display_name VARCHAR(100) NOT NULL,
  PRIMARY KEY (status_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payment_methods (
  payment_method_id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  method_key VARCHAR(50) NOT NULL UNIQUE, -- e.g. 'card','mpesa','bank_transfer'
  display_name VARCHAR(100) NOT NULL,
  PRIMARY KEY (payment_method_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 3) Users and Profiles (One-to-One example)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  user_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role_id TINYINT UNSIGNED NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_login DATETIME NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_users_roles FOREIGN KEY (role_id) REFERENCES roles(role_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_profiles (
  user_id INT UNSIGNED NOT NULL, -- PK + FK to users => 1:1
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  phone VARCHAR(30),
  date_of_birth DATE,
  bio TEXT,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_userprofiles_user FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 4) Addresses (One User -> Many Addresses)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS addresses (
  address_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id INT UNSIGNED NOT NULL,
  label VARCHAR(50) NOT NULL, -- e.g. 'Home', 'Office'
  line1 VARCHAR(255) NOT NULL,
  line2 VARCHAR(255),
  city VARCHAR(100) NOT NULL,
  state VARCHAR(100),
  postal_code VARCHAR(30),
  country VARCHAR(100) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (address_id),
  INDEX idx_addresses_user (user_id),
  CONSTRAINT fk_addresses_user FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 5) Product Catalog (Categories, Products)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS categories (
  category_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  parent_id INT UNSIGNED NULL, -- self-referencing for hierarchical categories
  name VARCHAR(150) NOT NULL,
  slug VARCHAR(150) NOT NULL,
  description TEXT,
  PRIMARY KEY (category_id),
  UNIQUE KEY uq_categories_slug (slug),
  CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS products (
  product_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  sku VARCHAR(100) NOT NULL UNIQUE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  category_id INT UNSIGNED NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (product_id),
  INDEX idx_products_category (category_id),
  CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 6) Suppliers and Inventory (One Supplier -> Many Products) 
--    and product inventory tracking
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS suppliers (
  supplier_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  contact_email VARCHAR(255),
  phone VARCHAR(50),
  address VARCHAR(255),
  PRIMARY KEY (supplier_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS supplier_products (
  supplier_id INT UNSIGNED NOT NULL,
  product_id INT UNSIGNED NOT NULL,
  supplier_sku VARCHAR(100),
  cost_price DECIMAL(10,2) NULL,
  lead_time_days SMALLINT UNSIGNED DEFAULT 0,
  PRIMARY KEY (supplier_id, product_id),
  CONSTRAINT fk_sp_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_sp_product FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS inventory (
  product_id INT UNSIGNED NOT NULL,
  warehouse_location VARCHAR(255) DEFAULT 'default',
  quantity INT NOT NULL DEFAULT 0,
  safety_stock INT NOT NULL DEFAULT 0,
  last_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (product_id, warehouse_location),
  CONSTRAINT fk_inventory_product FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 7) Tags (Many-to-Many: products <-> tags)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS tags (
  tag_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL UNIQUE,
  PRIMARY KEY (tag_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS product_tags (
  product_id INT UNSIGNED NOT NULL,
  tag_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (product_id, tag_id),
  CONSTRAINT fk_pt_product FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_pt_tag FOREIGN KEY (tag_id) REFERENCES tags(tag_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 8) Reviews (One Product -> Many Reviews) and constraints
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS product_reviews (
  review_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  product_id INT UNSIGNED NOT NULL,
  user_id INT UNSIGNED NULL,
  rating TINYINT UNSIGNED NOT NULL CHECK (rating BETWEEN 1 AND 5),
  title VARCHAR(255),
  body TEXT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  is_visible TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (review_id),
  INDEX idx_reviews_product (product_id),
  CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_reviews_user FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 9) Orders (One User -> Many Orders) and Order Items (Many Items per Order)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS orders (
  order_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id INT UNSIGNED NOT NULL,
  billing_address_id INT UNSIGNED NOT NULL,
  shipping_address_id INT UNSIGNED NOT NULL,
  status_id TINYINT UNSIGNED NOT NULL DEFAULT 1,
  placed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  subtotal DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  shipping_cost DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  discount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  payment_method_id TINYINT UNSIGNED NULL,
  transaction_reference VARCHAR(255),
  PRIMARY KEY (order_id),
  INDEX idx_orders_user (user_id),
  CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_orders_billing_addr FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_orders_shipping_addr FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_orders_status FOREIGN KEY (status_id) REFERENCES order_statuses(status_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_orders_payment_method FOREIGN KEY (payment_method_id) REFERENCES payment_methods(payment_method_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_items (
  order_item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  product_id INT UNSIGNED NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  quantity INT UNSIGNED NOT NULL DEFAULT 1,
  line_total DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (order_item_id),
  INDEX idx_orderitems_order (order_id),
  CONSTRAINT fk_orderitems_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_orderitems_product FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 10) Payments (One Order -> Many Payments possible for partial payments/refunds)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS payments (
  payment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  payment_method_id TINYINT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'USD',
  paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status VARCHAR(50) NOT NULL, -- e.g. 'success','failed','pending','refunded'
  transaction_reference VARCHAR(255) UNIQUE,
  PRIMARY KEY (payment_id),
  INDEX idx_payments_order (order_id),
  CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_payments_method FOREIGN KEY (payment_method_id) REFERENCES payment_methods(payment_method_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 11) Coupons (optional) and applied_coupons (M:N for orders & coupons)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS coupons (
  coupon_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  code VARCHAR(50) NOT NULL UNIQUE,
  description VARCHAR(255),
  discount_type ENUM('percent','fixed') NOT NULL DEFAULT 'fixed',
  discount_value DECIMAL(10,2) NOT NULL,
  valid_from DATE,
  valid_to DATE,
  usage_limit INT UNSIGNED DEFAULT NULL,
  times_used INT UNSIGNED DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (coupon_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS order_coupons (
  order_id BIGINT UNSIGNED NOT NULL,
  coupon_id INT UNSIGNED NOT NULL,
  applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (order_id, coupon_id),
  CONSTRAINT fk_ordercoupons_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ordercoupons_coupon FOREIGN KEY (coupon_id) REFERENCES coupons(coupon_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 12) Audit / Logs (simple)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS audit_logs (
  log_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id INT UNSIGNED NULL,
  action VARCHAR(255) NOT NULL,
  details JSON NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (log_id),
  CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 13) Helpful Indexes (additional where useful)
-- ------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_products_name ON products (name(100));
CREATE INDEX IF NOT EXISTS idx_products_price ON products (price);
CREATE INDEX IF NOT EXISTS idx_orders_placed_at ON orders (placed_at);

-- ------------------------------------------------------------
-- 14) Seed Lookup Data (roles, order_statuses, payment_methods)
-- ------------------------------------------------------------
INSERT INTO roles (role_name, description) VALUES
  ('customer','Regular customer / buyer'),
  ('admin','Site administrator'),
  ('merchant','Product merchant / seller')
ON DUPLICATE KEY UPDATE role_name = role_name;

INSERT INTO order_statuses (status_key, display_name) VALUES
  ('pending','Pending Payment'),
  ('processing','Processing'),
  ('shipped','Shipped'),
  ('delivered','Delivered'),
  ('cancelled','Cancelled'),
  ('refunded','Refunded')
ON DUPLICATE KEY UPDATE status_key = status_key;

INSERT INTO payment_methods (method_key, display_name) VALUES
  ('card','Credit / Debit Card'),
  ('mpesa','M-Pesa'),
  ('bank_transfer','Bank Transfer'),
  ('cash_on_delivery','Cash on Delivery')
ON DUPLICATE KEY UPDATE method_key = method_key;

-- ============================================================
-- End of schema
-- ============================================================
