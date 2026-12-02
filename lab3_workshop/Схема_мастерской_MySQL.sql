-- Мастерская ремонта техники. Лабораторная работа №3
-- MySQL 8.0.16+. Выполнять в выбранной пустой базе данных.
-- DDL получен из DataModal расширением StarUML и дополнен ограничениями.
SET NAMES utf8mb4;

CREATE TABLE `users` (
    `user_id` BIGINT NOT NULL AUTO_INCREMENT,
    `role` VARCHAR(16) NOT NULL,
    `full_name` VARCHAR(120) NOT NULL,
    `login` VARCHAR(64) NOT NULL,
    `password_hash` VARCHAR(255) NOT NULL,
    `phone` VARCHAR(24),
    `email` VARCHAR(254),
    `is_blocked` BOOLEAN NOT NULL,
    `specialty` VARCHAR(120),
    `job_title` VARCHAR(120),
    PRIMARY KEY (`user_id`),
    UNIQUE (`login`),
    CONSTRAINT ck_users_role CHECK (role IN ('CLIENT', 'MASTER', 'ADMIN'))
) ENGINE=InnoDB;

CREATE TABLE `device_types` (
    `type_id` BIGINT NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(80) NOT NULL,
    PRIMARY KEY (`type_id`),
    UNIQUE (`name`)
) ENGINE=InnoDB;

CREATE TABLE `reception_slots` (
    `slot_id` BIGINT NOT NULL AUTO_INCREMENT,
    `starts_at` DATETIME NOT NULL,
    `ends_at` DATETIME NOT NULL,
    PRIMARY KEY (`slot_id`),
    UNIQUE (`starts_at`),
    CONSTRAINT ck_slot_times CHECK (ends_at > starts_at)
) ENGINE=InnoDB;

CREATE TABLE `repair_orders` (
    `order_id` BIGINT NOT NULL AUTO_INCREMENT,
    `order_number` VARCHAR(24) NOT NULL,
    `client_id` BIGINT NOT NULL,
    `master_id` BIGINT,
    `accepted_by_id` BIGINT,
    `type_id` BIGINT NOT NULL,
    `slot_id` BIGINT,
    `manufacturer` VARCHAR(80) NOT NULL,
    `device_model` VARCHAR(120) NOT NULL,
    `reported_issue` TEXT NOT NULL,
    `created_at` DATETIME NOT NULL,
    `status` VARCHAR(32) NOT NULL,
    `cancel_reason` VARCHAR(255),
    PRIMARY KEY (`order_id`),
    UNIQUE (`order_number`),
    UNIQUE (`slot_id`),
    CONSTRAINT ck_order_status CHECK (status IN ('NEW', 'DIAGNOSIS', 'AWAITING_APPROVAL', 'AWAITING_PARTS', 'IN_REPAIR', 'READY_FOR_PICKUP', 'CLOSED', 'CANCELLED')),
    CONSTRAINT ck_order_cancellation CHECK (status <> 'CANCELLED' OR (cancel_reason IS NOT NULL AND CHAR_LENGTH(TRIM(cancel_reason)) > 0))
) ENGINE=InnoDB;

CREATE TABLE `diagnoses` (
    `diagnosis_id` BIGINT NOT NULL AUTO_INCREMENT,
    `order_id` BIGINT NOT NULL,
    `master_id` BIGINT NOT NULL,
    `diagnosed_at` DATETIME NOT NULL,
    `finding` TEXT NOT NULL,
    `recommendations` TEXT,
    PRIMARY KEY (`diagnosis_id`)
) ENGINE=InnoDB;

CREATE TABLE `payments` (
    `payment_id` BIGINT NOT NULL AUTO_INCREMENT,
    `order_id` BIGINT NOT NULL,
    `registered_at` DATETIME NOT NULL,
    `amount` DECIMAL(12,2) NOT NULL,
    `status` VARCHAR(16) NOT NULL,
    PRIMARY KEY (`payment_id`),
    CONSTRAINT ck_payment_amount CHECK (amount > 0),
    CONSTRAINT ck_payment_status CHECK (status IN ('PENDING', 'CONFIRMED', 'FAILED'))
) ENGINE=InnoDB;

CREATE TABLE `estimates` (
    `estimate_id` BIGINT NOT NULL AUTO_INCREMENT,
    `order_id` BIGINT NOT NULL,
    `version_no` INT NOT NULL,
    `created_at` DATETIME NOT NULL,
    `total` DECIMAL(12,2) NOT NULL,
    `decision` VARCHAR(16),
    `decided_at` DATETIME,
    PRIMARY KEY (`estimate_id`),
    UNIQUE (`order_id`, `version_no`),
    CONSTRAINT ck_estimate_version CHECK (version_no > 0),
    CONSTRAINT ck_estimate_total CHECK (total >= 0),
    CONSTRAINT ck_estimate_decision CHECK ((decision IS NULL AND decided_at IS NULL) OR (decision IS NOT NULL AND decision IN ('APPROVED', 'REJECTED') AND decided_at IS NOT NULL))
) ENGINE=InnoDB;

CREATE TABLE `services` (
    `service_id` BIGINT NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(120) NOT NULL,
    `current_price` DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (`service_id`),
    UNIQUE (`name`),
    CONSTRAINT ck_service_price CHECK (current_price >= 0)
) ENGINE=InnoDB;

CREATE TABLE `spare_parts` (
    `part_id` BIGINT NOT NULL AUTO_INCREMENT,
    `sku` VARCHAR(48) NOT NULL,
    `name` VARCHAR(120) NOT NULL,
    `current_price` DECIMAL(12,2) NOT NULL,
    `stock_qty` INT NOT NULL,
    PRIMARY KEY (`part_id`),
    UNIQUE (`sku`),
    CONSTRAINT ck_part_price CHECK (current_price >= 0),
    CONSTRAINT ck_part_stock CHECK (stock_qty >= 0)
) ENGINE=InnoDB;

CREATE TABLE `estimate_services` (
    `estimate_id` BIGINT NOT NULL,
    `service_id` BIGINT NOT NULL,
    `quantity` INT NOT NULL,
    `unit_price` DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (`estimate_id`, `service_id`),
    CONSTRAINT ck_estimate_service_quantity CHECK (quantity > 0),
    CONSTRAINT ck_estimate_service_price CHECK (unit_price >= 0)
) ENGINE=InnoDB;

CREATE TABLE `estimate_parts` (
    `estimate_id` BIGINT NOT NULL,
    `part_id` BIGINT NOT NULL,
    `quantity` INT NOT NULL,
    `unit_price` DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (`estimate_id`, `part_id`),
    CONSTRAINT ck_estimate_part_quantity CHECK (quantity > 0),
    CONSTRAINT ck_estimate_part_price CHECK (unit_price >= 0)
) ENGINE=InnoDB;

ALTER TABLE `repair_orders` ADD FOREIGN KEY (`client_id`) REFERENCES `users`(`user_id`);
ALTER TABLE `repair_orders` ADD FOREIGN KEY (`type_id`) REFERENCES `device_types`(`type_id`);
ALTER TABLE `repair_orders` ADD FOREIGN KEY (`master_id`) REFERENCES `users`(`user_id`);
ALTER TABLE `repair_orders` ADD FOREIGN KEY (`accepted_by_id`) REFERENCES `users`(`user_id`);
ALTER TABLE `repair_orders` ADD FOREIGN KEY (`slot_id`) REFERENCES `reception_slots`(`slot_id`);
ALTER TABLE `diagnoses` ADD FOREIGN KEY (`master_id`) REFERENCES `users`(`user_id`);
ALTER TABLE `diagnoses` ADD FOREIGN KEY (`order_id`) REFERENCES `repair_orders`(`order_id`);
ALTER TABLE `payments` ADD FOREIGN KEY (`order_id`) REFERENCES `repair_orders`(`order_id`);
ALTER TABLE `estimates` ADD FOREIGN KEY (`order_id`) REFERENCES `repair_orders`(`order_id`);
ALTER TABLE `estimate_services` ADD FOREIGN KEY (`estimate_id`) REFERENCES `estimates`(`estimate_id`);
ALTER TABLE `estimate_services` ADD FOREIGN KEY (`service_id`) REFERENCES `services`(`service_id`);
ALTER TABLE `estimate_parts` ADD FOREIGN KEY (`estimate_id`) REFERENCES `estimates`(`estimate_id`);
ALTER TABLE `estimate_parts` ADD FOREIGN KEY (`part_id`) REFERENCES `spare_parts`(`part_id`);
