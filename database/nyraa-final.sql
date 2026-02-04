-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Feb 04, 2026 at 10:13 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `nyraa`
--

-- --------------------------------------------------------

--
-- Table structure for table `addresses`
--

CREATE TABLE `addresses` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `userId` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `street` varchar(255) NOT NULL,
  `city` varchar(255) NOT NULL,
  `state` varchar(255) NOT NULL,
  `zip` varchar(255) NOT NULL,
  `country` varchar(255) DEFAULT 'United States',
  `phone` varchar(255) NOT NULL,
  `type` enum('home','work','other') DEFAULT 'home',
  `isDefault` tinyint(1) DEFAULT 0,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `addresses`
--

INSERT INTO `addresses` (`id`, `userId`, `name`, `street`, `city`, `state`, `zip`, `country`, `phone`, `type`, `isDefault`, `createdAt`, `updatedAt`) VALUES
(1, 1, 'jagadish', 'test1', 'test', 'tamilnadu', '123654', 'India', '1236547890', 'home', 1, '2025-08-06 09:15:36', '2025-08-07 06:11:24'),
(2, 2, 'Jayam', 'Tambaram', 'tambaram', 'Chennai', '606201', 'India', '123456789', 'home', 0, '2025-12-02 06:19:52', '2025-12-03 10:05:45'),
(3, 2, 'Casual Denim ', 'Tambaram', 'sg', 'gdfg', '606201', 'France', '9677876445', 'other', 0, '2025-12-03 10:05:45', '2025-12-03 10:06:15'),
(4, 2, 'Casual Denim ', 'Tambaram', 'dgdg', 'dgd', '606201', 'Germany', '9677876445', 'work', 1, '2025-12-03 10:06:15', '2025-12-03 10:06:15'),
(5, 2, 'Casual Denim ', 'Tambaram', 'sg', 'gdfg', '606201', 'Germany', '9677876445', 'other', 0, '2025-12-03 10:06:33', '2025-12-03 10:06:33'),
(6, 3, 'Naruto Uzhumaki', 'ihgidhgjhd', 'fghdhftghf', 'gfhgfghfhn', '85845454', 'United States', '123456789', 'home', 0, '2025-12-24 12:47:28', '2025-12-24 12:47:28'),
(7, 4, 'zubair', 'tambaram', 'tenkasi', 'tamilnadu', '627811', 'Japan', '8610071892', 'home', 1, '2026-01-27 22:47:29', '2026-02-04 06:32:04');

-- --------------------------------------------------------

--
-- Table structure for table `admins`
--

CREATE TABLE `admins` (
  `id` int(11) NOT NULL,
  `username` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `role` varchar(255) DEFAULT 'Administrator',
  `avatar` varchar(255) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `department` varchar(255) DEFAULT NULL,
  `joinDate` varchar(255) DEFAULT NULL,
  `status` enum('Active','Inactive') DEFAULT 'Active',
  `lastLogin` datetime DEFAULT NULL,
  `permissions` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`permissions`)),
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `admins`
--

INSERT INTO `admins` (`id`, `username`, `email`, `password`, `name`, `role`, `avatar`, `phone`, `department`, `joinDate`, `status`, `lastLogin`, `permissions`, `createdAt`, `updatedAt`) VALUES
(1, 'admin', 'admin@nyraa.com', '$2a$10$CfbsoAnSjX9jT9wp4veh0uhjBBrI0gfCYkAESABPLftU/1BivUxkC', 'Admin', 'Administrator', 'http://localhost:5000/uploads/avatars/1770026826507-161032480.jpg', '1234567899', 'Administration', '2025-06-19', 'Active', '2026-02-04 04:34:34', NULL, '2025-06-19 11:11:38', '2026-02-04 04:34:34');

-- --------------------------------------------------------

--
-- Table structure for table `cart`
--

CREATE TABLE `cart` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `userId` int(11) NOT NULL,
  `productId` bigint(20) UNSIGNED NOT NULL,
  `size` varchar(50) DEFAULT NULL,
  `color` varchar(50) DEFAULT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `price` int(11) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `added_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `cart`
--

INSERT INTO `cart` (`id`, `userId`, `productId`, `size`, `color`, `quantity`, `price`, `image`, `added_at`) VALUES
(106, 4, 12, '30', 'Gray', 4, 2000, 'http://localhost:5000/uploads/variants/amazon6.jpg', '2026-02-04 07:30:12');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `category` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `cat_slug` varchar(255) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `parentId` bigint(20) UNSIGNED DEFAULT NULL,
  `sortOrder` int(11) DEFAULT 0,
  `seoTitle` varchar(255) DEFAULT NULL,
  `seoDescription` text DEFAULT NULL,
  `featured` tinyint(1) DEFAULT 0,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  `name` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `category`, `description`, `cat_slug`, `image`, `status`, `parentId`, `sortOrder`, `seoTitle`, `seoDescription`, `featured`, `createdAt`, `updatedAt`, `name`) VALUES
(1, 'Tops', 'Discover a wide range of trendy and comfortable tops perfect for any occasion — from casual outings to stylish evenings.', 'tops', NULL, 'active', NULL, 0, NULL, NULL, 0, '2025-08-01 10:20:30', '2025-08-06 12:13:12', NULL),
(2, 'Skirts', 'Explore our stylish collection of skirts — from flowy to fitted, perfect for a chic and feminine look.', 'skirts', NULL, 'active', NULL, 0, NULL, NULL, 0, '2025-08-04 18:00:57', '2025-08-06 12:13:26', NULL),
(4, 'Jackets', 'Stay warm and stylish with our latest range of jackets — from light layers to cozy essentials.', '-jackets', NULL, 'active', NULL, 0, NULL, NULL, 0, '2025-08-06 12:14:00', '2025-08-06 12:14:00', NULL),
(6, 'Accessories', 'Complete your outfit with must-have accessories — bags, belts, jewelry, and more to match your style.', 'accessories', NULL, 'active', NULL, 0, NULL, NULL, 0, '2025-08-06 12:14:28', '2025-08-06 12:14:28', NULL),
(7, 'T-Shirt for Men', NULL, 't-shirt-for-men', NULL, 'active', NULL, 0, NULL, NULL, 0, '2025-12-05 10:51:38', '2025-12-05 10:51:38', NULL),
(9, 'Lehenga', 'Women\'s Semi Stitched Net Lehenga Choli with Embroidered Pattern Unstitched Blouse Piece and Dupatta Set | Women\'s Lehenga Choli', 'lehenga', NULL, 'active', NULL, 0, NULL, NULL, 0, '2026-02-03 09:25:49', '2026-02-03 09:25:49', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `colors`
--

CREATE TABLE `colors` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `isActive` tinyint(1) DEFAULT 1,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  `sortOrder` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `colors`
--

INSERT INTO `colors` (`id`, `name`, `isActive`, `createdAt`, `updatedAt`, `sortOrder`) VALUES
(1, 'Eggplant', 1, '2025-08-01 10:21:14', '2025-08-08 15:52:09', 4),
(2, 'Mahogany', 1, '2025-08-01 15:57:43', '2025-08-01 16:09:14', 1),
(6, 'Black', 1, '2025-08-08 15:51:43', '2025-08-08 15:52:09', 2),
(7, 'Caribbean Green', 1, '2025-12-02 06:36:59', '2025-12-02 06:36:59', 5),
(8, 'Gray', 1, '2025-12-02 08:19:47', '2025-12-02 08:19:47', 6),
(10, '#000080', 1, '2025-12-16 04:19:18', '2025-12-24 05:32:59', 7),
(11, 'Titanium Gray', 1, '2025-12-24 05:32:59', '2025-12-24 05:33:20', 8),
(12, 'Titanium Silverblue', 1, '2025-12-24 05:33:20', '2026-02-03 11:37:43', 9),
(13, 'Yellow Orange', 1, '2026-02-03 11:37:43', '2026-02-03 11:37:43', 0);

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `orderNumber` varchar(255) NOT NULL,
  `userId` int(11) NOT NULL,
  `status` enum('pending','processing','shipped','delivered','cancelled','refunded','return_requested') DEFAULT 'pending',
  `subtotal` decimal(10,2) NOT NULL DEFAULT 0.00,
  `shipping` decimal(10,2) NOT NULL DEFAULT 0.00,
  `tax` decimal(10,2) NOT NULL DEFAULT 0.00,
  `discount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `total` decimal(10,2) NOT NULL DEFAULT 0.00,
  `paymentMethod` varchar(255) DEFAULT 'creditCard',
  `paymentStatus` enum('pending','paid','failed','refunded') DEFAULT 'pending',
  `shippingAddress` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`shippingAddress`)),
  `specialInstructions` text DEFAULT NULL,
  `couponCode` varchar(255) DEFAULT NULL,
  `orderDate` datetime NOT NULL,
  `deliveryDate` datetime DEFAULT NULL,
  `trackingNumber` varchar(255) DEFAULT NULL,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  `trackingLink` varchar(255) DEFAULT NULL,
  `expiresAt` datetime DEFAULT NULL,
  `stockReserved` tinyint(1) DEFAULT 0,
  `returnReason` varchar(255) DEFAULT NULL,
  `returnComments` text DEFAULT NULL,
  `isReturnDenied` tinyint(1) DEFAULT 0,
  `returnPhotos` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`returnPhotos`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `orderNumber`, `userId`, `status`, `subtotal`, `shipping`, `tax`, `discount`, `total`, `paymentMethod`, `paymentStatus`, `shippingAddress`, `specialInstructions`, `couponCode`, `orderDate`, `deliveryDate`, `trackingNumber`, `createdAt`, `updatedAt`, `trackingLink`, `expiresAt`, `stockReserved`, `returnReason`, `returnComments`, `isReturnDenied`, `returnPhotos`) VALUES
(1, 'NYR-764328997', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 09:49:24', NULL, NULL, '2025-12-24 09:49:24', '2025-12-24 09:49:24', NULL, NULL, 0, NULL, NULL, 0, NULL),
(2, 'NYR-860537726', 2, 'pending', 3.00, 50.00, 0.24, 0.00, 53.24, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 09:51:00', NULL, NULL, '2025-12-24 09:51:00', '2025-12-24 09:51:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(3, 'NYR-900570130', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 09:51:40', NULL, NULL, '2025-12-24 09:51:40', '2025-12-24 09:51:40', NULL, NULL, 0, NULL, NULL, 0, NULL),
(4, 'NYR-219502455', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 09:56:59', NULL, NULL, '2025-12-24 09:56:59', '2025-12-24 09:56:59', NULL, NULL, 0, NULL, NULL, 0, NULL),
(5, 'NYR-318584157', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 09:58:38', NULL, NULL, '2025-12-24 09:58:38', '2025-12-24 09:58:38', NULL, NULL, 0, NULL, NULL, 0, NULL),
(6, 'NYR-332674842', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 09:58:52', NULL, NULL, '2025-12-24 09:58:52', '2025-12-24 09:58:52', NULL, NULL, 0, NULL, NULL, 0, NULL),
(7, 'NYR-390257715', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 09:59:50', NULL, NULL, '2025-12-24 09:59:50', '2025-12-24 09:59:50', NULL, NULL, 0, NULL, NULL, 0, NULL),
(8, 'NYR-570948227', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 10:02:50', NULL, NULL, '2025-12-24 10:02:50', '2025-12-24 10:02:50', NULL, NULL, 0, NULL, NULL, 0, NULL),
(9, 'NYR-583608043', 2, 'pending', 299.00, 50.00, 23.92, 0.00, 372.92, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 10:03:03', NULL, NULL, '2025-12-24 10:03:03', '2025-12-24 10:03:03', NULL, NULL, 0, NULL, NULL, 0, NULL),
(10, 'NYR-632461336', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 10:03:52', NULL, NULL, '2025-12-24 10:03:52', '2025-12-24 10:03:52', NULL, NULL, 0, NULL, NULL, 0, NULL),
(11, 'NYR-660958718', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 10:04:20', NULL, NULL, '2025-12-24 10:04:20', '2025-12-24 10:04:20', NULL, NULL, 0, NULL, NULL, 0, NULL),
(12, 'NYR-079333747', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-24 12:07:59', NULL, NULL, '2025-12-24 12:07:59', '2025-12-24 12:07:59', NULL, NULL, 0, NULL, NULL, 0, NULL),
(13, 'NYR-450916349', 3, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Naruto Uzhumaki\",\"street\":\"ihgidhgjhd\",\"city\":\"fghdhftghf\",\"state\":\"gfhgfghfhn\",\"zip\":\"85845454\",\"country\":\"United States\",\"phone\":\"123456789\",\"type\":\"home\"}', '', NULL, '2025-12-24 12:47:30', NULL, NULL, '2025-12-24 12:47:30', '2025-12-24 12:47:30', NULL, NULL, 0, NULL, NULL, 0, NULL),
(14, 'NYR-467300635', 3, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Naruto Uzhumaki\",\"street\":\"ihgidhgjhd\",\"city\":\"fghdhftghf\",\"state\":\"gfhgfghfhn\",\"zip\":\"85845454\",\"country\":\"United States\",\"phone\":\"123456789\",\"type\":\"home\"}', '', NULL, '2025-12-24 12:47:47', NULL, NULL, '2025-12-24 12:47:47', '2025-12-24 12:47:47', NULL, NULL, 0, NULL, NULL, 0, NULL),
(15, 'NYR-476975816', 3, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Naruto Uzhumaki\",\"street\":\"ihgidhgjhd\",\"city\":\"fghdhftghf\",\"state\":\"gfhgfghfhn\",\"zip\":\"85845454\",\"country\":\"United States\",\"phone\":\"123456789\",\"type\":\"home\"}', '', NULL, '2025-12-24 12:47:56', NULL, NULL, '2025-12-24 12:47:56', '2025-12-24 12:47:56', NULL, NULL, 0, NULL, NULL, 0, NULL),
(16, 'NYR-779293291', 2, 'pending', 19.00, 50.00, 1.52, 0.00, 70.52, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-26 04:19:39', NULL, NULL, '2025-12-26 04:19:39', '2025-12-26 04:19:39', NULL, NULL, 0, NULL, NULL, 0, NULL),
(17, 'NYR-595899693', 2, 'pending', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Casual Denim\",\"street\":\"Tambaram\",\"city\":\"dgdg\",\"state\":\"dgd\",\"zip\":\"606201\",\"country\":\"Germany\",\"phone\":\"9677876445\",\"type\":\"work\"}', '', NULL, '2025-12-26 05:23:15', NULL, NULL, '2025-12-26 05:23:15', '2025-12-26 05:23:15', NULL, NULL, 0, NULL, NULL, 0, NULL),
(18, 'NYR-971182815', 2, 'cancelled', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'pending', '{\"name\":\"Jayam\",\"street\":\"Tambaram\",\"city\":\"tambaram\",\"state\":\"Chennai\",\"zip\":\"606201\",\"country\":\"India\",\"phone\":\"123456789\",\"type\":\"home\"}', '', NULL, '2025-12-26 05:29:31', NULL, NULL, '2025-12-26 05:29:31', '2025-12-26 09:53:36', NULL, NULL, 0, NULL, NULL, 0, NULL),
(19, 'NYR-015851071', 4, 'shipped', 299.00, 50.00, 23.92, 0.00, 372.92, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-01-27 23:03:35', '2026-01-27 23:03:35', '1234', '2026-01-27 23:03:35', '2026-01-27 23:13:47', 'http', NULL, 0, NULL, NULL, 0, NULL),
(20, 'NYR-520399793', 4, 'cancelled', 299.00, 50.00, 23.92, 0.00, 372.92, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-01-27 23:12:00', '2026-01-27 23:12:00', NULL, '2026-01-27 23:12:00', '2026-01-27 23:12:12', NULL, NULL, 0, NULL, NULL, 0, NULL),
(21, 'NYR-085619342', 4, 'processing', 299.00, 50.00, 23.92, 0.00, 372.92, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\",\"email\":\"admin@nyraa.com\"}', '', '', '2026-01-27 23:21:25', '2026-01-27 23:21:25', NULL, '2026-01-27 23:21:25', '2026-01-27 23:21:29', NULL, NULL, 0, NULL, NULL, 0, NULL),
(22, 'NYR-684000538', 4, 'processing', 1.00, 50.00, 0.08, 0.00, 51.08, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\",\"email\":\"admin@nyraa.com\"}', '', '', '2026-01-27 23:31:24', '2026-01-27 23:31:24', NULL, '2026-01-27 23:31:24', '2026-01-27 23:31:32', NULL, NULL, 0, NULL, NULL, 0, NULL),
(23, 'NYR-207205071', 4, 'cancelled', 485.00, 50.00, 38.80, 0.00, 573.80, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-01-27 23:40:07', '2026-01-27 23:40:07', NULL, '2026-01-27 23:40:07', '2026-01-27 23:40:19', NULL, NULL, 0, NULL, NULL, 0, NULL),
(24, 'NYR-968573880', 4, 'processing', 485.00, 50.00, 38.80, 0.00, 573.80, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 09:02:48', '2026-02-02 09:02:48', NULL, '2026-02-02 09:02:48', '2026-02-02 09:02:52', NULL, NULL, 0, NULL, NULL, 0, NULL),
(25, 'NYR-997343495', 4, 'processing', 485.00, 50.00, 38.80, 0.00, 573.80, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 09:03:17', '2026-02-02 09:03:17', NULL, '2026-02-02 09:03:17', '2026-02-02 09:05:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(26, 'NYR-522154576', 4, 'cancelled', 485.00, 50.00, 38.80, 0.00, 573.80, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 09:12:02', '2026-02-02 09:12:02', NULL, '2026-02-02 09:12:02', '2026-02-02 09:25:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(27, 'NYR-579823232', 4, 'cancelled', 485.00, 50.00, 38.80, 0.00, 573.80, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 09:12:59', '2026-02-02 09:12:59', NULL, '2026-02-02 09:12:59', '2026-02-02 09:25:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(28, 'NYR-604720126', 4, 'cancelled', 485.00, 50.00, 38.80, 0.00, 573.80, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 09:13:24', '2026-02-02 09:13:24', NULL, '2026-02-02 09:13:24', '2026-02-02 10:37:09', NULL, NULL, 0, NULL, NULL, 0, NULL),
(29, 'NYR-675007816', 4, 'cancelled', 239.00, 50.00, 19.12, 0.00, 308.12, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 09:14:35', '2026-02-02 09:14:35', NULL, '2026-02-02 09:14:35', '2026-02-02 09:25:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(30, 'NYR-678576662', 4, 'cancelled', 239.00, 50.00, 19.12, 0.00, 308.12, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 09:14:38', '2026-02-02 09:14:38', NULL, '2026-02-02 09:14:38', '2026-02-02 09:25:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(31, 'NYR-166785790', 4, 'processing', 200.00, 50.00, 16.00, 0.00, 266.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 09:22:46', '2026-02-02 09:22:46', NULL, '2026-02-02 09:22:46', '2026-02-02 09:22:48', NULL, NULL, 0, NULL, NULL, 0, NULL),
(32, 'NYR-472783739', 4, 'cancelled', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 09:27:52', '2026-02-02 09:27:52', NULL, '2026-02-02 09:27:52', '2026-02-02 09:40:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(33, 'NYR-677810084', 4, 'cancelled', 485.00, 50.00, 38.80, 0.00, 573.80, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 10:04:37', '2026-02-02 10:04:37', NULL, '2026-02-02 10:04:37', '2026-02-02 10:15:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(34, 'NYR-736739038', 4, 'processing', 239.00, 50.00, 19.12, 0.00, 308.12, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 10:05:36', '2026-02-02 10:05:36', NULL, '2026-02-02 10:05:36', '2026-02-02 10:05:37', NULL, NULL, 0, NULL, NULL, 0, NULL),
(35, 'NYR-044528299', 4, 'processing', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 10:10:44', '2026-02-02 10:10:44', NULL, '2026-02-02 10:10:44', '2026-02-02 10:10:52', NULL, NULL, 0, NULL, NULL, 0, NULL),
(36, 'NYR-113322463', 4, 'shipped', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 10:11:53', '2026-02-02 10:11:53', '1234', '2026-02-02 10:11:53', '2026-02-03 08:41:09', 'http', NULL, 0, NULL, NULL, 0, NULL),
(37, 'NYR-166539508', 4, 'refunded', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 10:12:46', '2026-02-02 06:18:45', '1234', '2026-02-02 10:12:46', '2026-02-02 06:59:38', 'http', NULL, 0, 'wrong_item', 'ssss', 0, NULL),
(38, 'NYR-432653627', 4, 'refunded', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 10:17:12', '2026-02-02 06:50:05', '1344', '2026-02-02 10:17:12', '2026-02-03 08:25:16', 'http', NULL, 0, 'defective', 'None', 0, '[\"uploads/returns/1770103804827-874958338-amazon7.jpg\"]'),
(39, 'NYR-677451564', 4, 'refunded', 239.00, 50.00, 19.12, 0.00, 308.12, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 10:37:57', '2026-02-02 06:18:43', '1234', '2026-02-02 10:37:57', '2026-02-02 06:31:15', 'http', NULL, 0, 'wrong_item', 'None', 0, NULL),
(40, 'NYR-262326262', 4, 'delivered', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 10:47:42', '2026-02-03 08:27:02', '1234', '2026-02-02 10:47:42', '2026-02-03 08:27:02', 'http', NULL, 0, 'defective', 'kgiuygiubio', 1, NULL),
(45, 'NYR-716488211', 4, 'processing', 485.00, 50.00, 38.80, 0.00, 573.80, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 06:28:36', '2026-02-02 06:28:36', NULL, '2026-02-02 06:28:36', '2026-02-02 06:28:37', NULL, NULL, 0, NULL, NULL, 0, NULL),
(46, 'NYR-949852865', 4, 'delivered', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 06:32:29', '2026-02-02 06:33:58', '123', '2026-02-02 06:32:29', '2026-02-02 06:33:58', 'http', NULL, 0, NULL, NULL, 0, NULL),
(47, 'NYR-991236401', 4, 'delivered', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 06:33:11', '2026-02-02 06:33:56', '1234', '2026-02-02 06:33:11', '2026-02-02 06:33:56', 'http', NULL, 0, NULL, NULL, 0, NULL),
(48, 'NYR-108504812', 4, 'shipped', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 06:35:08', '2026-02-02 06:35:08', '12345', '2026-02-02 06:35:08', '2026-02-02 06:37:12', 'http', NULL, 0, NULL, NULL, 0, NULL),
(49, 'NYR-134804802', 4, 'shipped', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 06:35:34', '2026-02-02 06:35:34', '123', '2026-02-02 06:35:34', '2026-02-02 06:36:58', 'http', NULL, 0, NULL, NULL, 0, NULL),
(50, 'NYR-639219553', 4, 'delivered', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 06:43:59', '2026-02-02 07:09:14', '212332', '2026-02-02 06:43:59', '2026-02-02 07:09:14', 'http', NULL, 0, NULL, NULL, 0, NULL),
(51, 'NYR-065157727', 4, 'delivered', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-02 07:07:45', '2026-02-02 07:08:35', '12334', '2026-02-02 07:07:45', '2026-02-02 07:08:35', 'http', NULL, 0, NULL, NULL, 0, NULL),
(52, 'NYR-009732724', 4, 'refunded', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-03 07:16:49', '2026-02-03 07:17:51', '1234', '2026-02-03 07:16:49', '2026-02-03 07:29:38', 'http', NULL, 0, 'defective', 'None', 0, '[\"uploads/returns/1770103312429-801159882-amazon4.jpg\"]'),
(53, 'NYR-952996404', 4, 'cancelled', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-03 09:12:32', '2026-02-03 09:12:32', NULL, '2026-02-03 09:12:32', '2026-02-03 09:25:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(54, 'NYR-025038101', 4, 'processing', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-03 09:13:45', '2026-02-03 09:13:45', NULL, '2026-02-03 09:13:45', '2026-02-03 09:13:46', NULL, NULL, 0, NULL, NULL, 0, NULL),
(55, 'NYR-113882823', 4, 'cancelled', 1000.00, 0.00, 80.00, 0.00, 1080.00, 'creditCard', 'failed', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-03 10:21:53', '2026-02-03 10:21:53', NULL, '2026-02-03 10:21:53', '2026-02-03 10:35:00', NULL, NULL, 0, NULL, NULL, 0, NULL),
(56, 'NYR-270568833', 4, 'processing', 3500.00, 0.00, 280.00, 0.00, 3780.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-03 11:14:30', '2026-02-03 11:14:30', NULL, '2026-02-03 11:14:30', '2026-02-03 11:14:32', NULL, NULL, 0, NULL, NULL, 0, NULL),
(57, 'NYR-288630312', 4, 'processing', 2000.00, 0.00, 160.00, 0.00, 2160.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-03 11:31:28', '2026-02-03 11:31:28', NULL, '2026-02-03 11:31:28', '2026-02-03 11:31:29', NULL, NULL, 0, NULL, NULL, 0, NULL),
(58, 'NYR-317929555', 4, 'processing', 3000.00, 0.00, 240.00, 0.00, 3240.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-04 05:51:57', '2026-02-04 05:51:57', NULL, '2026-02-04 05:51:57', '2026-02-04 05:51:58', NULL, NULL, 0, NULL, NULL, 0, NULL),
(59, 'NYR-343217036', 4, 'return_requested', 3000.00, 0.00, 240.00, 0.00, 3240.00, 'creditCard', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-04 05:52:23', '2026-02-04 05:59:19', '1234', '2026-02-04 05:52:23', '2026-02-04 05:59:51', 'http', NULL, 0, 'defective', 'difictive', 0, '[\"uploads/returns/1770184791797-286668467-LLL1.jpg\"]'),
(60, 'NYR-635738065', 4, 'processing', 3000.00, 0.00, 240.00, 0.00, 3240.00, 'cashOnDelivery', 'paid', '{\"name\":\"zuabior\",\"street\":\"ljhnuohno\",\"city\":\"tenkasi\",\"state\":\"tamilnadu\",\"zip\":\"627811\",\"country\":\"Japan\",\"phone\":\"08610071717\",\"type\":\"home\"}', NULL, NULL, '2026-02-04 06:30:35', '2026-02-04 06:30:35', NULL, '2026-02-04 06:30:35', '2026-02-04 06:30:37', NULL, NULL, 0, NULL, NULL, 0, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` int(11) NOT NULL,
  `orderId` int(11) NOT NULL,
  `productId` bigint(20) UNSIGNED NOT NULL,
  `productName` varchar(255) NOT NULL,
  `productImage` varchar(255) DEFAULT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `price` decimal(10,2) NOT NULL,
  `originalPrice` decimal(10,2) DEFAULT NULL,
  `variant` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`variant`)),
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `orderId`, `productId`, `productName`, `productImage`, `quantity`, `price`, `originalPrice`, `variant`, `createdAt`, `updatedAt`) VALUES
(23, 23, 3, 'Unisex Bomber Jacket With Zip Closure', 'http://localhost:5000/uploads/variants/41D3lmTHuNL.jpg', 1, 485.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-01-27 23:40:07', '2026-01-27 23:40:07'),
(24, 24, 3, 'Unisex Bomber Jacket With Zip Closure', 'http://localhost:5000/uploads/variants/41D3lmTHuNL.jpg', 1, 485.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-02 09:02:48', '2026-02-02 09:02:48'),
(25, 25, 3, 'Unisex Bomber Jacket With Zip Closure', 'http://localhost:5000/uploads/variants/41D3lmTHuNL.jpg', 1, 485.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-02 09:03:17', '2026-02-02 09:03:17'),
(26, 26, 3, 'Unisex Bomber Jacket With Zip Closure', 'http://localhost:5000/uploads/variants/41D3lmTHuNL.jpg', 1, 485.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-02 09:12:02', '2026-02-02 09:12:02'),
(27, 27, 3, 'Unisex Bomber Jacket With Zip Closure', 'http://localhost:5000/uploads/variants/41D3lmTHuNL.jpg', 1, 485.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-02 09:12:59', '2026-02-02 09:12:59'),
(28, 28, 3, 'Unisex Bomber Jacket With Zip Closure', 'http://localhost:5000/uploads/variants/41D3lmTHuNL.jpg', 1, 485.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-02 09:13:24', '2026-02-02 09:13:24'),
(29, 29, 4, 'University Trendz Modern PU Leather Brown Wrap Multi Layer Bracelet for Mens and Boys (Set of 6)', 'http://localhost:5000/uploads/variants/61S3zNmf4tL._SY500_.jpg', 1, 239.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-02 09:14:35', '2026-02-02 09:14:35'),
(30, 30, 4, 'University Trendz Modern PU Leather Brown Wrap Multi Layer Bracelet for Mens and Boys (Set of 6)', 'http://localhost:5000/uploads/variants/61S3zNmf4tL._SY500_.jpg', 1, 239.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-02 09:14:38', '2026-02-02 09:14:38'),
(32, 32, 10, 'zubair', 'http://localhost:5000/uploads/variants/amazon3.jpg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-02 09:27:52', '2026-02-02 09:27:52'),
(33, 33, 3, 'Unisex Bomber Jacket With Zip Closure', 'http://localhost:5000/uploads/variants/41D3lmTHuNL.jpg', 1, 485.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-02 10:04:37', '2026-02-02 10:04:37'),
(34, 34, 4, 'University Trendz Modern PU Leather Brown Wrap Multi Layer Bracelet for Mens and Boys (Set of 6)', 'http://localhost:5000/uploads/variants/61S3zNmf4tL._SY500_.jpg', 1, 239.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-02 10:05:36', '2026-02-02 10:05:36'),
(35, 35, 12, 'top', '/placeholder.svg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"30\\\"}\"', '2026-02-02 10:10:44', '2026-02-02 10:10:44'),
(36, 36, 12, 'top', '/placeholder.svg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"30\\\"}\"', '2026-02-02 10:11:53', '2026-02-02 10:11:53'),
(37, 37, 10, 'zubair', 'http://localhost:5000/uploads/variants/amazon3.jpg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-02 10:12:46', '2026-02-02 10:12:46'),
(38, 38, 12, 'top', '/placeholder.svg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"30\\\"}\"', '2026-02-02 10:17:12', '2026-02-02 10:17:12'),
(39, 39, 4, 'University Trendz Modern PU Leather Brown Wrap Multi Layer Bracelet for Mens and Boys (Set of 6)', 'http://localhost:5000/uploads/variants/61S3zNmf4tL._SY500_.jpg', 1, 239.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-02 10:37:57', '2026-02-02 10:37:57'),
(40, 40, 13, 'Van Heusen Men 100% Combed Cotton Loose Athleisure Polo T-Shirt - - Antiviral, Ultra Soft, Short Sleeve', 'http://localhost:5000/uploads/variants/amazon4.jpg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Eggplant\\\",\\\"size\\\":\\\"30\\\"}\"', '2026-02-02 10:47:42', '2026-02-02 10:47:42'),
(45, 45, 3, 'Unisex Bomber Jacket With Zip Closure', 'http://localhost:5000/uploads/variants/41D3lmTHuNL.jpg', 1, 485.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-02 06:28:36', '2026-02-02 06:28:36'),
(46, 46, 14, 'skirt', 'http://localhost:5000/uploads/variants/amazon5.jpg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"32\\\"}\"', '2026-02-02 06:32:29', '2026-02-02 06:32:29'),
(47, 47, 10, 'zubair', 'http://localhost:5000/uploads/variants/amazon3.jpg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-02 06:33:11', '2026-02-02 06:33:11'),
(48, 48, 12, 'top', '/placeholder.svg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"30\\\"}\"', '2026-02-02 06:35:08', '2026-02-02 06:35:08'),
(49, 49, 14, 'skirt', '/placeholder.svg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"32\\\"}\"', '2026-02-02 06:35:34', '2026-02-02 06:35:34'),
(50, 50, 13, 'Van Heusen Men 100% Combed Cotton Loose Athleisure Polo T-Shirt - - Antiviral, Ultra Soft, Short Sleeve', 'http://localhost:5000/uploads/variants/amazon4.jpg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Eggplant\\\",\\\"size\\\":\\\"30\\\"}\"', '2026-02-02 06:43:59', '2026-02-02 06:43:59'),
(51, 51, 14, 'skirt', '/placeholder.svg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"32\\\"}\"', '2026-02-02 07:07:45', '2026-02-02 07:07:45'),
(52, 52, 13, 'Van Heusen Men 100% Combed Cotton Loose Athleisure Polo T-Shirt - - Antiviral, Ultra Soft, Short Sleeve', 'http://localhost:5000/uploads/variants/amazon4.jpg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Eggplant\\\",\\\"size\\\":\\\"30\\\"}\"', '2026-02-03 07:16:49', '2026-02-03 07:16:49'),
(53, 53, 10, 'zubair', '/placeholder.svg?height=80&width=80&text=Product', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-03 09:12:33', '2026-02-03 09:12:33'),
(54, 54, 10, 'zubair', '/placeholder.svg?height=80&width=80&text=Product', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-03 09:13:45', '2026-02-03 09:13:45'),
(55, 55, 14, 'skirt', 'http://localhost:5000/uploads/variants/amazon5.jpg', 1, 1000.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"32\\\"}\"', '2026-02-03 10:21:53', '2026-02-03 10:21:53'),
(56, 56, 15, 'Lehenga Choli ', 'http://localhost:5000/uploads/variants/L1.jpg', 1, 3500.00, NULL, '\"{\\\"color\\\":\\\"Caribbean Green\\\",\\\"size\\\":\\\"M\\\"}\"', '2026-02-03 11:14:30', '2026-02-03 11:14:30'),
(57, 57, 14, 'skirt', 'http://localhost:5000/uploads/variants/amazon5.jpg', 1, 2000.00, NULL, '\"{\\\"color\\\":\\\"Gray\\\",\\\"size\\\":\\\"32\\\"}\"', '2026-02-03 11:31:28', '2026-02-03 11:31:28'),
(58, 58, 16, 'top', 'http://localhost:5000/uploads/variants/amazon7.jpg', 1, 3000.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-04 05:51:57', '2026-02-04 05:51:57'),
(59, 59, 16, 'top', 'http://localhost:5000/uploads/variants/amazon7.jpg', 1, 3000.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-04 05:52:23', '2026-02-04 05:52:23'),
(60, 60, 16, 'top', 'http://localhost:5000/uploads/variants/amazon7.jpg', 1, 3000.00, NULL, '\"{\\\"color\\\":\\\"Black\\\",\\\"size\\\":\\\"S\\\"}\"', '2026-02-04 06:30:35', '2026-02-04 06:30:35');

-- --------------------------------------------------------

--
-- Table structure for table `order_status_history`
--

CREATE TABLE `order_status_history` (
  `id` int(11) NOT NULL,
  `orderId` int(11) NOT NULL,
  `status` enum('pending','confirmed','processing','shipped','delivered','cancelled','refunded') NOT NULL,
  `comment` text DEFAULT NULL,
  `changedBy` varchar(255) DEFAULT 'system',
  `changedAt` datetime NOT NULL,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `order_status_history`
--

INSERT INTO `order_status_history` (`id`, `orderId`, `status`, `comment`, `changedBy`, `changedAt`, `createdAt`, `updatedAt`) VALUES
(31, 1, 'pending', 'Order created', 'system', '2025-12-24 09:49:24', '2025-12-24 09:49:24', '2025-12-24 09:49:24'),
(32, 2, 'pending', 'Order created', 'system', '2025-12-24 09:51:00', '2025-12-24 09:51:00', '2025-12-24 09:51:00'),
(33, 3, 'pending', 'Order created', 'system', '2025-12-24 09:51:40', '2025-12-24 09:51:40', '2025-12-24 09:51:40'),
(34, 4, 'pending', 'Order created', 'system', '2025-12-24 09:56:59', '2025-12-24 09:56:59', '2025-12-24 09:56:59'),
(35, 5, 'pending', 'Order created', 'system', '2025-12-24 09:58:38', '2025-12-24 09:58:38', '2025-12-24 09:58:38'),
(36, 6, 'pending', 'Order created', 'system', '2025-12-24 09:58:52', '2025-12-24 09:58:52', '2025-12-24 09:58:52'),
(37, 7, 'pending', 'Order created', 'system', '2025-12-24 09:59:50', '2025-12-24 09:59:50', '2025-12-24 09:59:50'),
(38, 8, 'pending', 'Order created', 'system', '2025-12-24 10:02:51', '2025-12-24 10:02:51', '2025-12-24 10:02:51'),
(39, 9, 'pending', 'Order created', 'system', '2025-12-24 10:03:03', '2025-12-24 10:03:03', '2025-12-24 10:03:03'),
(40, 10, 'pending', 'Order created', 'system', '2025-12-24 10:03:52', '2025-12-24 10:03:52', '2025-12-24 10:03:52'),
(41, 11, 'pending', 'Order created', 'system', '2025-12-24 10:04:20', '2025-12-24 10:04:20', '2025-12-24 10:04:20'),
(42, 12, 'pending', 'Order created', 'system', '2025-12-24 12:07:59', '2025-12-24 12:07:59', '2025-12-24 12:07:59'),
(43, 13, 'pending', 'Order created', 'system', '2025-12-24 12:47:30', '2025-12-24 12:47:30', '2025-12-24 12:47:30'),
(44, 14, 'pending', 'Order created', 'system', '2025-12-24 12:47:47', '2025-12-24 12:47:47', '2025-12-24 12:47:47'),
(45, 15, 'pending', 'Order created', 'system', '2025-12-24 12:47:56', '2025-12-24 12:47:56', '2025-12-24 12:47:56'),
(46, 16, 'pending', 'Order created', 'system', '2025-12-26 04:19:39', '2025-12-26 04:19:39', '2025-12-26 04:19:39'),
(47, 17, 'pending', 'Order created', 'system', '2025-12-26 05:23:16', '2025-12-26 05:23:16', '2025-12-26 05:23:16'),
(48, 18, 'pending', 'Order created', 'system', '2025-12-26 05:29:31', '2025-12-26 05:29:31', '2025-12-26 05:29:31'),
(49, 18, 'cancelled', 'Status updated to cancelled', 'admin', '2025-12-26 09:53:36', '2025-12-26 09:53:36', '2025-12-26 09:53:36'),
(50, 19, 'shipped', 'Status updated to shipped', 'admin', '2026-01-27 23:13:47', '2026-01-27 23:13:47', '2026-01-27 23:13:47'),
(51, 37, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 10:25:54', '2026-02-02 10:25:54', '2026-02-02 10:25:54'),
(52, 38, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 10:30:08', '2026-02-02 10:30:08', '2026-02-02 10:30:08'),
(53, 28, 'cancelled', 'Cancelled by customer', 'jayamwebbo6@gmail.com', '2026-02-02 10:37:10', '2026-02-02 10:37:10', '2026-02-02 10:37:10'),
(65, 39, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 06:18:39', '2026-02-02 06:18:39', '2026-02-02 06:18:39'),
(66, 38, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 06:18:42', '2026-02-02 06:18:42', '2026-02-02 06:18:42'),
(67, 39, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 06:18:43', '2026-02-02 06:18:43', '2026-02-02 06:18:43'),
(68, 37, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 06:18:45', '2026-02-02 06:18:45', '2026-02-02 06:18:45'),
(70, 39, '', 'Return requested. Reason: wrong_item. Comments: None', 'jayamwebbo6@gmail.com', '2026-02-02 06:30:56', '2026-02-02 06:30:56', '2026-02-02 06:30:56'),
(71, 39, 'refunded', 'Status updated to refunded', 'admin', '2026-02-02 06:31:15', '2026-02-02 06:31:15', '2026-02-02 06:31:15'),
(72, 38, '', 'Return requested. Reason: defective. Comments: None', 'jayamwebbo6@gmail.com', '2026-02-02 06:31:39', '2026-02-02 06:31:39', '2026-02-02 06:31:39'),
(73, 46, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 06:33:40', '2026-02-02 06:33:40', '2026-02-02 06:33:40'),
(74, 47, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 06:33:53', '2026-02-02 06:33:53', '2026-02-02 06:33:53'),
(75, 47, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 06:33:56', '2026-02-02 06:33:56', '2026-02-02 06:33:56'),
(76, 46, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 06:33:58', '2026-02-02 06:33:58', '2026-02-02 06:33:58'),
(77, 38, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 06:34:16', '2026-02-02 06:34:16', '2026-02-02 06:34:16'),
(78, 49, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 06:36:58', '2026-02-02 06:36:58', '2026-02-02 06:36:58'),
(79, 48, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 06:37:12', '2026-02-02 06:37:12', '2026-02-02 06:37:12'),
(80, 38, '', 'Return requested. Reason: defective. Comments: waste', 'jayamwebbo6@gmail.com', '2026-02-02 06:41:49', '2026-02-02 06:41:49', '2026-02-02 06:41:49'),
(81, 38, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 06:42:26', '2026-02-02 06:42:26', '2026-02-02 06:42:26'),
(82, 40, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 06:48:41', '2026-02-02 06:48:41', '2026-02-02 06:48:41'),
(83, 38, '', 'Return requested. Reason: wrong_item. Comments: None', 'jayamwebbo6@gmail.com', '2026-02-02 06:49:21', '2026-02-02 06:49:21', '2026-02-02 06:49:21'),
(84, 38, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 06:50:05', '2026-02-02 06:50:05', '2026-02-02 06:50:05'),
(85, 37, '', 'Return requested. Reason: wrong_item. Comments: ssss', 'jayamwebbo6@gmail.com', '2026-02-02 06:58:10', '2026-02-02 06:58:10', '2026-02-02 06:58:10'),
(86, 37, 'refunded', 'Status updated to refunded', 'admin', '2026-02-02 06:59:38', '2026-02-02 06:59:38', '2026-02-02 06:59:38'),
(87, 40, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 07:02:08', '2026-02-02 07:02:08', '2026-02-02 07:02:08'),
(88, 40, '', 'Return requested. Reason: defective. Comments: waste product', 'jayamwebbo6@gmail.com', '2026-02-02 07:02:32', '2026-02-02 07:02:32', '2026-02-02 07:02:32'),
(89, 40, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 07:02:48', '2026-02-02 07:02:48', '2026-02-02 07:02:48'),
(90, 51, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 07:08:20', '2026-02-02 07:08:20', '2026-02-02 07:08:20'),
(91, 50, 'shipped', 'Status updated to shipped', 'admin', '2026-02-02 07:08:31', '2026-02-02 07:08:31', '2026-02-02 07:08:31'),
(92, 51, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 07:08:35', '2026-02-02 07:08:35', '2026-02-02 07:08:35'),
(93, 50, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 07:09:14', '2026-02-02 07:09:14', '2026-02-02 07:09:14'),
(94, 40, '', 'Return requested. Reason: defective. Comments: kgiuygiubio', 'jayamwebbo6@gmail.com', '2026-02-02 07:09:46', '2026-02-02 07:09:46', '2026-02-02 07:09:46'),
(95, 40, 'delivered', 'Status updated to delivered', 'admin', '2026-02-02 07:10:20', '2026-02-02 07:10:20', '2026-02-02 07:10:20'),
(96, 52, 'shipped', 'Status updated to shipped', 'admin', '2026-02-03 07:17:21', '2026-02-03 07:17:21', '2026-02-03 07:17:21'),
(97, 52, 'delivered', 'Status updated to delivered', 'admin', '2026-02-03 07:17:51', '2026-02-03 07:17:51', '2026-02-03 07:17:51'),
(98, 52, '', 'Return requested. Reason: defective. Comments: None', 'jayamwebbo6@gmail.com', '2026-02-03 07:21:52', '2026-02-03 07:21:52', '2026-02-03 07:21:52'),
(99, 52, 'refunded', 'Status updated to refunded', 'admin', '2026-02-03 07:29:38', '2026-02-03 07:29:38', '2026-02-03 07:29:38'),
(100, 38, '', 'Return requested. Reason: defective. Comments: None', 'jayamwebbo6@gmail.com', '2026-02-03 07:30:04', '2026-02-03 07:30:04', '2026-02-03 07:30:04'),
(101, 38, 'refunded', 'Status updated to refunded', 'admin', '2026-02-03 08:25:16', '2026-02-03 08:25:16', '2026-02-03 08:25:16'),
(102, 40, '', 'Status updated to return_requested', 'admin', '2026-02-03 08:26:58', '2026-02-03 08:26:58', '2026-02-03 08:26:58'),
(103, 40, 'delivered', 'Status updated to delivered', 'admin', '2026-02-03 08:27:02', '2026-02-03 08:27:02', '2026-02-03 08:27:02'),
(104, 36, 'shipped', 'Status updated to shipped', 'admin', '2026-02-03 08:41:09', '2026-02-03 08:41:09', '2026-02-03 08:41:09'),
(105, 59, 'shipped', 'Status updated to shipped', 'admin', '2026-02-04 05:59:09', '2026-02-04 05:59:09', '2026-02-04 05:59:09'),
(106, 59, 'delivered', 'Status updated to delivered', 'admin', '2026-02-04 05:59:19', '2026-02-04 05:59:19', '2026-02-04 05:59:19'),
(107, 59, '', 'Return requested. Reason: defective. Comments: difictive', 'jayamwebbo6@gmail.com', '2026-02-04 05:59:51', '2026-02-04 05:59:51', '2026-02-04 05:59:51');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `shortDescription` varchar(500) DEFAULT NULL,
  `slug` varchar(255) NOT NULL,
  `discount` int(11) DEFAULT 0,
  `categoryId` bigint(20) UNSIGNED DEFAULT NULL,
  `brand` varchar(255) DEFAULT NULL,
  `tags` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`tags`)),
  `images` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`images`)),
  `material` varchar(255) DEFAULT NULL,
  `style` varchar(255) DEFAULT NULL,
  `weight` decimal(8,2) DEFAULT NULL,
  `dimensions` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`dimensions`)),
  `stock` int(11) DEFAULT 0,
  `lowStockThreshold` int(11) DEFAULT 10,
  `availability` enum('in_stock','out_of_stock','pre_order','discontinued') DEFAULT 'in_stock',
  `status` enum('active','inactive','draft') DEFAULT 'active',
  `featured` tinyint(1) DEFAULT 0,
  `rating` decimal(3,2) DEFAULT 0.00,
  `reviewCount` int(11) DEFAULT 0,
  `seoTitle` varchar(255) DEFAULT NULL,
  `seoDescription` text DEFAULT NULL,
  `metaKeywords` varchar(255) DEFAULT NULL,
  `variants` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`variants`)),
  `specifications` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`specifications`)),
  `shippingInfo` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`shippingInfo`)),
  `warranty` varchar(255) DEFAULT NULL,
  `returnPolicy` text DEFAULT NULL,
  `viewCount` int(11) DEFAULT 0,
  `salesCount` int(11) DEFAULT 0,
  `lastStockUpdate` datetime DEFAULT NULL,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  `cat_slug` varchar(255) DEFAULT NULL,
  `reservedStock` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`reservedStock`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `name`, `description`, `shortDescription`, `slug`, `discount`, `categoryId`, `brand`, `tags`, `images`, `material`, `style`, `weight`, `dimensions`, `stock`, `lowStockThreshold`, `availability`, `status`, `featured`, `rating`, `reviewCount`, `seoTitle`, `seoDescription`, `metaKeywords`, `variants`, `specifications`, `shippingInfo`, `warranty`, `returnPolicy`, `viewCount`, `salesCount`, `lastStockUpdate`, `createdAt`, `updatedAt`, `cat_slug`, `reservedStock`) VALUES
(3, 'Unisex Bomber Jacket With Zip Closure', 'Casual Winter Wear\r\nOutdoor Adventures\r\nTwin Utility Pockets\r\nComfortable to Wear\r\nBody Friendly', NULL, 'unisex-bomber-jacket-with-zip-closure', 0, 4, 'Gimco', '\"\"', NULL, 'Polyster', NULL, NULL, NULL, 0, 10, 'in_stock', 'active', 0, 0.00, 0, '', '', '', '[{\"color\":\"Gray\",\"size\":\"S\",\"type\":\"Polyester \",\"price\":\"485\",\"originalPrice\":\"999\",\"quantity\":2,\"images\":[\"uploads/variants/41D3lmTHuNL.jpg\",\"uploads/variants/413tfaGakIL._SY679_.jpg\",\"uploads/variants/51u4y8VoP2L._SY679_.jpg\"]}]', '[{\"Fabric\":\"Polyster\"}]', NULL, NULL, NULL, 73, 1, NULL, '2025-12-15 10:08:49', '2026-02-04 09:08:55', '-jackets', NULL),
(4, 'University Trendz Modern PU Leather Brown Wrap Multi Layer Bracelet for Mens and Boys (Set of 6)', 'Quality: Top and fine quality material and construction with classic design. These bracelets always get compliments\r\nMake: Handcrafted with black genuine leather in dual strand that can be rolled around the wrist as per your style\r\nVersatility: It can wear when you are working, sporting and you can also wear it in casual, the classic style of the bracelet makes it perfect for stacking with other bracelets as well\r\nSecurity: It is a high wide style bracelet and It secures with a belt, so it will safely stay on your wrist while you wear\r\nPerfect Gift and daily Wear: A must have accessory for any wardrobe. Classic Design, Stylish & Delicate for Everyday Wear. It is also the best gift for Him, Boyfriend, Brother, Husband or to Dad.', NULL, 'university-trendz-modern-pu-leather-brown-wrap-multi-layer-bracelet-for-mens-and-boys-set-of-6', 0, 6, 'Visit the University Trendz Store', '\"\"', NULL, 'Leather', NULL, NULL, NULL, 0, 10, 'in_stock', 'active', 0, 0.00, 0, 'Activewear & Accessories Spotlight', 'Quality: Top and fine quality material and construction with classic design. These bracelets always get compliments\r\nMake: Handcrafted with black genuine leather in dual strand that can be rolled around the wrist as per your style\r\nVersatility: It can wear when you are working, sporting and you can also wear it in casual, the classic style of the bracelet makes it perfect for stacking with other bracelets as well\r\nSecurity: It is a high wide style bracelet and It secures with a belt, so it will safely stay on your wrist while you wear\r\nPerfect Gift and daily Wear: A must have accessory for any wardrobe. Classic Design, Stylish & Delicate for Everyday Wear. It is also the best gift for Him, Boyfriend, Brother, Husband or to Dad.', '', '[{\"color\":\"Black\",\"size\":\"M\",\"type\":\"Leather\",\"price\":\"239\",\"originalPrice\":\"999\",\"quantity\":4,\"images\":[\"uploads/variants/61S3zNmf4tL._SY500_.jpg\",\"uploads/variants/61APTOBHkXL._SY500_.jpg\",\"uploads/variants/618GzGVpmpL._SY500_.jpg\",\"uploads/variants/61woOK20OAL._SY500_.jpg\"]}]', '[{\"Fabric\":\"Leather\"},{\"Fabric\":\"Cotton cbncn\"},{\"Fabric\":\"poyter\"}]', NULL, NULL, NULL, 99, 0, NULL, '2025-12-16 04:25:09', '2026-02-04 08:46:02', 'accessories', NULL),
(10, 'zubair', '', NULL, 'zubair', 0, 7, 'Visit the University Trendz Store', '\"\"', NULL, 'Polyster', NULL, NULL, NULL, 0, 10, 'in_stock', 'active', 0, 0.00, 0, '', '', '', '[{\"color\":\"Black\",\"size\":\"M\",\"type\":\"Polyester \",\"price\":2000,\"originalPrice\":1000,\"quantity\":7,\"images\":[\"uploads/variants/amazon3.jpg\"]}]', '[{\"Fabric\":\"cotten\"}]', NULL, NULL, NULL, 21, 0, NULL, '2026-02-02 09:27:45', '2026-02-04 08:20:48', 't-shirt-for-men', '{}'),
(12, 'top', '', NULL, 'top', 0, 2, 'Lymio Store', '\"\"', NULL, 'Polyester', NULL, NULL, NULL, 0, 10, 'in_stock', 'active', 0, 0.00, 0, '', '', '', '[{\"color\":\"Gray\",\"size\":\"30\",\"type\":\"Polyester \",\"price\":2000,\"originalPrice\":1000,\"quantity\":4,\"images\":[\"uploads/variants/amazon6.jpg\"]}]', '[{\"Fabric\":\"cotten\"}]', NULL, NULL, NULL, 17, 0, NULL, '2026-02-02 10:09:32', '2026-02-04 08:42:28', 'skirts', '{}'),
(13, 'Van Heusen Men 100% Combed Cotton Loose Athleisure Polo T-Shirt - - Antiviral, Ultra Soft, Short Sleeve', '', NULL, 'van-heusen-men-100-combed-cotton-loose-athleisure-polo-t-shirt-antiviral-ultra-soft-short-sleeve', 0, 7, 'Gimco', '\"\"', NULL, '', NULL, NULL, NULL, 0, 10, 'in_stock', 'active', 0, 0.00, 0, '', '', '', '[{\"color\":\"Eggplant\",\"size\":\"30\",\"type\":\"Polyester \",\"price\":2000,\"originalPrice\":1000,\"quantity\":17,\"images\":[\"uploads/variants/amazon4.jpg\"]}]', '[{\"Fabric\":\"cotten\"}]', NULL, NULL, NULL, 16, 0, NULL, '2026-02-02 10:47:23', '2026-02-04 08:58:02', 't-shirt-for-men', '{}'),
(14, 'skirt', 'skirts', NULL, 'skirt', 0, 2, 'nike', '\"\"', NULL, 'Leather', NULL, NULL, NULL, 0, 10, 'in_stock', 'active', 0, 0.00, 0, '', '', '', '[{\"color\":\"Gray\",\"size\":\"32\",\"type\":\"Cotton\",\"price\":2000,\"originalPrice\":1000,\"quantity\":5,\"images\":[\"uploads/variants/amazon5.jpg\"]}]', '[{\"Fabric\":\"cotten\"}]', NULL, NULL, NULL, 22, 0, NULL, '2026-02-02 12:01:26', '2026-02-04 09:09:00', 'skirts', '{}'),
(15, 'Lehenga Choli ', 'Women\'s Semi Stitched Net Lehenga Choli with Embroidered Pattern Unstitched Blouse Piece and Dupatta Set | Women\'s Lehenga Choli', NULL, 'lehenga-choli-', 0, 9, 'SATVASHIV', '\"\"', NULL, 'Net', NULL, NULL, NULL, 0, 10, 'in_stock', 'active', 0, 0.00, 0, 'BEST OF COMFORT AND STYLE', 'BEST OF COMFORT AND STYLE: Made from Aliyacut Choli And Lehenga Vichitra Silk material Solid With Heavy Hand Work And New Style V-Neck A Front-Slit 3 Piece Lehenga,Choli With Net Dupatta Set. this Skirt,Crop Top And Dupatta for women is designed to comfort all day long. The fabric is helping you keep cool and dry during summer.\r\n3 piece Set : Our women’s Set features the Lehenga,Choli With Dupatta Set And Haldi Ceremony For Women\'s Latest design. The sleeves are Butterfly Sleeves emanating from an Available in multiple sizes And New Style Set.\r\nSTAND OUT FROM THE REST: Keeping in mind the latest fashion trends, this designer Kurti is made to help you make a bold fashion statement. The solid Orange Lehenga,Aliyacut Choli With Dupatta dress for women\'s Latest Design pattern highlights the color of your choice which is accented further.\r\nCARE INSTRUCTIONS: The kurta is easy to wash and maintain. Machine wash is not recommended; avoid the use of a brush.\r\nVERSATILE DRESS FOR ALL OCCASIONS: You can pair the Orange Color 3 Piece Set Lehenga,Choli With Dupatta Set Choli And Lehenga Vichitra Silk Set by Madhuram Textiles with the orange brighter a stylish look. Excellent for everyday wear, office wear, ethnic occasions, Marriage parties, and birthday sets for women And Girls.\r\nNote:- The Product May Vary From The Images Due To Various Reasons Like Monitor Setting Photographic Lighting Sources Or Handiwork & Craftmanship.\r\n', ' Made from Aliyacut Choli And Lehenga Vichitra Silk material Solid With Heavy Hand Work And New Style V-Neck A Front-Slit 3 Piece Lehenga,Choli With Net Dupatta Set. this Skirt,Crop Top And Dupatta for women is designed to comfort all day long. The fabric', '[{\"color\":\"Caribbean Green\",\"size\":\"M\",\"type\":\"net\",\"price\":\"5000\",\"originalPrice\":\"3500\",\"quantity\":19,\"images\":[\"uploads/variants/L1.jpg\",\"uploads/variants/L2.jpg\",\"uploads/variants/L3.jpg\",\"uploads/variants/L4.jpg\"]},{\"color\":\"Gray\",\"size\":\"L\",\"type\":\"net\",\"price\":\"7000\",\"originalPrice\":\"5000\",\"quantity\":\"15\",\"images\":[\"uploads/variants/LL1.jpg\",\"uploads/variants/LL2.jpg\",\"uploads/variants/LL3.jpg\"]},{\"color\":\"Titanium Silverblue\",\"size\":\"L\",\"type\":\"net\",\"price\":\"5000\",\"originalPrice\":\"4000\",\"quantity\":\"14\",\"images\":[\"uploads/variants/LLL1.jpg\",\"uploads/variants/LLL2.jpg\",\"uploads/variants/LLL3.jpg\"]}]', '[{\"Fabric\":\"net\"}]', NULL, NULL, NULL, 52, 0, NULL, '2026-02-03 09:34:46', '2026-02-04 08:44:44', 'lehenga', '{}'),
(16, 'top', '', NULL, 'top-1770182729778', 0, 1, 'Visit the University Trendz Store', '\"\"', NULL, 'Cotton', NULL, NULL, NULL, 0, 10, 'in_stock', 'active', 0, 0.00, 0, '', '', '', '[{\"color\":\"Black\",\"size\":\"S\",\"type\":\"Polyester \",\"price\":3000,\"originalPrice\":2000,\"quantity\":27,\"images\":[\"uploads/variants/amazon7.jpg\"]}]', '[{\"Fabric\":\"cotten\"}]', NULL, NULL, NULL, 6, 0, NULL, '2026-02-04 05:25:29', '2026-02-04 08:57:53', 'tops', '{}');

-- --------------------------------------------------------

--
-- Table structure for table `sizes`
--

CREATE TABLE `sizes` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `isActive` tinyint(1) DEFAULT 1,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `sizes`
--

INSERT INTO `sizes` (`id`, `name`, `isActive`, `createdAt`, `updatedAt`) VALUES
(1, 'S', 1, '2025-08-01 10:21:25', '2025-08-02 08:18:48'),
(2, 'L', 1, '2025-08-01 16:01:11', '2025-08-02 06:25:48'),
(3, 'M', 1, '2025-12-02 06:37:17', '2025-12-02 06:37:17'),
(4, '30', 1, '2025-12-02 08:20:46', '2025-12-02 08:20:46'),
(5, '32', 1, '2025-12-02 08:20:48', '2025-12-02 08:20:48'),
(7, '512GB', 1, '2025-12-24 05:34:29', '2025-12-24 05:41:23');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `avatar` varchar(255) DEFAULT NULL,
  `joinDate` varchar(255) DEFAULT NULL,
  `role` varchar(255) NOT NULL DEFAULT 'user',
  `provider` varchar(255) DEFAULT NULL,
  `otp` varchar(255) DEFAULT NULL,
  `otpExpires` bigint(20) DEFAULT NULL,
  `status` enum('Active','Inactive','Blocked') DEFAULT 'Active',
  `dateOfBirth` date DEFAULT NULL,
  `gender` enum('Male','Female','Other') DEFAULT NULL,
  `addresses` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`addresses`)),
  `preferences` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`preferences`)),
  `totalOrders` int(11) DEFAULT 0,
  `totalSpent` decimal(10,2) DEFAULT 0.00,
  `loyaltyPoints` int(11) DEFAULT 0,
  `referralCode` varchar(50) DEFAULT NULL,
  `source` varchar(100) DEFAULT NULL,
  `lastOrderDate` datetime DEFAULT NULL,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  `isVerified` tinyint(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `email`, `password`, `name`, `phone`, `avatar`, `joinDate`, `role`, `provider`, `otp`, `otpExpires`, `status`, `dateOfBirth`, `gender`, `addresses`, `preferences`, `totalOrders`, `totalSpent`, `loyaltyPoints`, `referralCode`, `source`, `lastOrderDate`, `createdAt`, `updatedAt`, `isVerified`) VALUES
(1, 'jagajagadish1410@gmail.com', NULL, 'Jagadish Work', '1236547890', 'https://lh3.googleusercontent.com/a/ACg8ocKrY5fnXQ-ts0DsZaiEfTHy7xYSWfCT2hI820oIK5VtKRlqbA=s96-c', '2025-08-06', 'user', 'google', NULL, NULL, 'Active', NULL, NULL, NULL, NULL, 6, 8466.44, 0, NULL, NULL, '2025-12-24 08:48:44', '2025-08-06 09:09:03', '2025-12-24 08:48:44', 1),
(2, 'jayamproj@gmail.com', NULL, 'Proj Jayam', '1234567896', 'https://lh3.googleusercontent.com/a/ACg8ocINi8ECiFX_H-HHVEJbFvmu0JGmM7geiVVZCY3lFZL6wNYzXw=s96-c', '2025-12-02', 'user', 'google', NULL, NULL, 'Active', NULL, NULL, NULL, NULL, 90, 172880.56, 0, NULL, NULL, '2025-12-26 05:29:31', '2025-12-02 04:35:59', '2025-12-26 09:44:30', 1),
(3, 'ramyajeyekumar@gmail.com', NULL, 'Naruto', '123456789', NULL, '2025-12-24', 'user', 'email', NULL, NULL, 'Active', NULL, NULL, NULL, NULL, 3, 153.24, 0, NULL, NULL, '2025-12-24 12:47:56', '2025-12-24 12:44:47', '2025-12-24 12:47:56', 1),
(4, 'jayamwebbo6@gmail.com', NULL, 'bo6 jayamweb', '8610071892', 'http://localhost:5000/uploads/avatars/1770180163238-19800479.jpg', '2026-01-27', 'user', 'google', NULL, NULL, 'Active', NULL, NULL, NULL, NULL, 12, 15660.00, 0, NULL, NULL, '2026-02-04 06:30:35', '2026-01-27 22:40:38', '2026-02-04 06:31:03', 1);

-- --------------------------------------------------------

--
-- Table structure for table `wishlists`
--

CREATE TABLE `wishlists` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `userId` int(11) NOT NULL,
  `productId` bigint(20) UNSIGNED NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;

--
-- Dumping data for table `wishlists`
--

INSERT INTO `wishlists` (`id`, `userId`, `productId`, `image`, `createdAt`, `updatedAt`) VALUES
(93, 2, 3, 'uploads/variants/41D3lmTHuNL.jpg', '2025-12-15 12:09:50', '2025-12-15 12:09:50');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `addresses`
--
ALTER TABLE `addresses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `addresses_user_id` (`userId`),
  ADD KEY `addresses_user_id_is_default` (`userId`,`isDefault`),
  ADD KEY `addresses_type` (`type`);

--
-- Indexes for table `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `email_2` (`email`),
  ADD UNIQUE KEY `email_3` (`email`),
  ADD UNIQUE KEY `username_4` (`username`),
  ADD UNIQUE KEY `email_4` (`email`),
  ADD UNIQUE KEY `username_5` (`username`),
  ADD UNIQUE KEY `email_5` (`email`),
  ADD UNIQUE KEY `username_6` (`username`),
  ADD UNIQUE KEY `email_6` (`email`),
  ADD UNIQUE KEY `username_7` (`username`),
  ADD UNIQUE KEY `username_8` (`username`),
  ADD UNIQUE KEY `username_9` (`username`),
  ADD UNIQUE KEY `username_10` (`username`),
  ADD UNIQUE KEY `email_10` (`email`),
  ADD UNIQUE KEY `username_11` (`username`),
  ADD UNIQUE KEY `email_11` (`email`),
  ADD UNIQUE KEY `username_12` (`username`),
  ADD UNIQUE KEY `email_12` (`email`),
  ADD UNIQUE KEY `username_13` (`username`),
  ADD UNIQUE KEY `email_13` (`email`),
  ADD UNIQUE KEY `username_14` (`username`),
  ADD UNIQUE KEY `email_14` (`email`),
  ADD UNIQUE KEY `username_15` (`username`),
  ADD UNIQUE KEY `email_15` (`email`),
  ADD UNIQUE KEY `username_16` (`username`),
  ADD UNIQUE KEY `email_16` (`email`),
  ADD UNIQUE KEY `username_17` (`username`),
  ADD UNIQUE KEY `email_17` (`email`),
  ADD UNIQUE KEY `username_18` (`username`),
  ADD UNIQUE KEY `email_18` (`email`),
  ADD UNIQUE KEY `username_19` (`username`),
  ADD UNIQUE KEY `email_19` (`email`),
  ADD UNIQUE KEY `username_20` (`username`),
  ADD UNIQUE KEY `email_20` (`email`),
  ADD UNIQUE KEY `username_21` (`username`),
  ADD UNIQUE KEY `email_21` (`email`),
  ADD UNIQUE KEY `username_22` (`username`),
  ADD UNIQUE KEY `email_22` (`email`),
  ADD UNIQUE KEY `username_23` (`username`),
  ADD UNIQUE KEY `email_23` (`email`),
  ADD UNIQUE KEY `username_24` (`username`),
  ADD UNIQUE KEY `email_24` (`email`),
  ADD UNIQUE KEY `username_25` (`username`),
  ADD UNIQUE KEY `email_25` (`email`),
  ADD UNIQUE KEY `username_26` (`username`),
  ADD UNIQUE KEY `email_26` (`email`),
  ADD UNIQUE KEY `username_27` (`username`),
  ADD UNIQUE KEY `email_27` (`email`),
  ADD UNIQUE KEY `username_28` (`username`),
  ADD UNIQUE KEY `email_28` (`email`),
  ADD UNIQUE KEY `username_29` (`username`),
  ADD UNIQUE KEY `email_29` (`email`),
  ADD UNIQUE KEY `username_30` (`username`),
  ADD UNIQUE KEY `email_30` (`email`),
  ADD UNIQUE KEY `username_31` (`username`),
  ADD UNIQUE KEY `email_31` (`email`),
  ADD UNIQUE KEY `username_32` (`username`),
  ADD UNIQUE KEY `admins_email` (`email`),
  ADD UNIQUE KEY `admins_username` (`username`),
  ADD KEY `admins_status` (`status`);

--
-- Indexes for table `cart`
--
ALTER TABLE `cart`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_id` (`productId`),
  ADD KEY `user_id` (`userId`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `cat_slug` (`cat_slug`),
  ADD KEY `categories_status` (`status`),
  ADD KEY `categories_parent_id` (`parentId`),
  ADD KEY `categories_featured` (`featured`),
  ADD KEY `categories_sort_order` (`sortOrder`),
  ADD KEY `categories_category` (`category`),
  ADD KEY `categories_cat_slug` (`cat_slug`),
  ADD KEY `categories_name` (`name`);

--
-- Indexes for table `colors`
--
ALTER TABLE `colors`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `orderNumber` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_2` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_3` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_4` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_5` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_6` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_7` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_8` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_9` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_10` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_11` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_12` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_13` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_14` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_15` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_16` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_17` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_18` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_19` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_20` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_21` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_22` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_23` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_24` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_25` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_26` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_27` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_28` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_29` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_30` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_31` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_32` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_33` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_34` (`orderNumber`),
  ADD UNIQUE KEY `orderNumber_35` (`orderNumber`),
  ADD KEY `orders_user_id` (`userId`),
  ADD KEY `orders_status` (`status`),
  ADD KEY `orders_order_date` (`orderDate`),
  ADD KEY `orders_payment_status` (`paymentStatus`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_items_order_id` (`orderId`),
  ADD KEY `order_items_product_id` (`productId`),
  ADD KEY `order_items_product_id_order_id` (`productId`,`orderId`);

--
-- Indexes for table `order_status_history`
--
ALTER TABLE `order_status_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_status_history_order_id` (`orderId`),
  ADD KEY `order_status_history_status` (`status`),
  ADD KEY `order_status_history_changed_at` (`changedAt`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `slug` (`slug`),
  ADD KEY `products_category_id` (`categoryId`),
  ADD KEY `products_brand` (`brand`),
  ADD KEY `products_status` (`status`),
  ADD KEY `products_featured` (`featured`),
  ADD KEY `products_rating` (`rating`),
  ADD KEY `products_availability` (`availability`),
  ADD KEY `products_cat_slug` (`cat_slug`),
  ADD KEY `products_slug` (`slug`);

--
-- Indexes for table `sizes`
--
ALTER TABLE `sizes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `users_email` (`email`),
  ADD UNIQUE KEY `referralCode` (`referralCode`),
  ADD KEY `users_phone` (`phone`),
  ADD KEY `users_status` (`status`),
  ADD KEY `users_total_spent` (`totalSpent`),
  ADD KEY `users_last_order_date` (`lastOrderDate`);

--
-- Indexes for table `wishlists`
--
ALTER TABLE `wishlists`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `userId` (`userId`,`productId`),
  ADD UNIQUE KEY `wishlists_user_id_product_id` (`userId`,`productId`),
  ADD KEY `productId` (`productId`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `addresses`
--
ALTER TABLE `addresses`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `admins`
--
ALTER TABLE `admins`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `cart`
--
ALTER TABLE `cart`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=107;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `colors`
--
ALTER TABLE `colors`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=61;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=61;

--
-- AUTO_INCREMENT for table `order_status_history`
--
ALTER TABLE `order_status_history`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=108;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `sizes`
--
ALTER TABLE `sizes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `wishlists`
--
ALTER TABLE `wishlists`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=130;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `addresses`
--
ALTER TABLE `addresses`
  ADD CONSTRAINT `addresses_ibfk_1` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `cart`
--
ALTER TABLE `cart`
  ADD CONSTRAINT `cart_ibfk_1` FOREIGN KEY (`productId`) REFERENCES `products` (`id`),
  ADD CONSTRAINT `cart_ibfk_2` FOREIGN KEY (`userId`) REFERENCES `users` (`id`);

--
-- Constraints for table `categories`
--
ALTER TABLE `categories`
  ADD CONSTRAINT `categories_ibfk_1` FOREIGN KEY (`parentId`) REFERENCES `categories` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`orderId`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`productId`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `order_status_history`
--
ALTER TABLE `order_status_history`
  ADD CONSTRAINT `order_status_history_ibfk_1` FOREIGN KEY (`orderId`) REFERENCES `orders` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`categoryId`) REFERENCES `categories` (`id`) ON DELETE NO ACTION ON UPDATE CASCADE;

--
-- Constraints for table `wishlists`
--
ALTER TABLE `wishlists`
  ADD CONSTRAINT `wishlists_ibfk_1` FOREIGN KEY (`userId`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `wishlists_ibfk_2` FOREIGN KEY (`productId`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
