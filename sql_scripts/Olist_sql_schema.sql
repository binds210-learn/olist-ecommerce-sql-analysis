CREATE DATABASE IF NOT EXISTS olist; 
USE olist;

CREATE TABLE IF NOT EXISTS `customers` (
	`customer_id` CHAR(32) NOT NULL,
	`customer_unique_id` CHAR(32) NOT NULL,
	`customer_zip_code_prefix` CHAR(5) NOT NULL,
	`customer_city` VARCHAR(100) NOT NULL,
	`customer_state` CHAR(2) NOT NULL,
	PRIMARY KEY(`customer_id`)
);


CREATE TABLE IF NOT EXISTS `order_items` (
	`order_item_key` INTEGER NOT NULL AUTO_INCREMENT,
	`order_id` CHAR(32) NOT NULL,
	`order_item_id` INTEGER NOT NULL,
	`product_id` CHAR(32) NOT NULL,
	`seller_id` CHAR(32) NOT NULL,
	`shipping_limit_date` DATETIME NOT NULL,
	`price` DECIMAL(10,2) NOT NULL,
	`freight_value` DECIMAL(10,2) NOT NULL,
	PRIMARY KEY(`order_item_key`)
);


CREATE UNIQUE INDEX `order_id_order_item_unique`
ON `order_items` (`order_id`, `order_item_id`);
CREATE TABLE IF NOT EXISTS `orders` (
	`order_id` CHAR(32) NOT NULL,
	`customer_id` CHAR(32) NOT NULL,
	`order_status` VARCHAR(20) NOT NULL,
	`order_purchase_timestamp` DATETIME NOT NULL,
	`order_approved_at` DATETIME,
	`order_delivered_carrier_date` DATETIME,
	`order_delivered_customer_date` DATETIME,
	`order_estimated_delivery_date` DATETIME NOT NULL,
	PRIMARY KEY(`order_id`)
);


CREATE TABLE IF NOT EXISTS `payments` (
	`payment_key` INTEGER NOT NULL AUTO_INCREMENT,
	`order_id` CHAR(32) NOT NULL,
	`payment_sequential` INTEGER NOT NULL,
	`payment_type` VARCHAR(20) NOT NULL,
	`payment_installments` INTEGER NOT NULL,
	`payment_value` DECIMAL(10,2) NOT NULL,
	PRIMARY KEY(`payment_key`)
);


CREATE UNIQUE INDEX `payment_part_unique`
ON `payments` (`order_id`, `payment_sequential`);
CREATE TABLE IF NOT EXISTS `products` (
	`product_id` CHAR(32) NOT NULL,
	`product_category_name` VARCHAR(255) NOT NULL,
	`product_name_length` FLOAT,
	`product_description_length` FLOAT,
	`product_photos_qty` FLOAT,
	`product_weight_gm` FLOAT,
	`product_length_cm` FLOAT,
	`product_height_cm` FLOAT,
	`product_width_cm` FLOAT,
	PRIMARY KEY(`product_id`)
);


CREATE TABLE IF NOT EXISTS `reviews` (
	`review_key` INTEGER NOT NULL AUTO_INCREMENT,
	`review_id` CHAR(32) NOT NULL,
	`order_id` CHAR(32) NOT NULL,
	`review_score` INTEGER NOT NULL,
	`review_comment_title` TEXT(65535),
	`review_comment_message` TEXT(65535),
	`review_creation_date` DATETIME NOT NULL,
	`review_answer_timestamp` DATETIME NOT NULL,
	`message_clean` TEXT(65535),
	PRIMARY KEY(`review_key`)
);


CREATE UNIQUE INDEX `review_order_unique`
ON `reviews` (`review_id`, `order_id`);
CREATE TABLE IF NOT EXISTS `sellers` (
	`seller_id` CHAR(32) NOT NULL,
	`seller_zip_code_prefix` CHAR(5) NOT NULL,
	`seller_city` VARCHAR(100) NOT NULL,
	`seller_state` CHAR(2) NOT NULL,
	PRIMARY KEY(`seller_id`)
);


CREATE TABLE IF NOT EXISTS `translation` (
	`product_category_name` VARCHAR(255) NOT NULL,
	`product_category_name_english` VARCHAR(255) NOT NULL,
	PRIMARY KEY(`product_category_name`)
);


CREATE TABLE IF NOT EXISTS `state` (
	`state_code` CHAR(2) NOT NULL,
	`state_name` VARCHAR(100) NOT NULL,
	`region` VARCHAR(100) NOT NULL,
	PRIMARY KEY(`state_code`)
);


ALTER TABLE `orders`
ADD FOREIGN KEY(`customer_id`) REFERENCES `customers`(`customer_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `order_items`
ADD FOREIGN KEY(`order_id`) REFERENCES `orders`(`order_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `order_items`
ADD FOREIGN KEY(`seller_id`) REFERENCES `sellers`(`seller_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `order_items`
ADD FOREIGN KEY(`product_id`) REFERENCES `products`(`product_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `reviews`
ADD FOREIGN KEY(`order_id`) REFERENCES `orders`(`order_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `products`
ADD FOREIGN KEY(`product_category_name`) REFERENCES `translation`(`product_category_name`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `payments`
ADD FOREIGN KEY(`order_id`) REFERENCES `orders`(`order_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `customers`
ADD FOREIGN KEY(`customer_state`) REFERENCES `state`(`state_code`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `sellers`
ADD FOREIGN KEY(`seller_state`) REFERENCES `state`(`state_code`)
ON UPDATE NO ACTION ON DELETE NO ACTION;