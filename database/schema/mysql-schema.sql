/*M!999999\- enable the sandbox mode */ 
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;
DROP TABLE IF EXISTS `activity_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `action` varchar(191) NOT NULL,
  `description` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metadata`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `activity_logs_user_id_index` (`user_id`),
  KEY `activity_logs_action_index` (`action`),
  KEY `activity_logs_created_at_index` (`created_at`),
  CONSTRAINT `activity_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_alerts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_alerts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `port_id` bigint(20) unsigned NOT NULL,
  `type` varchar(191) NOT NULL,
  `vulnerability` varchar(5000) DEFAULT NULL,
  `remediation` varchar(5000) DEFAULT NULL,
  `ai_remediation` text DEFAULT NULL,
  `false_positive` tinyint(1) NOT NULL DEFAULT 0,
  `level` varchar(191) DEFAULT NULL,
  `uid` varchar(191) DEFAULT NULL,
  `cve_id` varchar(191) DEFAULT NULL,
  `cve_cvss` varchar(191) DEFAULT NULL,
  `cve_vendor` varchar(191) DEFAULT NULL,
  `cve_product` varchar(191) DEFAULT NULL,
  `title` varchar(191) DEFAULT NULL,
  `flarum_slug` varchar(191) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `am_alerts_port_id_foreign` (`port_id`),
  KEY `am_alerts_level_index` (`level`),
  KEY `am_alerts_false_positive_index` (`false_positive`),
  CONSTRAINT `am_alerts_port_id_foreign` FOREIGN KEY (`port_id`) REFERENCES `am_ports` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_assets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_assets` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `asset` varchar(191) NOT NULL,
  `type` enum('DNS','IP','RANGE') NOT NULL,
  `tld` varchar(191) DEFAULT NULL,
  `discovery_id` varchar(191) DEFAULT NULL,
  `prev_scan_id` varchar(191) DEFAULT NULL,
  `cur_scan_id` varchar(191) DEFAULT NULL,
  `next_scan_id` varchar(191) DEFAULT NULL,
  `is_monitored` tinyint(1) NOT NULL DEFAULT 0,
  `auto_monitor_new_subdomains` tinyint(1) NOT NULL DEFAULT 1,
  `created_by` bigint(20) unsigned NOT NULL,
  `ynh_trial_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `am_assets_asset_created_by_ynh_trial_id_unique` (`asset`,`created_by`,`ynh_trial_id`),
  KEY `am_assets_asset_index` (`asset`),
  KEY `am_assets_prev_scan_id_foreign` (`prev_scan_id`),
  KEY `am_assets_cur_scan_id_foreign` (`cur_scan_id`),
  KEY `am_assets_next_scan_id_foreign` (`next_scan_id`),
  KEY `am_assets_created_by_foreign` (`created_by`),
  KEY `am_assets_ynh_trial_id_foreign` (`ynh_trial_id`),
  CONSTRAINT `am_assets_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `am_assets_cur_scan_id_foreign` FOREIGN KEY (`cur_scan_id`) REFERENCES `am_scans` (`ports_scan_id`) ON DELETE SET NULL,
  CONSTRAINT `am_assets_next_scan_id_foreign` FOREIGN KEY (`next_scan_id`) REFERENCES `am_scans` (`ports_scan_id`) ON DELETE SET NULL,
  CONSTRAINT `am_assets_prev_scan_id_foreign` FOREIGN KEY (`prev_scan_id`) REFERENCES `am_scans` (`ports_scan_id`) ON DELETE SET NULL,
  CONSTRAINT `am_assets_ynh_trial_id_foreign` FOREIGN KEY (`ynh_trial_id`) REFERENCES `ynh_trials` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_assets_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_assets_tags` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `asset_id` bigint(20) unsigned NOT NULL,
  `tag` varchar(191) NOT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `am_assets_tags_asset_id_foreign` (`asset_id`),
  KEY `am_assets_tags_tag_index` (`tag`),
  KEY `am_assets_tags_created_by_foreign` (`created_by`),
  CONSTRAINT `am_assets_tags_asset_id_foreign` FOREIGN KEY (`asset_id`) REFERENCES `am_assets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `am_assets_tags_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_assets_tags_hashes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_assets_tags_hashes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `hash` varchar(191) NOT NULL,
  `tag` varchar(191) NOT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `am_assets_tags_hashes_created_by_foreign` (`created_by`),
  KEY `am_assets_tags_hashes_tag_foreign` (`tag`),
  CONSTRAINT `am_assets_tags_hashes_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `am_assets_tags_hashes_tag_foreign` FOREIGN KEY (`tag`) REFERENCES `am_assets_tags` (`tag`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_attackers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_attackers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `name` varchar(191) NOT NULL,
  `first_contact` datetime NOT NULL,
  `last_contact` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_hidden_alerts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_hidden_alerts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `uid` varchar(191) DEFAULT NULL,
  `type` varchar(191) DEFAULT NULL,
  `title` varchar(191) DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `am_hidden_alerts_created_by_foreign` (`created_by`),
  CONSTRAINT `am_hidden_alerts_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_honeypots`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_honeypots` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `dns` varchar(191) NOT NULL,
  `status` enum('dns_setup','honeypot_setup','setup_complete') DEFAULT NULL,
  `cloud_provider` enum('AWS','AZURE','GCP') NOT NULL,
  `cloud_sensor` enum('HTTP','HTTPS','SSH') NOT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `am_honeypots_created_by_foreign` (`created_by`),
  CONSTRAINT `am_honeypots_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_honeypots_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_honeypots_events` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `honeypot_id` bigint(20) unsigned NOT NULL,
  `attacker_id` bigint(20) unsigned DEFAULT NULL,
  `event` varchar(191) NOT NULL,
  `uid` varchar(191) NOT NULL,
  `human` tinyint(1) NOT NULL DEFAULT 0,
  `endpoint` varchar(191) NOT NULL,
  `timestamp` datetime NOT NULL,
  `request_uri` varchar(191) NOT NULL,
  `user_agent` varchar(191) NOT NULL,
  `ip` varchar(191) NOT NULL,
  `details` varchar(191) NOT NULL,
  `targeted` tinyint(1) NOT NULL DEFAULT 0,
  `feed_name` varchar(191) NOT NULL,
  `hosting_service_description` varchar(191) DEFAULT NULL,
  `hosting_service_registry` varchar(191) DEFAULT NULL,
  `hosting_service_asn` varchar(191) DEFAULT NULL,
  `hosting_service_cidr` varchar(191) DEFAULT NULL,
  `hosting_service_country_code` varchar(191) DEFAULT NULL,
  `hosting_service_date` varchar(191) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `am_honeypots_events_honeypot_id_foreign` (`honeypot_id`),
  KEY `am_honeypots_events_attacker_id_foreign` (`attacker_id`),
  KEY `am_honeypots_events_event_index` (`event`),
  KEY `am_honeypots_events_ip_index` (`ip`),
  CONSTRAINT `am_honeypots_events_attacker_id_foreign` FOREIGN KEY (`attacker_id`) REFERENCES `am_attackers` (`id`) ON DELETE SET NULL,
  CONSTRAINT `am_honeypots_events_honeypot_id_foreign` FOREIGN KEY (`honeypot_id`) REFERENCES `am_honeypots` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_leaks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_leaks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_by` bigint(20) unsigned NOT NULL,
  `leak_date` date DEFAULT NULL,
  `leak_type` varchar(191) DEFAULT NULL,
  `email` varchar(191) NOT NULL,
  `website` varchar(191) DEFAULT NULL,
  `password` varchar(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `am_leaks_user_id_index` (`created_by`),
  KEY `am_leaks_email_index` (`email`),
  CONSTRAINT `am_leaks_user_id_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_ports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_ports` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `scan_id` bigint(20) unsigned NOT NULL,
  `hostname` varchar(191) NOT NULL,
  `ip` varchar(191) NOT NULL,
  `port` int(11) NOT NULL,
  `protocol` varchar(191) NOT NULL,
  `country` varchar(191) DEFAULT NULL,
  `hosting_service_description` varchar(191) DEFAULT NULL,
  `hosting_service_registry` varchar(191) DEFAULT NULL,
  `hosting_service_asn` varchar(191) DEFAULT NULL,
  `hosting_service_cidr` varchar(191) DEFAULT NULL,
  `hosting_service_country_code` varchar(191) DEFAULT NULL,
  `hosting_service_date` varchar(191) DEFAULT NULL,
  `service` varchar(191) DEFAULT NULL,
  `product` varchar(191) DEFAULT NULL,
  `ssl` tinyint(1) DEFAULT NULL,
  `closed` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `am_ports_scan_id_unique` (`scan_id`),
  KEY `am_ports_ip_index` (`ip`),
  CONSTRAINT `am_ports_scan_id_foreign` FOREIGN KEY (`scan_id`) REFERENCES `am_scans` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_ports_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_ports_tags` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `port_id` bigint(20) unsigned NOT NULL,
  `tag` varchar(191) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `am_ports_tags_port_id_foreign` (`port_id`),
  CONSTRAINT `am_ports_tags_port_id_foreign` FOREIGN KEY (`port_id`) REFERENCES `am_ports` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_scans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_scans` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `ports_scan_id` varchar(191) DEFAULT NULL,
  `vulns_scan_id` varchar(191) DEFAULT NULL,
  `ports_scan_begins_at` timestamp NULL DEFAULT NULL,
  `ports_scan_ends_at` timestamp NULL DEFAULT NULL,
  `vulns_scan_begins_at` timestamp NULL DEFAULT NULL,
  `vulns_scan_ends_at` timestamp NULL DEFAULT NULL,
  `asset_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `am_scans_ports_scan_id_index` (`ports_scan_id`),
  KEY `am_scans_asset_id_foreign` (`asset_id`),
  CONSTRAINT `am_scans_asset_id_foreign` FOREIGN KEY (`asset_id`) REFERENCES `am_assets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `am_screenshots`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `am_screenshots` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `png` longtext NOT NULL,
  `port_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `am_screenshots_port_id_unique` (`port_id`),
  CONSTRAINT `am_screenshots_port_id_foreign` FOREIGN KEY (`port_id`) REFERENCES `am_ports` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `api_keys`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `api_keys` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `key` varchar(60) NOT NULL,
  `last_used_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `api_keys_key_unique` (`key`),
  KEY `api_keys_user_id_foreign` (`user_id`),
  CONSTRAINT `api_keys_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `app_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_config` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `key` varchar(191) NOT NULL,
  `value` varchar(4096) DEFAULT NULL,
  `is_encrypted` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_config_key_unique` (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `app_traces`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_traces` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `verb` varchar(191) NOT NULL,
  `endpoint` varchar(191) NOT NULL,
  `procedure` varchar(191) DEFAULT NULL,
  `method` varchar(191) DEFAULT NULL,
  `duration_in_ms` bigint(20) unsigned NOT NULL,
  `failed` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `app_traces_user_id_foreign` (`user_id`),
  KEY `app_traces_created_at_index` (`created_at`),
  KEY `app_traces_updated_at_index` (`updated_at`),
  CONSTRAINT `app_traces_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(191) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cache_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(191) NOT NULL,
  `owner` varchar(191) NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `parent_id` int(10) unsigned DEFAULT NULL,
  `order` int(11) NOT NULL DEFAULT 1,
  `name` varchar(191) NOT NULL,
  `slug` varchar(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `categories_slug_unique` (`slug`),
  KEY `categories_parent_id_foreign` (`parent_id`),
  CONSTRAINT `categories_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_action_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_action_settings` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `scope_type` varchar(191) NOT NULL,
  `scope_id` bigint(20) unsigned NOT NULL,
  `action` varchar(191) NOT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cb_action_settings_unique` (`scope_type`,`scope_id`,`action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_chunks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_chunks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `collection_id` bigint(20) unsigned NOT NULL,
  `url` varchar(191) DEFAULT NULL,
  `page` int(11) DEFAULT NULL,
  `text` varchar(5000) NOT NULL,
  `is_embedded` tinyint(1) NOT NULL DEFAULT 0,
  `is_deleted` tinyint(1) NOT NULL DEFAULT 0,
  `file_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `cb_chunks_created_by_foreign` (`created_by`),
  KEY `cb_chunks_collection_id_foreign` (`collection_id`),
  KEY `cb_chunks_file_id_foreign` (`file_id`),
  FULLTEXT KEY `cb_chunks_text_fulltext` (`text`),
  CONSTRAINT `cb_chunks_collection_id_foreign` FOREIGN KEY (`collection_id`) REFERENCES `cb_collections` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cb_chunks_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cb_chunks_file_id_foreign` FOREIGN KEY (`file_id`) REFERENCES `cb_files` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_chunks_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_chunks_tags` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `chunk_id` bigint(20) unsigned NOT NULL,
  `tag` varchar(191) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `cb_chunks_tags_created_by_foreign` (`created_by`),
  KEY `cb_chunks_tags_chunk_id_foreign` (`chunk_id`),
  CONSTRAINT `cb_chunks_tags_chunk_id_foreign` FOREIGN KEY (`chunk_id`) REFERENCES `cb_chunks` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cb_chunks_tags_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_collections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_collections` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT 0,
  `priority` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `cb_chunks_collections_created_by_foreign` (`created_by`),
  CONSTRAINT `cb_chunks_collections_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_conversations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_conversations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `thread_id` varchar(191) NOT NULL,
  `dom` longtext NOT NULL,
  `autosaved` tinyint(1) NOT NULL DEFAULT 0,
  `format` int(11) NOT NULL DEFAULT 0,
  `description` varchar(191) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cb_conversations_created_by_foreign` (`created_by`),
  KEY `cb_conversations_thread_id_index` (`thread_id`),
  CONSTRAINT `cb_conversations_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_files`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_files` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `collection_id` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `name_normalized` varchar(191) NOT NULL,
  `extension` varchar(191) NOT NULL,
  `path` varchar(191) NOT NULL,
  `size` int(11) NOT NULL,
  `md5` varchar(191) NOT NULL,
  `sha1` varchar(191) NOT NULL,
  `mime_type` varchar(191) NOT NULL,
  `secret` varchar(191) NOT NULL,
  `is_deleted` tinyint(1) NOT NULL DEFAULT 0,
  `is_embedded` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cb_files_secret_unique` (`secret`),
  KEY `cb_files_created_by_foreign` (`created_by`),
  KEY `cb_files_collection_id_foreign` (`collection_id`),
  CONSTRAINT `cb_files_collection_id_foreign` FOREIGN KEY (`collection_id`) REFERENCES `cb_collections` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cb_files_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_prompts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_prompts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `template` varchar(10000) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `cb_prompts_created_by_foreign` (`created_by`),
  CONSTRAINT `cb_prompts_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_remote_actions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_remote_actions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `description` text NOT NULL,
  `url` varchar(191) NOT NULL,
  `schema` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`schema`)),
  `payload_template` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '[]' CHECK (json_valid(`payload_template`)),
  `response_template` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `headers` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '[]' CHECK (json_valid(`headers`)),
  `examples` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '[]' CHECK (json_valid(`examples`)),
  `created_by` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cb_remote_actions_name_unique` (`name`),
  KEY `cb_remote_actions_created_by_foreign` (`created_by`),
  CONSTRAINT `cb_remote_actions_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_scheduled_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_scheduled_tasks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `name` varchar(500) DEFAULT NULL,
  `cron` varchar(100) NOT NULL,
  `task` varchar(10000) NOT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `run_once` tinyint(1) NOT NULL DEFAULT 0,
  `prev_run_date` datetime DEFAULT NULL,
  `next_run_date` datetime DEFAULT NULL,
  `last_email_sent_at` datetime DEFAULT NULL,
  `trigger` varchar(1000) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `cb_scheduled_tasks_created_by_foreign` (`created_by`),
  KEY `cb_scheduled_tasks_next_run_date_index` (`next_run_date`),
  KEY `cb_scheduled_tasks_enabled_index` (`enabled`),
  CONSTRAINT `cb_scheduled_tasks_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_tables`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_tables` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned DEFAULT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(2000) NOT NULL,
  `copied` tinyint(1) NOT NULL,
  `deduplicated` tinyint(1) NOT NULL,
  `started_at` datetime DEFAULT NULL,
  `finished_at` datetime DEFAULT NULL,
  `last_error` text DEFAULT NULL,
  `last_warning` text DEFAULT NULL,
  `credentials` varchar(1000) DEFAULT NULL,
  `updatable` tinyint(1) NOT NULL DEFAULT 0,
  `schema` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '{}' CHECK (json_valid(`schema`)),
  `query` longtext DEFAULT NULL,
  `nb_rows` bigint(20) unsigned NOT NULL DEFAULT 0,
  `bypass_missing_columns_warning` tinyint(1) NOT NULL DEFAULT 0,
  `bypass_rowcount_warning` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cb_tables_created_by_name_unique` (`created_by`,`name`),
  CONSTRAINT `cb_tables_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_templates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_templates` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `template` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`template`)),
  `readonly` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cb_templates_name_created_by_unique` (`name`,`created_by`),
  KEY `cb_templates_created_by_foreign` (`created_by`),
  CONSTRAINT `cb_templates_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cb_vectors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cb_vectors` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned NOT NULL,
  `collection_id` bigint(20) unsigned NOT NULL,
  `file_id` bigint(20) unsigned NOT NULL,
  `chunk_id` bigint(20) unsigned NOT NULL,
  `locale` varchar(191) NOT NULL,
  `hypothetical_question` varchar(1000) NOT NULL,
  `embedding` vector(1024) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `cb_vectors_created_by_foreign` (`created_by`),
  KEY `cb_vectors_collection_id_foreign` (`collection_id`),
  KEY `cb_vectors_file_id_foreign` (`file_id`),
  KEY `cb_vectors_chunk_id_foreign` (`chunk_id`),
  VECTOR KEY `cb_vectors_embedding_index` (`embedding`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `changelog_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `changelog_user` (
  `changelog_id` int(10) unsigned NOT NULL,
  `user_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`changelog_id`,`user_id`),
  KEY `changelog_user_changelog_id_index` (`changelog_id`),
  KEY `changelog_user_user_id_index` (`user_id`),
  CONSTRAINT `changelog_user_changelog_id_foreign` FOREIGN KEY (`changelog_id`) REFERENCES `changelogs` (`id`) ON DELETE CASCADE,
  CONSTRAINT `changelog_user_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `changelogs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `changelogs` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(191) NOT NULL,
  `description` varchar(191) NOT NULL,
  `body` text NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(191) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `form_entries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `form_entries` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `form_id` bigint(20) unsigned NOT NULL,
  `user_id` bigint(20) unsigned NOT NULL,
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`data`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `form_entries_form_id_foreign` (`form_id`),
  KEY `form_entries_user_id_foreign` (`user_id`),
  CONSTRAINT `form_entries_form_id_foreign` FOREIGN KEY (`form_id`) REFERENCES `forms` (`id`) ON DELETE CASCADE,
  CONSTRAINT `form_entries_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `forms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `forms` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `slug` varchar(191) NOT NULL,
  `fields` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`fields`)),
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `forms_slug_unique` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `health_check_result_history_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `health_check_result_history_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `check_name` varchar(191) NOT NULL,
  `check_label` varchar(191) NOT NULL,
  `status` varchar(191) NOT NULL,
  `notification_message` text DEFAULT NULL,
  `short_summary` varchar(191) DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`meta`)),
  `ended_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `batch` char(36) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `health_check_result_history_items_batch_index` (`batch`),
  KEY `health_check_result_history_items_created_at_index` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `invitations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `invitations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `email` varchar(191) NOT NULL,
  `token` varchar(191) NOT NULL,
  `sent_by` bigint(20) unsigned DEFAULT NULL,
  `received_by` bigint(20) unsigned DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `accepted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `invitations_token_unique` (`token`),
  KEY `invitations_sent_by_foreign` (`sent_by`),
  KEY `invitations_received_by_foreign` (`received_by`),
  KEY `invitations_email_index` (`email`),
  CONSTRAINT `invitations_received_by_foreign` FOREIGN KEY (`received_by`) REFERENCES `users` (`id`),
  CONSTRAINT `invitations_sent_by_foreign` FOREIGN KEY (`sent_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(191) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) unsigned NOT NULL,
  `reserved_at` int(10) unsigned DEFAULT NULL,
  `available_at` int(10) unsigned NOT NULL,
  `created_at` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(191) NOT NULL,
  `batch` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `model_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_permissions` (
  `permission_id` bigint(20) unsigned NOT NULL,
  `model_type` varchar(191) NOT NULL,
  `model_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`),
  CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `model_has_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_roles` (
  `role_id` bigint(20) unsigned NOT NULL,
  `model_type` varchar(191) NOT NULL,
  `model_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`),
  CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` char(36) NOT NULL,
  `type` varchar(191) NOT NULL,
  `notifiable_type` varchar(191) NOT NULL,
  `notifiable_id` bigint(20) unsigned NOT NULL,
  `data` text NOT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `notifications_notifiable_type_notifiable_id_index` (`notifiable_type`,`notifiable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `pages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pages` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `author_id` bigint(20) unsigned NOT NULL,
  `title` varchar(191) NOT NULL,
  `excerpt` text DEFAULT NULL,
  `body` text NOT NULL,
  `image` varchar(191) DEFAULT NULL,
  `slug` varchar(191) NOT NULL,
  `meta_description` text DEFAULT NULL,
  `meta_keywords` text DEFAULT NULL,
  `status` enum('ACTIVE','INACTIVE') NOT NULL DEFAULT 'INACTIVE',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pages_slug_unique` (`slug`),
  KEY `pages_author_id_foreign` (`author_id`),
  CONSTRAINT `pages_author_id_foreign` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `password_resets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_resets` (
  `email` varchar(191) NOT NULL,
  `token` varchar(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  KEY `password_resets_email_index` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `guard_name` varchar(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(191) NOT NULL,
  `tokenable_id` bigint(20) unsigned NOT NULL,
  `name` varchar(191) NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `plans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `plans` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `description` text DEFAULT NULL,
  `features` varchar(1000) NOT NULL,
  `monthly_price_id` varchar(191) DEFAULT NULL,
  `yearly_price_id` varchar(191) DEFAULT NULL,
  `onetime_price_id` varchar(191) DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `role_id` bigint(20) unsigned NOT NULL,
  `default` tinyint(1) NOT NULL DEFAULT 0,
  `monthly_price` varchar(191) DEFAULT NULL,
  `yearly_price` varchar(191) DEFAULT NULL,
  `onetime_price` varchar(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `currency` varchar(191) NOT NULL DEFAULT '$',
  PRIMARY KEY (`id`),
  KEY `plans_role_id_foreign` (`role_id`),
  CONSTRAINT `plans_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `posts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `posts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `author_id` bigint(20) unsigned NOT NULL,
  `category_id` int(10) unsigned DEFAULT NULL,
  `title` varchar(191) NOT NULL,
  `seo_title` varchar(191) DEFAULT NULL,
  `excerpt` text DEFAULT NULL,
  `body` text NOT NULL,
  `image` varchar(191) DEFAULT NULL,
  `slug` varchar(191) NOT NULL,
  `meta_description` text DEFAULT NULL,
  `meta_keywords` text DEFAULT NULL,
  `status` enum('PUBLISHED','DRAFT','PENDING') NOT NULL DEFAULT 'DRAFT',
  `featured` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `posts_slug_unique` (`slug`),
  KEY `posts_author_id_foreign` (`author_id`),
  KEY `posts_category_id_foreign` (`category_id`),
  CONSTRAINT `posts_author_id_foreign` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`),
  CONSTRAINT `posts_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `profile_key_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `profile_key_values` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `type` varchar(191) NOT NULL,
  `keyvalue_id` int(10) unsigned NOT NULL,
  `keyvalue_type` varchar(191) NOT NULL,
  `key` varchar(191) NOT NULL,
  `value` text NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `profile_key_values_keyvalue_type_key_unique` (`keyvalue_id`,`keyvalue_type`,`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `role_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_has_permissions` (
  `permission_id` bigint(20) unsigned NOT NULL,
  `role_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`permission_id`,`role_id`),
  KEY `role_has_permissions_role_id_foreign` (`role_id`),
  CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `guard_name` varchar(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `description` varchar(191) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `roles_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `saml2_tenants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `saml2_tenants` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `tenant_id` bigint(20) unsigned DEFAULT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `domain` varchar(191) NOT NULL DEFAULT '',
  `alt_domain1` varchar(191) NOT NULL DEFAULT '',
  `uuid` char(36) NOT NULL,
  `key` varchar(191) DEFAULT NULL,
  `idp_entity_id` varchar(191) NOT NULL,
  `idp_login_url` varchar(191) NOT NULL,
  `idp_logout_url` varchar(191) NOT NULL,
  `idp_x509_cert` text NOT NULL,
  `relay_state_url` varchar(191) DEFAULT NULL,
  `name_id_format` varchar(191) NOT NULL DEFAULT 'persistent',
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`metadata`)),
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `saml2_tenants_tenant_id_foreign` (`tenant_id`),
  KEY `saml2_tenants_customer_id_foreign` (`customer_id`),
  CONSTRAINT `saml2_tenants_tenant_id_foreign` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `searchindex`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `searchindex` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `record_type` varchar(191) NOT NULL,
  `record_id` bigint(20) unsigned NOT NULL,
  `field` varchar(191) NOT NULL,
  `weight` smallint(5) unsigned NOT NULL DEFAULT 1,
  `content` text NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `searchindex_record_type_index` (`record_type`),
  KEY `searchindex_record_id_index` (`record_id`),
  KEY `searchindex_field_index` (`field`),
  FULLTEXT KEY `searchindex_content` (`content`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` varchar(191) NOT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `settings` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `key` varchar(191) NOT NULL,
  `display_name` varchar(191) NOT NULL,
  `value` text DEFAULT NULL,
  `details` text DEFAULT NULL,
  `type` varchar(191) NOT NULL,
  `order` int(11) NOT NULL DEFAULT 1,
  `group` varchar(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `settings_key_unique` (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `social_provider_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `social_provider_user` (
  `user_id` bigint(20) unsigned NOT NULL,
  `provider_slug` varchar(191) NOT NULL,
  `provider_user_id` varchar(191) NOT NULL,
  `nickname` varchar(191) DEFAULT NULL,
  `name` varchar(191) DEFAULT NULL,
  `email` varchar(191) DEFAULT NULL,
  `avatar` varchar(191) DEFAULT NULL,
  `provider_data` text DEFAULT NULL,
  `token` varchar(2048) NOT NULL,
  `refresh_token` varchar(2048) DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`user_id`,`provider_slug`),
  CONSTRAINT `social_provider_user_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `subscriptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `subscriptions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `billable_type` varchar(191) NOT NULL,
  `billable_id` bigint(20) unsigned NOT NULL,
  `plan_id` int(10) unsigned NOT NULL,
  `vendor_slug` varchar(191) NOT NULL,
  `vendor_product_id` varchar(191) DEFAULT NULL,
  `vendor_transaction_id` varchar(191) DEFAULT NULL,
  `vendor_customer_id` varchar(191) DEFAULT NULL,
  `vendor_subscription_id` varchar(191) DEFAULT NULL,
  `status` varchar(191) NOT NULL,
  `cycle` enum('month','year','onetime') NOT NULL DEFAULT 'month',
  `seats` int(11) NOT NULL DEFAULT 1,
  `trial_ends_at` timestamp NULL DEFAULT NULL,
  `ends_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `subscriptions_vendor_slug_vendor_subscription_id_unique` (`vendor_slug`,`vendor_subscription_id`),
  KEY `subscriptions_billable_type_billable_id_index` (`billable_type`,`billable_id`),
  KEY `subscriptions_billable_id_billable_type_plan_id_index` (`billable_id`,`billable_type`,`plan_id`),
  KEY `subscriptions_plan_id_foreign` (`plan_id`),
  CONSTRAINT `subscriptions_plan_id_foreign` FOREIGN KEY (`plan_id`) REFERENCES `plans` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `t_facts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_facts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `owned_by` bigint(20) unsigned NOT NULL,
  `attribute` varchar(191) NOT NULL,
  `type` enum('string','number','timestamp','boolean') NOT NULL,
  `value` varchar(10000) DEFAULT NULL,
  `numerical_value` double DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `t_facts_owned_by_foreign` (`owned_by`),
  KEY `t_facts_attribute_index` (`attribute`),
  KEY `t_facts_type_index` (`type`),
  KEY `t_facts_value_index` (`value`(768)),
  KEY `t_facts_numerical_value_index` (`numerical_value`),
  CONSTRAINT `t_facts_owned_by_foreign` FOREIGN KEY (`owned_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `t_facts_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_facts_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `item_id` bigint(20) unsigned NOT NULL,
  `fact_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `t_facts_items_item_id_fact_id_unique` (`item_id`,`fact_id`),
  KEY `t_facts_items_fact_id_foreign` (`fact_id`),
  CONSTRAINT `t_facts_items_fact_id_foreign` FOREIGN KEY (`fact_id`) REFERENCES `t_facts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `t_facts_items_item_id_foreign` FOREIGN KEY (`item_id`) REFERENCES `t_items` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `t_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `owned_by` bigint(20) unsigned NOT NULL,
  `type` varchar(191) NOT NULL,
  `timestamp` datetime NOT NULL,
  `flags` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `t_items_owned_by_foreign` (`owned_by`),
  KEY `t_items_type_index` (`type`),
  KEY `t_items_timestamp_index` (`timestamp`),
  CONSTRAINT `t_items_owned_by_foreign` FOREIGN KEY (`owned_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `t_items_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `t_items_items` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `from_item_id` bigint(20) unsigned NOT NULL,
  `to_item_id` bigint(20) unsigned NOT NULL,
  `type` varchar(191) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `t_items_items_type_from_item_id_to_item_id_unique` (`type`,`from_item_id`,`to_item_id`),
  KEY `t_items_items_from_item_id_foreign` (`from_item_id`),
  KEY `t_items_items_to_item_id_foreign` (`to_item_id`),
  KEY `t_items_items_type_index` (`type`),
  CONSTRAINT `t_items_items_from_item_id_foreign` FOREIGN KEY (`from_item_id`) REFERENCES `t_items` (`id`) ON DELETE CASCADE,
  CONSTRAINT `t_items_items_to_item_id_foreign` FOREIGN KEY (`to_item_id`) REFERENCES `t_items` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `telescope_entries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `telescope_entries` (
  `sequence` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `uuid` char(36) NOT NULL,
  `batch_id` char(36) NOT NULL,
  `family_hash` varchar(191) DEFAULT NULL,
  `should_display_on_index` tinyint(1) NOT NULL DEFAULT 1,
  `type` varchar(20) NOT NULL,
  `content` longtext NOT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`sequence`),
  UNIQUE KEY `telescope_entries_uuid_unique` (`uuid`),
  KEY `telescope_entries_type_should_display_on_index_index` (`type`,`should_display_on_index`),
  KEY `telescope_entries_batch_id_index` (`batch_id`),
  KEY `telescope_entries_family_hash_index` (`family_hash`),
  KEY `telescope_entries_created_at_index` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `telescope_entries_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `telescope_entries_tags` (
  `entry_uuid` char(36) NOT NULL,
  `tag` varchar(191) NOT NULL,
  PRIMARY KEY (`entry_uuid`,`tag`),
  KEY `telescope_entries_tags_tag_index` (`tag`),
  CONSTRAINT `telescope_entries_tags_entry_uuid_foreign` FOREIGN KEY (`entry_uuid`) REFERENCES `telescope_entries` (`uuid`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `telescope_monitoring`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `telescope_monitoring` (
  `tag` varchar(191) NOT NULL,
  PRIMARY KEY (`tag`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `tenants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tenants` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deletion_scheduled_at` timestamp NULL DEFAULT NULL,
  `cleanup` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tenants_name_unique` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `theme_options`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `theme_options` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `theme_id` int(10) unsigned NOT NULL,
  `key` varchar(255) NOT NULL,
  `value` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `theme_options_theme_id_foreign` (`theme_id`),
  CONSTRAINT `theme_options_theme_id_foreign` FOREIGN KEY (`theme_id`) REFERENCES `themes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `themes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `themes` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `folder` varchar(191) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 0,
  `version` varchar(255) NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `themes_folder_unique` (`folder`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `translations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `translations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `from_lang` varchar(10) NOT NULL,
  `to_lang` varchar(10) NOT NULL,
  `source_text_hash` varchar(32) NOT NULL,
  `source_text` text NOT NULL,
  `translated_text` text NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `translations_from_lang_to_lang_source_text_hash_unique` (`from_lang`,`to_lang`,`source_text_hash`),
  KEY `translations_source_text_hash_index` (`source_text_hash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) DEFAULT NULL,
  `email` varchar(191) NOT NULL,
  `avatar` varchar(191) NOT NULL DEFAULT 'demo/default.png',
  `notification_preferences` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`notification_preferences`)),
  `privacy_settings` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`privacy_settings`)),
  `social_links` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`social_links`)),
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(191) DEFAULT NULL,
  `ynh_password` varchar(191) DEFAULT NULL,
  `two_factor_secret` text DEFAULT NULL,
  `two_factor_recovery_codes` text DEFAULT NULL,
  `two_factor_confirmed_at` timestamp NULL DEFAULT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deletion_scheduled_at` timestamp NULL DEFAULT NULL,
  `username` varchar(191) NOT NULL,
  `trial_ends_at` datetime DEFAULT NULL,
  `verification_code` varchar(191) DEFAULT NULL,
  `verified` tinyint(4) DEFAULT NULL,
  `tenant_id` bigint(20) unsigned DEFAULT NULL,
  `customer_id` bigint(20) unsigned DEFAULT NULL,
  `am_api_token` varchar(191) DEFAULT NULL,
  `se_api_token` varchar(191) DEFAULT NULL,
  `gets_audit_report` tinyint(1) NOT NULL DEFAULT 1,
  `telegram_bot_token` varchar(255) DEFAULT NULL,
  `telegram_webhook_secret` varchar(191) DEFAULT NULL,
  `telegram_chat_id` varchar(191) DEFAULT NULL,
  `whatsapp_access_token` varchar(512) DEFAULT NULL,
  `whatsapp_phone_number_id` varchar(191) DEFAULT NULL,
  `whatsapp_webhook_secret` varchar(191) DEFAULT NULL,
  `whatsapp_phone_number` varchar(191) DEFAULT NULL,
  `performa_domain` varchar(191) DEFAULT NULL,
  `performa_secret` varchar(191) DEFAULT NULL,
  `superset_id` bigint(20) DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  UNIQUE KEY `users_username_unique` (`username`),
  UNIQUE KEY `users_telegram_webhook_secret_unique` (`telegram_webhook_secret`),
  UNIQUE KEY `users_whatsapp_webhook_secret_unique` (`whatsapp_webhook_secret`),
  KEY `users_tenant_id_foreign` (`tenant_id`),
  CONSTRAINT `users_tenant_id_foreign` FOREIGN KEY (`tenant_id`) REFERENCES `tenants` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_cves`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_cves` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `os` varchar(191) NOT NULL,
  `version` varchar(191) NOT NULL,
  `package` varchar(191) NOT NULL,
  `cve` varchar(191) NOT NULL,
  `status` varchar(191) NOT NULL,
  `urgency` varchar(191) NOT NULL,
  `fixed_version` varchar(191) NOT NULL,
  `tracker` varchar(191) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `ynh_cves_os_index` (`os`),
  KEY `ynh_cves_version_index` (`version`),
  KEY `ynh_cves_package_index` (`package`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_frameworks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_frameworks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `name` varchar(191) NOT NULL,
  `description` varchar(2000) NOT NULL,
  `locale` varchar(191) DEFAULT NULL,
  `copyright` varchar(191) DEFAULT NULL,
  `version` varchar(191) DEFAULT NULL,
  `provider` varchar(191) DEFAULT NULL,
  `file` varchar(191) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_mitre_attck`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_mitre_attck` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `uid` varchar(191) NOT NULL,
  `title` varchar(191) NOT NULL,
  `tactics` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`tactics`)),
  `description` varchar(3000) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `ynh_mitre_attck_uid_index` (`uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_osquery`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_osquery` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `ynh_server_id` bigint(20) unsigned NOT NULL,
  `row` bigint(20) NOT NULL,
  `name` varchar(191) NOT NULL,
  `host_identifier` varchar(191) NOT NULL,
  `calendar_time` datetime NOT NULL,
  `unix_time` bigint(20) NOT NULL,
  `epoch` bigint(20) NOT NULL,
  `counter` bigint(20) NOT NULL,
  `numerics` tinyint(1) NOT NULL,
  `columns` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`columns`)),
  `action` varchar(191) NOT NULL,
  `packed` tinyint(1) NOT NULL DEFAULT 1,
  `dismissed` tinyint(1) NOT NULL DEFAULT 0,
  `ynh_osquery_rule_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ynh_osquery_updated_at_index` (`updated_at`),
  KEY `ynh_osquery_ynh_server_id_foreign` (`ynh_server_id`),
  KEY `ynh_osquery_name_index` (`name`),
  KEY `ynh_osquery_calendar_time_index` (`calendar_time`),
  KEY `ynh_osquery_ynh_osquery_rule_id_foreign` (`ynh_osquery_rule_id`),
  KEY `idx_osquery_events_lookup` (`calendar_time`,`ynh_server_id`,`ynh_osquery_rule_id`),
  KEY `idx_osquery_dismissed_lookup` (`dismissed`,`ynh_server_id`),
  CONSTRAINT `ynh_osquery_ynh_osquery_rule_id_foreign` FOREIGN KEY (`ynh_osquery_rule_id`) REFERENCES `ynh_osquery_rules` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ynh_osquery_ynh_server_id_foreign` FOREIGN KEY (`ynh_server_id`) REFERENCES `ynh_servers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPRESSED KEY_BLOCK_SIZE=8;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_osquery_latest_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_osquery_latest_events` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `calendar_time` datetime NOT NULL,
  `event_name` varchar(191) NOT NULL,
  `server_name` varchar(191) NOT NULL,
  `ynh_osquery_id` bigint(20) unsigned NOT NULL,
  `ynh_server_id` bigint(20) unsigned NOT NULL,
  `updated` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `ynh_osquery_latest_events_calendar_time_index` (`calendar_time`),
  KEY `ynh_osquery_latest_events_event_name_index` (`event_name`),
  KEY `ynh_osquery_latest_events_server_name_index` (`server_name`),
  KEY `ynh_osquery_latest_events_ynh_osquery_id_foreign` (`ynh_osquery_id`),
  KEY `ynh_osquery_latest_events_ynh_server_id_foreign` (`ynh_server_id`),
  CONSTRAINT `ynh_osquery_latest_events_ynh_osquery_id_foreign` FOREIGN KEY (`ynh_osquery_id`) REFERENCES `ynh_osquery` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ynh_osquery_latest_events_ynh_server_id_foreign` FOREIGN KEY (`ynh_server_id`) REFERENCES `ynh_servers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_osquery_packages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_osquery_packages` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `ynh_server_id` bigint(20) unsigned NOT NULL,
  `os` varchar(191) NOT NULL,
  `os_version` varchar(191) NOT NULL,
  `package` varchar(191) NOT NULL,
  `package_version` varchar(191) NOT NULL,
  `cves` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`cves`)),
  `ynh_cve_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ynh_osquery_packages_ynh_server_id_foreign` (`ynh_server_id`),
  KEY `ynh_osquery_packages_os_index` (`os`),
  KEY `ynh_osquery_packages_os_version_index` (`os_version`),
  KEY `ynh_osquery_packages_package_index` (`package`),
  KEY `ynh_osquery_packages_ynh_cve_id_foreign` (`ynh_cve_id`),
  CONSTRAINT `ynh_osquery_packages_ynh_cve_id_foreign` FOREIGN KEY (`ynh_cve_id`) REFERENCES `ynh_cves` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ynh_osquery_packages_ynh_server_id_foreign` FOREIGN KEY (`ynh_server_id`) REFERENCES `ynh_servers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_osquery_rules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_osquery_rules` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `name` varchar(191) NOT NULL,
  `description` varchar(255) NOT NULL,
  `query` varchar(3000) NOT NULL,
  `version` varchar(10) DEFAULT NULL,
  `interval` int(11) NOT NULL DEFAULT 3600,
  `snapshot` tinyint(1) NOT NULL DEFAULT 0,
  `platform` enum('darwin','linux','posix','windows','ubuntu','centos','gentoo','all') NOT NULL DEFAULT 'all',
  `category` varchar(191) DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT 0,
  `attck` varchar(500) DEFAULT NULL,
  `is_ioc` tinyint(1) NOT NULL DEFAULT 0,
  `score` double NOT NULL DEFAULT 0,
  `comments` varchar(1000) DEFAULT NULL,
  `created_by` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ynh_osquery_rules_name_index` (`name`),
  KEY `ynh_osquery_rules_enabled_index` (`enabled`),
  KEY `ynh_osquery_rules_score_index` (`score`),
  KEY `ynh_osquery_rules_created_by_foreign` (`created_by`),
  CONSTRAINT `ynh_osquery_rules_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_ossec_checks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_ossec_checks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `ynh_ossec_policy_id` bigint(20) unsigned NOT NULL,
  `uid` int(11) NOT NULL,
  `title` varchar(500) NOT NULL,
  `description` varchar(5000) NOT NULL,
  `rationale` varchar(2000) NOT NULL,
  `impact` varchar(2000) NOT NULL,
  `remediation` varchar(3000) NOT NULL,
  `references` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`references`)),
  `compliance` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`compliance`)),
  `requirements` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`requirements`)),
  `rule` longtext NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ynh_ossec_checks_uid_unique` (`uid`),
  KEY `ynh_ossec_checks_ynh_ossec_policy_id_foreign` (`ynh_ossec_policy_id`),
  KEY `ynh_ossec_checks_uid_index` (`uid`),
  FULLTEXT KEY `ynh_ossec_checks_index_all` (`title`,`description`,`rationale`,`remediation`),
  CONSTRAINT `ynh_ossec_checks_ynh_ossec_policy_id_foreign` FOREIGN KEY (`ynh_ossec_policy_id`) REFERENCES `ynh_ossec_policies` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_ossec_policies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_ossec_policies` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `uid` varchar(191) NOT NULL,
  `name` varchar(191) NOT NULL,
  `description` varchar(1000) NOT NULL,
  `references` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`references`)),
  `requirements` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`requirements`)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `ynh_ossec_policies_uid_unique` (`uid`),
  KEY `ynh_ossec_policies_uid_index` (`uid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_servers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_servers` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `version` varchar(191) DEFAULT NULL,
  `ip_address` varchar(191) DEFAULT NULL,
  `ssh_port` int(11) DEFAULT NULL,
  `ssh_username` varchar(191) DEFAULT NULL,
  `ssh_public_key` longtext DEFAULT NULL,
  `ssh_private_key` longtext DEFAULT NULL,
  `created_by` bigint(20) unsigned DEFAULT NULL,
  `updated` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `is_ready` tinyint(1) NOT NULL DEFAULT 0,
  `secret` varchar(191) DEFAULT NULL,
  `ip_address_v6` varchar(191) DEFAULT NULL,
  `is_frozen` tinyint(1) NOT NULL DEFAULT 0,
  `added_with_curl` tinyint(1) NOT NULL DEFAULT 0,
  `platform` enum('darwin','linux','posix','windows','ubuntu','centos','gentoo') NOT NULL DEFAULT 'linux',
  PRIMARY KEY (`id`),
  KEY `ynh_servers_ip_address_index` (`ip_address`),
  KEY `ynh_servers_user_id_foreign` (`created_by`),
  KEY `ynh_servers_secret_index` (`secret`),
  KEY `ynh_servers_ip_address_v6_index` (`ip_address_v6`),
  CONSTRAINT `ynh_servers_user_id_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_ssh_traces`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_ssh_traces` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `ynh_server_id` bigint(20) unsigned NOT NULL,
  `uid` varchar(191) NOT NULL,
  `order` int(11) NOT NULL,
  `state` enum('pending','in_progress','done','errored') NOT NULL,
  `trace` varchar(512) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `ynh_ssh_traces_user_id_foreign` (`user_id`),
  KEY `ynh_ssh_traces_ynh_server_id_foreign` (`ynh_server_id`),
  CONSTRAINT `ynh_ssh_traces_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ynh_ssh_traces_ynh_server_id_foreign` FOREIGN KEY (`ynh_server_id`) REFERENCES `ynh_servers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ynh_trials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `ynh_trials` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `created_by` bigint(20) unsigned DEFAULT NULL,
  `hash` varchar(256) NOT NULL,
  `domain` varchar(100) DEFAULT NULL,
  `subdomains` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`subdomains`)),
  `honeypots` tinyint(1) NOT NULL DEFAULT 0,
  `email` varchar(100) DEFAULT NULL,
  `completed` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `ynh_trials_created_by_foreign` (`created_by`),
  KEY `ynh_trials_hash_index` (`hash`),
  CONSTRAINT `ynh_trials_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

/*M!999999\- enable the sandbox mode */ 
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (1,'2019_12_14_000001_create_personal_access_tokens_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (2,'2020_06_07_150642_create_cache_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (3,'2024_03_29_225419_create_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (4,'2024_03_29_225420_create_permission_roles_tables',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (5,'2024_03_29_225435_create_categories_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (6,'2024_03_29_225523_create_themes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (7,'2024_03_29_225656_create_changelogs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (8,'2024_03_29_225657_create_changelog_user_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (9,'2024_03_29_225729_create_api_keys_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (10,'2024_03_29_225928_create_notifications_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (11,'2024_03_29_230148_create_pages_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (12,'2024_03_29_230255_create_password_resets_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (13,'2024_03_29_230312_create_plans_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (14,'2024_03_29_230313_create_subscriptions_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (15,'2024_03_29_230316_create_posts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (16,'2024_03_29_230531_create_settings_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (17,'2024_03_29_230541_create_theme_options_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (18,'2024_03_29_230648_create_key_values_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (19,'2024_04_24_000001_add_user_social_provider_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (20,'2024_04_24_000002_update_passwords_field_to_be_nullable',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (21,'2024_05_07_000003_add_two_factor_auth_columns',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (22,'2024_06_26_224315_create_forms_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (23,'2024_07_31_133819_add_description_to_roles_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (24,'2025_01_01_000000_add_notification_preferences_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (25,'2025_01_01_100000_add_social_links_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (26,'2025_02_19_101241_change_user_social_provider_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (27,'2025_06_07_184122_create_table_app_config',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (28,'2025_06_08_114525_create_am_alerts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (29,'2025_06_08_114525_create_am_assets_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (30,'2025_06_08_114525_create_am_assets_tags_hashes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (31,'2025_06_08_114525_create_am_assets_tags_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (32,'2025_06_08_114525_create_am_attackers_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (33,'2025_06_08_114525_create_am_hidden_alerts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (34,'2025_06_08_114525_create_am_honeypots_events_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (35,'2025_06_08_114525_create_am_honeypots_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (36,'2025_06_08_114525_create_am_ports_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (37,'2025_06_08_114525_create_am_ports_tags_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (38,'2025_06_08_114525_create_am_scans_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (39,'2025_06_08_114525_create_am_screenshots_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (40,'2025_06_08_114525_create_cb_chunks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (41,'2025_06_08_114525_create_cb_chunks_tags_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (42,'2025_06_08_114525_create_cb_collections_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (43,'2025_06_08_114525_create_cb_conversations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (44,'2025_06_08_114525_create_cb_files_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (45,'2025_06_08_114525_create_cb_prompts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (46,'2025_06_08_114525_create_cb_scheduled_tasks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (47,'2025_06_08_114525_create_cb_tables_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (48,'2025_06_08_114525_create_cb_templates_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (49,'2025_06_08_114525_create_failed_jobs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (50,'2025_06_08_114525_create_health_check_result_history_items_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (51,'2025_06_08_114525_create_jobs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (52,'2025_06_08_114525_create_saml2_tenants_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (53,'2025_06_08_114525_create_t_facts_items_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (54,'2025_06_08_114525_create_t_facts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (55,'2025_06_08_114525_create_t_items_items_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (56,'2025_06_08_114525_create_t_items_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (57,'2025_06_08_114525_create_tcb_stories_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (58,'2025_06_08_114525_create_telescope_entries_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (59,'2025_06_08_114525_create_telescope_entries_tags_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (60,'2025_06_08_114525_create_telescope_monitoring_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (61,'2025_06_08_114525_create_tenants_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (62,'2025_06_08_114525_create_ynh_applications_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (63,'2025_06_08_114525_create_ynh_backups_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (64,'2025_06_08_114525_create_ynh_cves_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (65,'2025_06_08_114525_create_ynh_domains_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (66,'2025_06_08_114525_create_ynh_frameworks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (67,'2025_06_08_114525_create_ynh_mitre_attck_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (68,'2025_06_08_114525_create_ynh_nginx_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (69,'2025_06_08_114525_create_ynh_osquery_events_counts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (70,'2025_06_08_114525_create_ynh_osquery_latest_events_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (71,'2025_06_08_114525_create_ynh_osquery_packages_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (72,'2025_06_08_114525_create_ynh_osquery_rules_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (73,'2025_06_08_114525_create_ynh_osquery_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (74,'2025_06_08_114525_create_ynh_ossec_checks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (75,'2025_06_08_114525_create_ynh_ossec_policies_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (76,'2025_06_08_114525_create_ynh_overview_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (77,'2025_06_08_114525_create_ynh_permissions_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (78,'2025_06_08_114525_create_ynh_servers_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (79,'2025_06_08_114525_create_ynh_ssh_traces_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (80,'2025_06_08_114525_create_ynh_trials_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (81,'2025_06_08_114525_create_ynh_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (82,'2025_06_08_114526_add_column_customer_id_to_table_users',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (83,'2025_06_08_114526_create_v_authorized_keys_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (84,'2025_06_08_114526_create_v_dismissed_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (85,'2025_06_08_114526_create_v_etc_hosts_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (86,'2025_06_08_114526_create_v_etc_services_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (87,'2025_06_08_114526_create_v_groups_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (88,'2025_06_08_114526_create_v_kernel_modules_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (89,'2025_06_08_114526_create_v_ld_preload_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (90,'2025_06_08_114526_create_v_logins_and_logouts_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (91,'2025_06_08_114526_create_v_network_interfaces_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (92,'2025_06_08_114526_create_v_packages_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (93,'2025_06_08_114526_create_v_processes_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (94,'2025_06_08_114526_create_v_processes_with_bound_network_sockets_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (95,'2025_06_08_114526_create_v_processes_with_open_network_sockets_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (96,'2025_06_08_114526_create_v_scheduled_tasks_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (97,'2025_06_08_114526_create_v_services_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (98,'2025_06_08_114526_create_v_shell_history_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (99,'2025_06_08_114526_create_v_startup_items_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (100,'2025_06_08_114526_create_v_suid_binaries_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (101,'2025_06_08_114526_create_v_user_accounts_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (102,'2025_06_08_114526_create_v_user_ssh_keys_view',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (103,'2025_06_08_114528_add_foreign_keys_to_am_alerts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (104,'2025_06_08_114528_add_foreign_keys_to_am_assets_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (105,'2025_06_08_114528_add_foreign_keys_to_am_assets_tags_hashes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (106,'2025_06_08_114528_add_foreign_keys_to_am_assets_tags_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (107,'2025_06_08_114528_add_foreign_keys_to_am_hidden_alerts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (108,'2025_06_08_114528_add_foreign_keys_to_am_honeypots_events_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (109,'2025_06_08_114528_add_foreign_keys_to_am_honeypots_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (110,'2025_06_08_114528_add_foreign_keys_to_am_ports_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (111,'2025_06_08_114528_add_foreign_keys_to_am_ports_tags_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (112,'2025_06_08_114528_add_foreign_keys_to_am_scans_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (113,'2025_06_08_114528_add_foreign_keys_to_am_screenshots_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (114,'2025_06_08_114528_add_foreign_keys_to_cb_chunks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (115,'2025_06_08_114528_add_foreign_keys_to_cb_chunks_tags_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (116,'2025_06_08_114528_add_foreign_keys_to_cb_collections_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (117,'2025_06_08_114528_add_foreign_keys_to_cb_conversations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (118,'2025_06_08_114528_add_foreign_keys_to_cb_files_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (119,'2025_06_08_114528_add_foreign_keys_to_cb_prompts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (120,'2025_06_08_114528_add_foreign_keys_to_cb_scheduled_tasks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (121,'2025_06_08_114528_add_foreign_keys_to_cb_tables_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (122,'2025_06_08_114528_add_foreign_keys_to_cb_templates_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (123,'2025_06_08_114528_add_foreign_keys_to_saml2_tenants_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (124,'2025_06_08_114528_add_foreign_keys_to_t_facts_items_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (125,'2025_06_08_114528_add_foreign_keys_to_t_facts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (126,'2025_06_08_114528_add_foreign_keys_to_t_items_items_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (127,'2025_06_08_114528_add_foreign_keys_to_t_items_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (128,'2025_06_08_114528_add_foreign_keys_to_telescope_entries_tags_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (129,'2025_06_08_114528_add_foreign_keys_to_ynh_applications_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (130,'2025_06_08_114528_add_foreign_keys_to_ynh_backups_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (131,'2025_06_08_114528_add_foreign_keys_to_ynh_domains_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (132,'2025_06_08_114528_add_foreign_keys_to_ynh_nginx_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (133,'2025_06_08_114528_add_foreign_keys_to_ynh_osquery_events_counts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (134,'2025_06_08_114528_add_foreign_keys_to_ynh_osquery_latest_events_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (135,'2025_06_08_114528_add_foreign_keys_to_ynh_osquery_packages_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (136,'2025_06_08_114528_add_foreign_keys_to_ynh_osquery_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (137,'2025_06_08_114528_add_foreign_keys_to_ynh_ossec_checks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (138,'2025_06_08_114528_add_foreign_keys_to_ynh_overview_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (139,'2025_06_08_114528_add_foreign_keys_to_ynh_permissions_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (140,'2025_06_08_114528_add_foreign_keys_to_ynh_servers_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (141,'2025_06_08_114528_add_foreign_keys_to_ynh_ssh_traces_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (142,'2025_06_08_114528_add_foreign_keys_to_ynh_trials_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (143,'2025_06_08_114528_add_foreign_keys_to_ynh_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (144,'2025_06_14_124149_create_sqlout_index_for_mysql',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (145,'2025_06_16_210700_drop_table_ynh_overview',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (146,'2025_06_20_092300_drop_table_ynh_osquery_events_count',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (147,'2025_06_26_154112_add_column_ynh_password_to_table_users',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (148,'2025_07_08_173412_add_column_superset_id_to_table_users',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (149,'2025_07_11_170649_create_cb_vectors_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (150,'2025_07_11_170650_create_cb_vectors_index',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (151,'2025_07_16_143209_create_sessions_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (152,'2025_08_25_161509_update_features_table_plans',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (153,'2025_09_04_175309_create_table_app_traces',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (154,'2025_09_12_112800_add_column_currency_to_table_plans',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (155,'2025_09_15_160200_add_column_created_by_to_table_ynh_osquery_rules',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (156,'2025_10_03_161355_create_invitations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (157,'2025_10_20_131900_add_last_warning_to_cb_tables_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (158,'2025_12_01_151805_remove_unique_constraints_from_am_assets_tags_hashes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (159,'2025_12_07_161800_add_condition_to_cb_scheduled_tasks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (160,'2025_12_18_134500_add_enabled_to_cb_scheduled_tasks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (161,'2025_12_18_150300_rename_condition_to_trigger_in_cb_scheduled_tasks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (162,'2025_12_18_160500_create_cb_agent_settings_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (163,'2025_12_18_181900_add_last_email_sent_at_to_cb_scheduled_tasks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (164,'2025_12_20_165900_create_table_cb_remote_actions',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (165,'2025_12_20_193500_add_column_headers_to_table_cb_remote_actions',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (166,'2025_12_22_105248_rename_user_id_to_created_by_in_ynh_backups',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (167,'2025_12_23_130623_rename_user_id_to_created_by_in_ynh_servers',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (168,'2025_12_23_140045_remove_views_from_am_assets_tags_hashes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (169,'2025_12_29_120800_add_column_examples_to_table_cb_remote_actions',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (170,'2025_12_30_113445_change_response_template_to_text_in_cb_remote_actions_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (171,'2025_12_31_110946_add_deletion_fields_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (172,'2025_12_31_120750_create_activity_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (173,'2025_12_31_144607_add_privacy_settings_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (174,'2026_01_05_170945_update_views',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (175,'2026_01_14_000000_add_ai_remediation_to_am_alerts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (176,'2026_01_22_000000_drop_osquery_views',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (177,'2026_01_26_151824_associate_existing_notes_with_features',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (178,'2026_02_02_184900_drop_table_tcb_stories',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (179,'2026_02_03_202100_compress_rows_of_table_ynh_osquery',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (180,'2026_02_03_210900_index_table_ynh_osquery',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (181,'2026_02_03_221100_drop_view_v_dismissed',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (182,'2026_02_11_131721_add_created_by_to_cb_remote_actions_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (183,'2026_02_18_154400_drop_table_ynh_nginx',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (184,'2026_02_18_170000_add_telegram_fields_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (185,'2026_02_19_150000_drop_table_ynh_backups',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (186,'2026_02_20_114559_add_whatsapp_fields_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (187,'2026_02_20_165859_update_whatsapp_fields_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (188,'2026_02_20_170759_update_whatsapp_fields_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (189,'2026_03_02_140556_add_telegram_chat_id_and_whatsapp_recipient_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (190,'2026_03_02_201149_add_run_once_to_cb_scheduled_tasks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (191,'2026_03_04_082647_add_deletion_scheduled_at_to_tenants_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (192,'2026_03_04_083453_add_is_cleanup_excluded_to_tenants_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (193,'2026_03_18_000000_add_false_positive_to_am_alerts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (194,'2026_03_18_144434_add_fusionlive_credentials_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (195,'2026_03_24_105910_create_cb_traces_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (196,'2026_03_24_111340_add_thread_id_to_cb_traces_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (197,'2026_04_17_040156_create_am_leaks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (198,'2026_04_17_040556_rename_user_id_to_created_by_in_am_leaks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (199,'2026_04_17_044931_add_leak_type_to_am_leaks_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (200,'2026_05_20_164949_add_has_no_ip_to_am_assets_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (201,'2026_05_20_184525_remove_has_no_ip_from_am_assets_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (202,'2026_05_28_130612_add_auto_monitor_new_assets_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (203,'2026_05_28_133224_move_auto_monitor_to_asset_level',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (204,'2026_07_07_144120_drop_cb_traces_table',2);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (205,'2026_08_02_170400_drop_ynh_permissions_domains_applications_tables',3);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (206,'2026_08_02_171838_drop_ynh_users_table',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (207,'2026_07_23_000000_add_ossec_rule_result_osquery_rule',5);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (208,'2026_11_07_081505_create_translations_table',5);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (209,'2026_12_20_120000_drop_fusionlive_credentials_from_users_table',6);
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
