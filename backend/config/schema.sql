-- ============================================================
--  Jewellery Workshop Management System — Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS jewellery_db;
USE jewellery_db;

-- ─── Employees ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS emp (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ─── Clients ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS client (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ─── Products ────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ─── Bags ────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bags (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  p_no       VARCHAR(50),
  cl_id      INT,
  karat      VARCHAR(20),
  colour     VARCHAR(50),
  size       VARCHAR(50),
  item_name  VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (cl_id) REFERENCES client(id) ON DELETE SET NULL
);

-- ─── Diamonds ────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS diamonds (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  packet_no  VARCHAR(50),
  pcs        INT,
  weight     DECIMAL(10,3),
  bag_id     INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (bag_id) REFERENCES bags(id) ON DELETE SET NULL
);

-- ─── Repairing ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS repairing (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  bag_id     INT,
  emp_id     INT,
  issue      DECIMAL(10,3),
  `return`   DECIMAL(10,3),
  date       DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (bag_id) REFERENCES bags(id) ON DELETE SET NULL,
  FOREIGN KEY (emp_id) REFERENCES emp(id) ON DELETE SET NULL
);

-- ─── Filling ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS filling (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  date       DATE,
  issue      DECIMAL(10,3),
  `return`   DECIMAL(10,3),
  emp_id     INT,
  bag_id     INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (emp_id) REFERENCES emp(id) ON DELETE SET NULL,
  FOREIGN KEY (bag_id) REFERENCES bags(id) ON DELETE SET NULL
);

-- ─── Polishing ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS polishing (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  date       DATE,
  issue      DECIMAL(10,3),
  `return`   DECIMAL(10,3),
  is_ppol    DECIMAL(10,3),
  bag_id     INT,
  emp_id     INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (bag_id) REFERENCES bags(id) ON DELETE SET NULL,
  FOREIGN KEY (emp_id) REFERENCES emp(id) ON DELETE SET NULL
);

-- ─── Setting ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS setting (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  bag_id     INT,
  emp_id     INT,
  issue      DECIMAL(10,3),
  `return`   DECIMAL(10,3),
  loss       DECIMAL(10,3),
  date       DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (bag_id) REFERENCES bags(id) ON DELETE SET NULL,
  FOREIGN KEY (emp_id) REFERENCES emp(id) ON DELETE SET NULL
);

-- ─── Sample Data ─────────────────────────────────────────────
INSERT INTO emp (name) VALUES ('Ramesh'), ('Suresh'), ('Mahesh');
INSERT INTO client (name) VALUES ('Mehta Jewellers'), ('Shah Gold'), ('Patel Gems');
INSERT INTO products (name) VALUES ('Ring'), ('Necklace'), ('Bracelet'), ('Earring');
