-- ============================================
-- DATABASE SETUP untuk Aplikasi Mobile Flutter
-- Kelompok: Calvin, Fadli, Rizky
-- ============================================

CREATE DATABASE IF NOT EXISTS `flutter_app_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `flutter_app_db`;

-- Tabel users untuk Register & Login
CREATE TABLE IF NOT EXISTS `users` (
  `id`         INT(11) NOT NULL AUTO_INCREMENT,
  `username`   VARCHAR(100) NOT NULL UNIQUE,
  `password`   VARCHAR(255) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Contoh data awal (opsional, bisa dihapus)
-- Password di-hash menggunakan bcrypt
-- password asli: Test@1234
INSERT INTO `users` (`username`, `password`) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi');
