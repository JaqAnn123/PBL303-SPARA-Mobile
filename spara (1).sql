-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 26 Okt 2026 pada 02.07
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.5.8

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `spara`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `approvals`
--

CREATE TABLE `approvals` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `loan_id` bigint(20) UNSIGNED NOT NULL,
  `approver_id_number` bigint(20) UNSIGNED DEFAULT NULL,
  `approval_status` enum('pending','approved','rejected','cancelled') NOT NULL DEFAULT 'pending',
  `rejection_reason` varchar(255) DEFAULT NULL,
  `approval_token` varchar(64) DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `buildings`
--

CREATE TABLE `buildings` (
  `building_id` bigint(20) UNSIGNED NOT NULL,
  `building_name` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `buildings`
--

INSERT INTO `buildings` (`building_id`, `building_name`, `created_at`, `updated_at`) VALUES
(1, 'Building A', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2, 'Building B', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(3, 'Building C', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(4, 'Building D', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(5, 'Building E', '2026-07-20 01:07:26', '2026-07-20 01:07:26');

-- --------------------------------------------------------

--
-- Struktur dari tabel `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `departments`
--

CREATE TABLE `departments` (
  `department_id` bigint(20) UNSIGNED NOT NULL,
  `department_name` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `departments`
--

INSERT INTO `departments` (`department_id`, `department_name`, `created_at`, `updated_at`) VALUES
(1, 'Informatics Engineering', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2, 'Mechanical Engineering', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(3, 'Electrical Engineering', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(4, 'Civil Engineering', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(5, 'Business Administration', '2026-07-20 01:07:26', '2026-07-20 01:07:26');

-- --------------------------------------------------------

--
-- Struktur dari tabel `equipment`
--

CREATE TABLE `equipment` (
  `equipment_id` bigint(20) UNSIGNED NOT NULL,
  `equipment_code` varchar(255) NOT NULL,
  `equipment_name` varchar(255) NOT NULL,
  `equipment_description` text DEFAULT NULL,
  `equipment_status` enum('available','maintenance') NOT NULL DEFAULT 'available',
  `pic_id_number` bigint(20) UNSIGNED DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `equipment`
--

INSERT INTO `equipment` (`equipment_id`, `equipment_code`, `equipment_name`, `equipment_description`, `equipment_status`, `pic_id_number`, `photo_path`, `created_at`, `updated_at`) VALUES
(1, 'ALT-001', 'Epson EB-X41 Projector', 'Portable projector for presentations', 'available', 20230001, NULL, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(2, 'ALT-002', 'Lenovo ThinkPad Laptop', 'Laptop for presentation purposes', 'available', 20230001, NULL, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(3, 'ALT-003', 'Wireless Microphone', 'Wireless microphone for events', 'maintenance', 20230001, NULL, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(4, 'ALT-004', 'Canon EOS DSLR Camera', 'Camera for event documentation', 'available', 20230001, NULL, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(5, 'ALT-005', 'JBL Portable Speaker', 'Speaker for seminar events', 'available', 20230001, NULL, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(6, 'ALT-006', 'Camera Tripod', 'Tripod for documentation', 'maintenance', 20230001, NULL, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(7, 'ALT-007', 'Epson Scanner', 'Office scanner for documents', 'available', 20230001, NULL, '2026-07-20 01:07:27', '2026-07-20 01:07:27');

-- --------------------------------------------------------

--
-- Struktur dari tabel `facilities`
--

CREATE TABLE `facilities` (
  `facility_id` bigint(20) UNSIGNED NOT NULL,
  `facility_name` varchar(255) NOT NULL,
  `room_id` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `facilities`
--

INSERT INTO `facilities` (`facility_id`, `facility_name`, `room_id`, `created_at`, `updated_at`) VALUES
(1, 'AC', 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(2, 'Projector', 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(3, 'Whiteboard', 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(4, 'Desks and Chairs', 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(5, 'WiFi', 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(6, 'AC', 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(7, 'Projector', 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(8, 'Whiteboard', 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(9, 'Desks and Chairs', 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(10, 'WiFi', 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(11, 'AC', 3, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(12, 'Whiteboard', 3, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(13, 'Desks and Chairs', 3, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(14, 'Fan', 3, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(15, 'AC', 4, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(16, 'Projector', 4, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(17, 'Meeting Table', 4, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(18, 'Meeting Chairs', 4, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(19, 'WiFi', 4, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(20, 'Whiteboard', 4, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(21, 'AC', 5, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(22, 'Computer', 5, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(23, 'Projector', 5, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(24, 'Whiteboard', 5, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(25, 'WiFi', 5, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(26, 'Printer', 5, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(27, 'AC', 6, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(28, 'Computer', 6, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(29, 'Router', 6, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(30, 'Switch', 6, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(31, 'LAN Cable', 6, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(32, 'WiFi', 6, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(33, 'Projector', 6, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(34, 'AC', 7, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(35, 'Projector', 7, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(36, 'Whiteboard', 7, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(37, 'Desks and Chairs', 7, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(38, 'AC', 8, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(39, 'Projector', 8, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(40, 'Sound System', 8, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(41, 'Podium', 8, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(42, 'Desks and Chairs', 8, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(43, 'WiFi', 8, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(44, 'Microphone', 8, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(45, 'AC', 9, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(46, 'Computer', 9, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(47, 'Work Desk', 9, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(48, 'Lockers', 9, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(49, 'WiFi', 9, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(50, 'AC', 10, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(51, 'Projector', 10, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(52, 'Whiteboard', 10, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(53, 'Desks and Chairs', 10, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(54, 'WiFi', 10, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(55, 'AC', 11, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(56, 'Projector', 11, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(57, 'Whiteboard', 11, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(58, 'Desks and Chairs', 11, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(59, 'Fan', 11, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(60, 'AC', 12, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(61, 'Bookshelf', 12, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(62, 'Reading Table', 12, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(63, 'Chair', 12, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(64, 'Catalog Computer', 12, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(65, 'WiFi', 12, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(66, 'AC', 13, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(67, 'Physics Lab Equipment', 13, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(68, 'Lab Table', 13, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(69, 'Projector', 13, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(70, 'WiFi', 13, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(71, 'Whiteboard', 13, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(72, 'AC', 14, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(73, 'Chemistry Lab Equipment', 14, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(74, 'Lab Table', 14, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(75, 'Materials Cabinet', 14, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(76, 'Exhaust Fan', 14, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(77, 'AC', 15, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(78, 'Projector', 15, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(79, 'Whiteboard', 15, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(80, 'Desks and Chairs', 15, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(81, 'WiFi', 15, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(82, 'AC', 16, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(83, 'Sound System', 16, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(84, 'Podium', 16, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(85, 'Stage', 16, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(86, 'Folding Chairs', 16, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(87, 'Large Projector', 16, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(88, 'Microphone', 16, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(89, 'WiFi', 16, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(90, 'AC', 17, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(91, 'Projector', 17, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(92, 'Meeting Table', 17, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(93, 'Meeting Chairs', 17, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(94, 'WiFi', 17, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(95, 'Whiteboard', 17, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(96, 'LED TV', 17, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(97, 'AC', 18, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(98, 'Projector', 18, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(99, 'Whiteboard', 18, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(100, 'Desks and Chairs', 18, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(101, 'WiFi', 18, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(102, 'AC', 19, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(103, 'Whiteboard', 19, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(104, 'Desks and Chairs', 19, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(105, 'AC', 20, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(106, 'Computer', 20, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(107, 'Camera', 20, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(108, 'Green Screen', 20, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(109, 'Projector', 20, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(110, 'WiFi', 20, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(111, 'Sound System', 20, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(112, 'AC', 21, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(113, 'Audio Mixer', 21, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(114, 'Microphone', 21, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(115, 'Headphone', 21, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(116, 'Soundproof', 21, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(117, 'Recording Computer', 21, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(118, 'AC', 22, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(119, 'Projector', 22, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(120, 'Defense Table', 22, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(121, 'Chair', 22, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(122, 'WiFi', 22, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(123, 'Microphone', 22, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(124, 'Whiteboard', 22, '2026-07-20 01:07:28', '2026-07-20 01:07:28');

-- --------------------------------------------------------

--
-- Struktur dari tabel `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `floors`
--

CREATE TABLE `floors` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `floor_number` bigint(20) UNSIGNED NOT NULL,
  `floor_name` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `floors`
--

INSERT INTO `floors` (`id`, `floor_number`, `floor_name`, `created_at`, `updated_at`) VALUES
(1, 1, 'Floor 1', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2, 2, 'Floor 2', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(3, 3, 'Floor 3', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(4, 4, 'Floor 4', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(5, 5, 'Floor 5', '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(6, 6, 'Floor 6', '2026-07-20 01:07:26', '2026-07-20 01:07:26');

-- --------------------------------------------------------

--
-- Struktur dari tabel `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `lecturers`
--

CREATE TABLE `lecturers` (
  `id_number` bigint(20) UNSIGNED NOT NULL,
  `department_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `lecturers`
--

INSERT INTO `lecturers` (`id_number`, `department_id`, `created_at`, `updated_at`) VALUES
(19900001, 1, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(19900002, 2, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(19900003, 3, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(19900004, 4, '2026-07-20 01:07:26', '2026-07-20 01:07:26');

-- --------------------------------------------------------

--
-- Struktur dari tabel `loans`
--

CREATE TABLE `loans` (
  `loan_id` bigint(20) UNSIGNED NOT NULL,
  `activity_name` varchar(255) NOT NULL,
  `activity_type` enum('academic','non-academic') NOT NULL,
  `activity_date` date NOT NULL,
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `head_reason` text DEFAULT NULL,
  `approval_status` enum('pending','approved','rejected','cancelled') NOT NULL DEFAULT 'pending',
  `borrower_id` bigint(20) UNSIGNED NOT NULL,
  `equipment_id` bigint(20) UNSIGNED DEFAULT NULL,
  `room_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_on` timestamp NULL DEFAULT NULL,
  `modified_on` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `loans`
--

INSERT INTO `loans` (`loan_id`, `activity_name`, `activity_type`, `activity_date`, `start_date`, `end_date`, `start_time`, `end_time`, `notes`, `head_reason`, `approval_status`, `borrower_id`, `equipment_id`, `room_id`, `created_on`, `modified_on`, `created_at`, `updated_at`) VALUES
(1, 'Programming Workshop', 'academic', '2026-07-22', NULL, NULL, '08:00:00', '10:00:00', 'Basic programming practicum activity', NULL, 'approved', 10000001, 1, 1, '2026-07-20 01:07:28', '2026-07-20 02:07:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(2, 'Alumni Seminar', 'non-academic', '2026-07-25', NULL, NULL, '13:00:00', '15:00:00', 'Career development seminar', NULL, 'pending', 19900003, NULL, 2, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(3, 'Industry Visit', 'academic', '2026-07-27', NULL, NULL, '09:30:00', '12:00:00', 'Student industry visit activity', NULL, 'rejected', 20230001, 2, NULL, '2026-07-20 01:07:28', '2026-07-20 03:07:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(4, 'academic 6AD1', 'non-academic', '2026-07-25', NULL, NULL, '10:45:00', '13:45:00', 'Equipment loan for practicum purposes', NULL, 'rejected', 10000001, 7, NULL, '2026-07-20 01:07:28', '2026-07-20 02:35:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(5, 'non-academic 9778', 'non-academic', '2026-07-21', NULL, NULL, '09:00:00', '11:00:00', 'Room needed for academic activities', NULL, 'pending', 10000001, 2, NULL, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(6, 'academic 7290', 'non-academic', '2026-07-23', NULL, NULL, '15:00:00', '18:00:00', 'Student organization activity', NULL, 'approved', 19900003, NULL, 18, '2026-07-20 01:07:28', '2026-07-20 01:35:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(7, 'non-academic 92F0', 'academic', '2026-07-27', NULL, NULL, '12:00:00', '13:00:00', 'Student organization activity', NULL, 'rejected', 19900003, 3, NULL, '2026-07-20 01:07:28', '2026-07-20 03:03:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(8, 'non-academic 9AB6', 'non-academic', '2026-07-20', NULL, NULL, '15:15:00', '17:15:00', 'Student organization activity', NULL, 'pending', 20230001, 2, NULL, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(9, 'non-academic 2DF7', 'academic', '2026-07-29', NULL, NULL, '15:00:00', '16:00:00', 'Equipment loan for practicum purposes', NULL, 'pending', 20230001, NULL, 17, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(10, 'academic 7475', 'academic', '2026-07-22', NULL, NULL, '08:15:00', '11:15:00', 'Student organization activity', NULL, 'pending', 20230001, 3, NULL, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(11, 'non-academic 31C3', 'non-academic', '2026-07-23', NULL, NULL, '16:15:00', '18:15:00', 'Student final project presentation', NULL, 'approved', 19900001, NULL, 8, '2026-07-20 01:07:28', '2026-07-20 02:00:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(12, 'academic 9BEE', 'academic', '2026-07-22', NULL, NULL, '07:15:00', '10:15:00', NULL, NULL, 'rejected', 19900001, 7, NULL, '2026-07-20 01:07:28', '2026-07-20 02:41:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(13, 'non-academic FDD2', 'academic', '2026-07-27', NULL, NULL, '16:45:00', '19:45:00', NULL, NULL, 'approved', 19900001, NULL, 3, '2026-07-20 01:07:28', '2026-07-20 03:03:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(14, 'academic 3B5C', 'academic', '2026-07-28', NULL, NULL, '10:30:00', '13:30:00', 'Student organization activity', NULL, 'pending', 2021101003, NULL, 6, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(15, 'academic EA6C', 'academic', '2026-07-25', NULL, NULL, '08:45:00', '09:45:00', 'Equipment loan for practicum purposes', NULL, 'pending', 2021101003, NULL, 11, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(16, 'academic CF14', 'non-academic', '2026-07-31', NULL, NULL, '07:45:00', '08:45:00', 'Equipment loan for practicum purposes', NULL, 'pending', 2022202001, NULL, 13, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(17, 'academic F63F', 'academic', '2026-07-21', NULL, NULL, '14:30:00', '16:30:00', 'National department seminar', NULL, 'approved', 2022202001, 6, NULL, '2026-07-20 01:07:28', '2026-07-20 02:03:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(18, 'academic 5BD2', 'non-academic', '2026-07-30', NULL, NULL, '11:30:00', '12:30:00', 'Soft skills development workshop', NULL, 'approved', 10000002, NULL, 12, '2026-07-20 01:07:28', '2026-07-20 01:13:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(19, 'non-academic 418A', 'non-academic', '2026-07-23', NULL, NULL, '12:15:00', '13:15:00', 'National department seminar', NULL, 'approved', 10000002, 7, NULL, '2026-07-20 01:07:28', '2026-07-20 01:45:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(20, 'non-academic 60B2', 'academic', '2026-07-25', NULL, NULL, '14:15:00', '15:15:00', 'Soft skills development workshop', NULL, 'approved', 10000002, 2, NULL, '2026-07-20 01:07:28', '2026-07-20 03:07:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(21, 'non-academic D427', 'academic', '2026-07-24', NULL, NULL, '07:45:00', '10:45:00', 'Student final project presentation', NULL, 'pending', 19900004, 2, NULL, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(22, 'non-academic ADD4', 'academic', '2026-07-29', NULL, NULL, '12:45:00', '14:45:00', 'Equipment loan for practicum purposes', NULL, 'rejected', 19900004, NULL, 22, '2026-07-20 01:07:28', '2026-07-20 03:00:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(23, 'academic E402', 'non-academic', '2026-07-20', NULL, NULL, '15:00:00', '16:00:00', 'Student final project presentation', NULL, 'rejected', 19900004, NULL, 20, '2026-07-20 01:07:28', '2026-07-20 02:37:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(24, 'academic 2D77', 'non-academic', '2026-07-22', NULL, NULL, '08:45:00', '09:45:00', 'Soft skills development workshop', NULL, 'rejected', 20230002, 7, NULL, '2026-07-20 01:07:28', '2026-07-20 01:31:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(25, 'academic A87F', 'academic', '2026-07-23', NULL, NULL, '08:45:00', '09:45:00', NULL, NULL, 'rejected', 20230002, 5, NULL, '2026-07-20 01:07:28', '2026-07-20 02:58:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(26, 'academic DE0A', 'non-academic', '2026-07-30', NULL, NULL, '09:45:00', '10:45:00', 'Student final project presentation', NULL, 'approved', 20230002, 7, NULL, '2026-07-20 01:07:28', '2026-07-20 01:30:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(27, 'non-academic 5D1F', 'non-academic', '2026-07-25', NULL, NULL, '10:30:00', '12:30:00', 'Student organization activity', NULL, 'approved', 2022202002, 1, NULL, '2026-07-20 01:07:28', '2026-07-20 01:18:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(28, 'non-academic 3333', 'academic', '2026-07-22', NULL, NULL, '12:30:00', '15:30:00', NULL, NULL, 'pending', 2022202002, NULL, 8, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(29, 'academic 97B2', 'academic', '2026-07-27', NULL, NULL, '10:45:00', '13:45:00', 'Student final project presentation', NULL, 'approved', 99999999, NULL, 21, '2026-07-20 01:07:28', '2026-07-20 02:49:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(30, 'non-academic BD65', 'non-academic', '2026-07-26', NULL, NULL, '15:45:00', '18:45:00', 'Equipment loan for practicum purposes', NULL, 'rejected', 99999999, NULL, 6, '2026-07-20 01:07:28', '2026-07-20 02:09:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(31, 'academic B83D', 'non-academic', '2026-07-21', NULL, NULL, '12:00:00', '13:00:00', 'Soft skills development workshop', NULL, 'rejected', 99999999, 5, NULL, '2026-07-20 01:07:28', '2026-07-20 01:36:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(32, 'academic 91E6', 'academic', '2026-07-28', NULL, NULL, '12:30:00', '13:30:00', 'Room needed for academic activities', NULL, 'rejected', 2021101001, NULL, 9, '2026-07-20 01:07:28', '2026-07-20 02:12:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(33, 'non-academic CF3C', 'non-academic', '2026-07-23', NULL, NULL, '16:45:00', '19:45:00', NULL, NULL, 'approved', 2021101001, 1, NULL, '2026-07-20 01:07:28', '2026-07-20 02:33:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(34, 'academic 504D', 'non-academic', '2026-07-31', NULL, NULL, '10:00:00', '11:00:00', 'Room needed for academic activities', NULL, 'approved', 2021101001, 5, NULL, '2026-07-20 01:07:28', '2026-07-20 02:03:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(35, 'academic 6002', 'academic', '2026-07-20', NULL, NULL, '08:30:00', '11:30:00', 'Student final project presentation', NULL, 'pending', 19900002, 7, NULL, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(36, 'non-academic B9DB', 'non-academic', '2026-07-30', NULL, NULL, '15:15:00', '17:15:00', 'Student organization activity', NULL, 'rejected', 19900002, 4, NULL, '2026-07-20 01:07:28', '2026-07-20 01:17:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(37, 'academic D84C', 'non-academic', '2026-07-28', NULL, NULL, '11:15:00', '14:15:00', 'Soft skills development workshop', NULL, 'approved', 19900002, 4, NULL, '2026-07-20 01:07:28', '2026-07-20 01:58:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(38, 'academic C3D0', 'non-academic', '2026-07-25', NULL, NULL, '16:30:00', '18:30:00', 'Student organization activity', NULL, 'rejected', 2021101002, 4, NULL, '2026-07-20 01:07:28', '2026-07-20 01:26:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(39, 'non-academic 1FE8', 'academic', '2026-07-22', NULL, NULL, '15:30:00', '16:30:00', 'Room needed for academic activities', NULL, 'approved', 2021101002, NULL, 10, '2026-07-20 01:07:28', '2026-07-20 01:20:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(40, 'non-academic 7FC6', 'non-academic', '2026-07-24', NULL, NULL, '10:00:00', '13:00:00', 'Soft skills development workshop', NULL, 'approved', 10000003, 5, NULL, '2026-07-20 01:07:28', '2026-07-20 02:40:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(41, 'non-academic 0DFD', 'non-academic', '2026-07-30', NULL, NULL, '11:15:00', '14:15:00', 'Student organization activity', NULL, 'rejected', 10000003, NULL, 1, '2026-07-20 01:07:28', '2026-07-20 01:28:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(42, 'non-academic C016', 'non-academic', '2026-07-31', NULL, NULL, '10:15:00', '12:15:00', 'Student final project presentation', NULL, 'pending', 10000003, 3, NULL, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(43, 'non-academic 3E71', 'non-academic', '2026-07-22', NULL, NULL, '07:00:00', '10:00:00', 'National department seminar', NULL, 'rejected', 2021101004, 6, NULL, '2026-07-20 01:07:28', '2026-07-20 01:24:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(44, 'non-academic B9CE', 'non-academic', '2026-07-24', NULL, NULL, '11:15:00', '12:15:00', 'Student final project presentation', NULL, 'rejected', 2021101004, NULL, 1, '2026-07-20 01:07:28', '2026-07-20 02:16:28', '2026-07-20 01:07:28', '2026-07-20 01:07:28'),
(45, 'non-academic 28FC', 'academic', '2026-07-31', NULL, NULL, '16:30:00', '18:30:00', 'Equipment loan for practicum purposes', NULL, 'pending', 2021101004, 6, NULL, '2026-07-20 01:07:28', NULL, '2026-07-20 01:07:28', '2026-07-20 01:07:28');

-- --------------------------------------------------------

--
-- Struktur dari tabel `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_04_12_151553_create_personal_access_tokens_table', 1),
(5, '2026_04_14_063516_create_departments_table', 1),
(6, '2026_04_14_063546_create_lecturers_table', 1),
(7, '2026_04_14_064110_create_study_programs_table', 1),
(8, '2026_04_14_064840_create_buildings_table', 1),
(9, '2026_04_14_065646_create_floors_table', 1),
(10, '2026_04_14_065646_create_pics_table', 1),
(11, '2026_04_14_065647_create_rooms_table', 1),
(12, '2026_04_14_065648_create_students_table', 1),
(13, '2026_04_14_065649_create_sbum_employees_table', 1),
(14, '2026_04_14_065650_create_equipment_table', 1),
(15, '2026_04_14_065651_create_loans_table', 1),
(16, '2026_04_14_065652_create_approvals_table', 1),
(17, '2026_06_09_000000_add_approver_id_number_and_status_to_approvals_table', 1),
(18, '2026_06_13_015956_add_photo_path_to_equipment_table', 1),
(19, '2026_06_20_082037_add_cancelled_to_approval_status_enums', 1),
(20, '2026_06_22_000000_add_head_reason_to_loans_table', 1),
(21, '2026_06_23_000001_create_notifications_table', 1),
(22, '2026_07_09_124846_create_facilities_table', 1),
(23, '2026_07_09_200000_add_approval_token_to_approvals_table', 1),
(24, '2026_07_10_000000_add_start_end_date_to_loans_table', 1);

-- --------------------------------------------------------

--
-- Struktur dari tabel `notifications`
--

CREATE TABLE `notifications` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `id_number` bigint(20) UNSIGNED NOT NULL,
  `type` varchar(255) NOT NULL,
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `loan_id` bigint(20) UNSIGNED DEFAULT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `pics`
--

CREATE TABLE `pics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `id_number` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `pics`
--

INSERT INTO `pics` (`id`, `id_number`, `created_at`, `updated_at`) VALUES
(1, 20230001, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2, 20230002, '2026-07-20 01:07:26', '2026-07-20 01:07:26');

-- --------------------------------------------------------

--
-- Struktur dari tabel `rooms`
--

CREATE TABLE `rooms` (
  `room_id` bigint(20) UNSIGNED NOT NULL,
  `room_code` varchar(255) NOT NULL,
  `room_name` varchar(255) NOT NULL,
  `capacity` int(11) DEFAULT NULL,
  `room_description` text DEFAULT NULL,
  `room_status` enum('available','maintenance','unavailable') NOT NULL DEFAULT 'available',
  `photo_path` varchar(255) NOT NULL,
  `building_id` bigint(20) UNSIGNED NOT NULL,
  `pic_id_number` bigint(20) UNSIGNED NOT NULL,
  `floor_number` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `rooms`
--

INSERT INTO `rooms` (`room_id`, `room_code`, `room_name`, `capacity`, `room_description`, `room_status`, `photo_path`, `building_id`, `pic_id_number`, `floor_number`, `created_at`, `updated_at`) VALUES
(1, 'A-101', 'Classroom A101', 40, 'Standard classroom on the 1st floor', 'available', 'ruangan/a101.jpg', 1, 20230001, 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(2, 'A-102', 'Classroom A102', 40, 'Standard classroom on the 1st floor', 'available', 'ruangan/a102.jpg', 1, 20230001, 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(3, 'A-103', 'Classroom A103', 35, 'Standard classroom on the 1st floor', 'available', 'ruangan/a103.jpg', 1, 20230001, 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(4, 'A-104', 'Meeting Room A104', 20, 'Small meeting room on the 1st floor', 'available', 'ruangan/a104.jpg', 1, 20230001, 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(5, 'A-201', 'Computer Lab A201', 30, 'Computer laboratory on the 2nd floor', 'available', 'ruangan/a201.jpg', 1, 20230001, 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(6, 'A-202', 'Network Lab A202', 25, 'Computer network laboratory on the 2nd floor', 'available', 'ruangan/a202.jpg', 1, 20230001, 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(7, 'A-203', 'Classroom A203', 40, 'Standard classroom on the 2nd floor', 'maintenance', 'ruangan/a203.jpg', 1, 20230001, 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(8, 'A-301', 'Seminar Room A301', 80, 'Medium-capacity seminar room on the 3rd floor', 'available', 'ruangan/a301.jpg', 1, 20230001, 3, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(9, 'A-302', 'Lecturer Room A302', 15, 'Lecturer workroom on the 3rd floor', 'available', 'ruangan/a302.jpg', 1, 20230001, 3, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(10, 'B-101', 'Classroom B101', 45, 'Large classroom on the 1st floor', 'available', 'ruangan/b101.jpg', 2, 20230001, 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(11, 'B-102', 'Classroom B102', 45, 'Large classroom on the 1st floor', 'available', 'ruangan/b102.jpg', 2, 20230001, 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(12, 'B-103', 'Library B103', 60, 'Faculty library on the 1st floor', 'available', 'ruangan/b103.jpg', 2, 20230001, 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(13, 'B-201', 'Physics Lab B201', 30, 'Basic physics laboratory on the 2nd floor', 'available', 'ruangan/b201.jpg', 2, 20230001, 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(14, 'B-202', 'Chemistry Lab B202', 25, 'Basic chemistry laboratory on the 2nd floor', 'unavailable', 'ruangan/b202.jpg', 2, 20230001, 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(15, 'B-203', 'Classroom B203', 40, 'Standard classroom on the 2nd floor', 'available', 'ruangan/b203.jpg', 2, 20230001, 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(16, 'B-301', 'Building B Hall', 200, 'Multipurpose hall on the 3rd floor', 'available', 'ruangan/b301.jpg', 2, 20230001, 3, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(17, 'B-302', 'Large Meeting Room B302', 50, 'Large meeting room on the 3rd floor', 'available', 'ruangan/b302.jpg', 2, 20230001, 3, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(18, 'C-101', 'Classroom C101', 40, 'Standard classroom on the 1st floor', 'available', 'ruangan/c101.jpg', 3, 20230001, 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(19, 'C-102', 'Classroom C102', 40, 'Standard classroom on the 1st floor', 'maintenance', 'ruangan/c102.jpg', 3, 20230001, 1, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(20, 'C-201', 'Multimedia Lab C201', 30, 'Multimedia laboratory on the 2nd floor', 'available', 'ruangan/c201.jpg', 3, 20230001, 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(21, 'C-202', 'Recording Studio C202', 15, 'Audio-visual recording studio on the 2nd floor', 'available', 'ruangan/c202.jpg', 3, 20230001, 2, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(22, 'C-301', 'Thesis Defense Room C301', 30, 'Thesis defense and examination room on the 3rd floor', 'available', 'ruangan/c301.jpg', 3, 20230001, 3, '2026-07-20 01:07:27', '2026-07-20 01:07:27');

-- --------------------------------------------------------

--
-- Struktur dari tabel `sbum_employees`
--

CREATE TABLE `sbum_employees` (
  `id_number` bigint(20) UNSIGNED NOT NULL,
  `role` enum('admin','chair') DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `sbum_employees`
--

INSERT INTO `sbum_employees` (`id_number`, `role`, `created_at`, `updated_at`) VALUES
(10000002, 'chair', '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(10000003, 'admin', '2026-07-20 01:07:27', '2026-07-20 01:07:27');

-- --------------------------------------------------------

--
-- Struktur dari tabel `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `students`
--

CREATE TABLE `students` (
  `id_number` bigint(20) UNSIGNED NOT NULL,
  `class_name` varchar(255) DEFAULT NULL,
  `cohort_year` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `study_program_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `students`
--

INSERT INTO `students` (`id_number`, `class_name`, `cohort_year`, `status`, `study_program_id`, `created_at`, `updated_at`) VALUES
(2021101001, 'TI-3A', '2021', 'active', 101, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2021101002, 'TI-3A', '2021', 'active', 101, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2021101003, 'TI-3B', '2021', 'active', 103, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2021101004, 'TI-3C', '2021', 'active', 102, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2022202001, 'SI-2B', '2022', 'active', 201, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2022202002, 'SI-2C', '2022', 'active', 202, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(4342501029, NULL, NULL, 'active', 201, '2026-09-12 22:00:30', '2026-09-12 22:00:30');

-- --------------------------------------------------------

--
-- Struktur dari tabel `study_programs`
--

CREATE TABLE `study_programs` (
  `study_program_id` bigint(20) UNSIGNED NOT NULL,
  `study_program_name` varchar(255) NOT NULL,
  `department_id` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `study_programs`
--

INSERT INTO `study_programs` (`study_program_id`, `study_program_name`, `department_id`, `created_at`, `updated_at`) VALUES
(101, 'Bachelor of Informatics Engineering', 1, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(102, 'Diploma 3 in Informatics Engineering', 1, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(103, 'Diploma 4 in Software Engineering', 1, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(201, 'Bachelor of Information Systems', 2, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(202, 'Diploma 3 in Informatics Management', 2, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(301, 'Bachelor of Electrical Engineering', 3, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(302, 'Diploma 3 in Electric Power Engineering', 3, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(401, 'Bachelor of Civil Engineering', 4, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(501, 'Diploma 3 in Business Administration', 5, '2026-07-20 01:07:26', '2026-07-20 01:07:26');

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id_number` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone_number` varchar(15) NOT NULL,
  `password` varchar(255) NOT NULL,
  `profile_picture` varchar(255) DEFAULT NULL,
  `role` enum('admin','lecturer','pic','student','head') NOT NULL DEFAULT 'student',
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id_number`, `name`, `email`, `phone_number`, `password`, `profile_picture`, `role`, `remember_token`, `created_at`, `updated_at`) VALUES
(10000001, 'Main Admin', 'admin@polibatam.ac.id', '081200000001', '$2y$12$1/cluQIymn/bR1KKxpdJO.rgDcHtV.N0Hbf/wiuPu74nxCSvI4XCC', NULL, 'admin', NULL, '2026-07-20 01:07:21', '2026-07-20 01:07:21'),
(10000002, 'Head of SBUM', 'kepala.sbum@polibatam.ac.id', '081200000008', '$2y$12$13uTcQUe09t65h6O6kZe3ucZwafVfkgnBKvj0lFvD349TFy4jUr5a', NULL, 'head', NULL, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(10000003, 'Staff SBUM', 'staff.sbum@polibatam.ac.id', '081200000009', '$2y$12$L4Zyb0Eu9vqrHKZUAEsdseBBk0XgWd6jOy5HnR20F46.YWpMG0aGS', NULL, 'head', NULL, '2026-07-20 01:07:27', '2026-07-20 01:07:27'),
(19900001, 'Dr. Budi Santoso', 'budi.santoso@polibatam.ac.id', '081200000002', '$2y$12$OPX770v8D8LIfjZCL6uzduutkunbLPkfX5xeaqFnP/6RzCr3iXPz.', NULL, 'lecturer', NULL, '2026-07-20 01:07:23', '2026-07-20 01:07:23'),
(19900002, 'Dr. Sari Dewi', 'sari.dewi@polibatam.ac.id', '081200000003', '$2y$12$z4g8tMs8ujt6JD7Oy/gwHulbfauqk6loESf9mukXk/f5IQSdGL7rG', NULL, 'lecturer', NULL, '2026-07-20 01:07:23', '2026-07-20 01:07:23'),
(19900003, 'Dr. Ahmad Rizal', 'ahmad.rizal@polibatam.ac.id', '081200000011', '$2y$12$lSJa37WPsPqdDE7MXlEbfuJETF/FNqVwAVtbQejsAZyAIC0HvlOR2', NULL, 'lecturer', NULL, '2026-07-20 01:07:23', '2026-07-20 01:07:23'),
(19900004, 'Dra. Lina Hartati', 'lina.hartati@polibatam.ac.id', '081200000012', '$2y$12$VQBjNKmxNQ1vKWT00HDwv.CDaN8EYqE3cLP87bvB/AsVheLYEZh2G', NULL, 'lecturer', NULL, '2026-07-20 01:07:24', '2026-07-20 01:07:24'),
(20230001, 'Andi Wijaya', 'andi.wijaya@polibatam.ac.id', '081200000004', '$2y$12$AJKE5BM9CaTMH4OO6sZQCOH3bRqctTNxNF30hRzABHrRzZFcA9dae', NULL, 'pic', NULL, '2026-07-20 01:07:24', '2026-07-20 01:07:24'),
(20230002, 'Maya Sari', 'maya.sari@polibatam.ac.id', '081200000013', '$2y$12$8iaZ2mIW8.0uz/AX1poTCu.dWCpqcd/6hvhYhUImfC/UmQM.vx25G', NULL, 'pic', NULL, '2026-07-20 01:07:24', '2026-07-20 01:07:24'),
(99999999, 'Rajiv', 'rajivcream@gmail.com', '081299999999', '$2y$12$XnPN.yRq/3Vyj5dHqMFAieeYqS8dVESgixuc/lmytEHdge0gX7qDm', NULL, 'lecturer', NULL, '2026-07-20 01:07:22', '2026-07-20 01:07:22'),
(2021101001, 'Rizky Pratama', 'rizky.pratama@polibatam.ac.id', '081200000005', '$2y$12$gv0xXgjl.7VmP6Gnf.Bkgu5ahH0A9OeqJbBlZAzBY21i59sny9cw6', NULL, 'student', NULL, '2026-07-20 01:07:24', '2026-07-20 01:07:24'),
(2021101002, 'Siti Nurhaliza', 'siti.nurhaliza@polibatam.ac.id', '081200000006', '$2y$12$3hi7lmvdpc4fVewboRnacuc9xFl1A95HAsyNHrTueQkHIarVwrcbW', NULL, 'student', NULL, '2026-07-20 01:07:25', '2026-07-20 01:07:25'),
(2021101003, 'Dewi Anggraini', 'dewi.anggraini@polibatam.ac.id', '081200000014', '$2y$12$58ug4RYHBDmoeMfD9xsyH.t9j./BYocnA0/sflNOosQGyQaV/ugAK', NULL, 'student', NULL, '2026-07-20 01:07:25', '2026-07-20 01:07:25'),
(2021101004, 'Teguh Saputra', 'teguh.saputra@polibatam.ac.id', '081200000015', '$2y$12$SoWk2EoiYIGcqMXOAQxNvOmu74rafqRgS7cJ2uJPmQdbAfLT6/Yxa', NULL, 'student', NULL, '2026-07-20 01:07:25', '2026-07-20 01:07:25'),
(2022202001, 'Fajar Hidayat', 'fajar.hidayat@polibatam.ac.id', '081200000007', '$2y$12$YQzkmauK62wkYwhvOcA0fO2f.Lr/PJ.Rfq6CvL3kwY/wv6t7XVx4y', NULL, 'student', NULL, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(2022202002, 'Nadia Lestari', 'nadia.lestari@polibatam.ac.id', '081200000016', '$2y$12$uVT5gcYpwIOLzlbk6ynjdOJosy0IKR7MqmDiytsSKJwIm.e4nS66a', NULL, 'student', NULL, '2026-07-20 01:07:26', '2026-07-20 01:07:26'),
(4342501029, 'Kiza Haysmala', 'zakyalamsyah.oke@gmail.com', '085806231986', '$2y$12$thHOzenaiyhaLmxShr0RBerz1GK0OFS4YCegl3g0pkZ0CVs.Gcqeu', NULL, 'student', NULL, '2026-09-12 22:00:30', '2026-09-12 22:00:30');

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `approvals`
--
ALTER TABLE `approvals`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `approvals_approval_token_unique` (`approval_token`),
  ADD KEY `approvals_loan_id_foreign` (`loan_id`),
  ADD KEY `approvals_approver_id_number_foreign` (`approver_id_number`);

--
-- Indeks untuk tabel `buildings`
--
ALTER TABLE `buildings`
  ADD PRIMARY KEY (`building_id`);

--
-- Indeks untuk tabel `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Indeks untuk tabel `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Indeks untuk tabel `departments`
--
ALTER TABLE `departments`
  ADD PRIMARY KEY (`department_id`);

--
-- Indeks untuk tabel `equipment`
--
ALTER TABLE `equipment`
  ADD PRIMARY KEY (`equipment_id`),
  ADD UNIQUE KEY `equipment_equipment_code_unique` (`equipment_code`),
  ADD KEY `equipment_pic_id_number_foreign` (`pic_id_number`);

--
-- Indeks untuk tabel `facilities`
--
ALTER TABLE `facilities`
  ADD PRIMARY KEY (`facility_id`),
  ADD KEY `facilities_room_id_foreign` (`room_id`);

--
-- Indeks untuk tabel `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indeks untuk tabel `floors`
--
ALTER TABLE `floors`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `floors_floor_number_unique` (`floor_number`);

--
-- Indeks untuk tabel `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indeks untuk tabel `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `lecturers`
--
ALTER TABLE `lecturers`
  ADD PRIMARY KEY (`id_number`),
  ADD KEY `lecturers_department_id_foreign` (`department_id`);

--
-- Indeks untuk tabel `loans`
--
ALTER TABLE `loans`
  ADD PRIMARY KEY (`loan_id`),
  ADD KEY `loans_borrower_id_foreign` (`borrower_id`),
  ADD KEY `loans_equipment_id_foreign` (`equipment_id`),
  ADD KEY `loans_room_id_foreign` (`room_id`);

--
-- Indeks untuk tabel `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `notifications_loan_id_foreign` (`loan_id`),
  ADD KEY `notifications_id_number_index` (`id_number`);

--
-- Indeks untuk tabel `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indeks untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Indeks untuk tabel `pics`
--
ALTER TABLE `pics`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pics_id_number_foreign` (`id_number`);

--
-- Indeks untuk tabel `rooms`
--
ALTER TABLE `rooms`
  ADD PRIMARY KEY (`room_id`),
  ADD UNIQUE KEY `rooms_room_code_unique` (`room_code`),
  ADD KEY `rooms_building_id_foreign` (`building_id`),
  ADD KEY `rooms_pic_id_number_foreign` (`pic_id_number`),
  ADD KEY `rooms_floor_number_foreign` (`floor_number`);

--
-- Indeks untuk tabel `sbum_employees`
--
ALTER TABLE `sbum_employees`
  ADD PRIMARY KEY (`id_number`);

--
-- Indeks untuk tabel `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indeks untuk tabel `students`
--
ALTER TABLE `students`
  ADD PRIMARY KEY (`id_number`),
  ADD KEY `students_study_program_id_foreign` (`study_program_id`);

--
-- Indeks untuk tabel `study_programs`
--
ALTER TABLE `study_programs`
  ADD PRIMARY KEY (`study_program_id`),
  ADD KEY `study_programs_department_id_foreign` (`department_id`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id_number`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `approvals`
--
ALTER TABLE `approvals`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `buildings`
--
ALTER TABLE `buildings`
  MODIFY `building_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT untuk tabel `departments`
--
ALTER TABLE `departments`
  MODIFY `department_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT untuk tabel `equipment`
--
ALTER TABLE `equipment`
  MODIFY `equipment_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT untuk tabel `facilities`
--
ALTER TABLE `facilities`
  MODIFY `facility_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=125;

--
-- AUTO_INCREMENT untuk tabel `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `floors`
--
ALTER TABLE `floors`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `loans`
--
ALTER TABLE `loans`
  MODIFY `loan_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=46;

--
-- AUTO_INCREMENT untuk tabel `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT untuk tabel `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `pics`
--
ALTER TABLE `pics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `rooms`
--
ALTER TABLE `rooms`
  MODIFY `room_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `approvals`
--
ALTER TABLE `approvals`
  ADD CONSTRAINT `approvals_approver_id_number_foreign` FOREIGN KEY (`approver_id_number`) REFERENCES `users` (`id_number`) ON DELETE CASCADE,
  ADD CONSTRAINT `approvals_loan_id_foreign` FOREIGN KEY (`loan_id`) REFERENCES `loans` (`loan_id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `equipment`
--
ALTER TABLE `equipment`
  ADD CONSTRAINT `equipment_pic_id_number_foreign` FOREIGN KEY (`pic_id_number`) REFERENCES `users` (`id_number`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `facilities`
--
ALTER TABLE `facilities`
  ADD CONSTRAINT `facilities_room_id_foreign` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`room_id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `lecturers`
--
ALTER TABLE `lecturers`
  ADD CONSTRAINT `lecturers_department_id_foreign` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`) ON DELETE SET NULL,
  ADD CONSTRAINT `lecturers_id_number_foreign` FOREIGN KEY (`id_number`) REFERENCES `users` (`id_number`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `loans`
--
ALTER TABLE `loans`
  ADD CONSTRAINT `loans_borrower_id_foreign` FOREIGN KEY (`borrower_id`) REFERENCES `users` (`id_number`) ON DELETE CASCADE,
  ADD CONSTRAINT `loans_equipment_id_foreign` FOREIGN KEY (`equipment_id`) REFERENCES `equipment` (`equipment_id`) ON DELETE SET NULL,
  ADD CONSTRAINT `loans_room_id_foreign` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`room_id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_id_number_foreign` FOREIGN KEY (`id_number`) REFERENCES `users` (`id_number`) ON DELETE CASCADE,
  ADD CONSTRAINT `notifications_loan_id_foreign` FOREIGN KEY (`loan_id`) REFERENCES `loans` (`loan_id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `pics`
--
ALTER TABLE `pics`
  ADD CONSTRAINT `pics_id_number_foreign` FOREIGN KEY (`id_number`) REFERENCES `users` (`id_number`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `rooms`
--
ALTER TABLE `rooms`
  ADD CONSTRAINT `rooms_building_id_foreign` FOREIGN KEY (`building_id`) REFERENCES `buildings` (`building_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `rooms_floor_number_foreign` FOREIGN KEY (`floor_number`) REFERENCES `floors` (`floor_number`) ON DELETE CASCADE,
  ADD CONSTRAINT `rooms_pic_id_number_foreign` FOREIGN KEY (`pic_id_number`) REFERENCES `users` (`id_number`);

--
-- Ketidakleluasaan untuk tabel `sbum_employees`
--
ALTER TABLE `sbum_employees`
  ADD CONSTRAINT `sbum_employees_id_number_foreign` FOREIGN KEY (`id_number`) REFERENCES `users` (`id_number`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `students`
--
ALTER TABLE `students`
  ADD CONSTRAINT `students_id_number_foreign` FOREIGN KEY (`id_number`) REFERENCES `users` (`id_number`) ON DELETE CASCADE,
  ADD CONSTRAINT `students_study_program_id_foreign` FOREIGN KEY (`study_program_id`) REFERENCES `study_programs` (`study_program_id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `study_programs`
--
ALTER TABLE `study_programs`
  ADD CONSTRAINT `study_programs_department_id_foreign` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
