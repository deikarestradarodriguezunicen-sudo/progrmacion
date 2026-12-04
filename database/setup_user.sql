CREATE DATABASE IF NOT EXISTS satd_bolivia;
CREATE USER IF NOT EXISTS 'satd_coe_user'@'localhost' IDENTIFIED BY 'BoliviaSegura2026!';
GRANT ALL PRIVILEGES ON satd_bolivia.* TO 'satd_coe_user'@'localhost';
FLUSH PRIVILEGES;
