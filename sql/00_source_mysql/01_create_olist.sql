DROP DATABASE IF EXISTS olist;

CREATE DATABASE olist DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

USE olist;

CREATE TABLE olist_customers (
    customer_id              VARCHAR(32)  NOT NULL COMMENT '下单身份ID',
    customer_unique_id       VARCHAR(32)           COMMENT '真实客户ID，复购分析用这个',
    customer_zip_code_prefix INT                   COMMENT '邮编前缀',
    customer_city            VARCHAR(128)          COMMENT '城市',
    customer_state           VARCHAR(8)            COMMENT '州(巴西UF)',
    PRIMARY KEY (customer_id),
    KEY idx_unique_id (customer_unique_id),
    KEY idx_zip (customer_zip_code_prefix)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='客户维度，全量同步';

DROP TABLE IF EXISTS olist_orders;

CREATE TABLE olist_orders (
    order_id                         VARCHAR(32) NOT NULL COMMENT '订单ID',
    customer_id                      VARCHAR(32)          COMMENT '客户ID',
    order_status                     VARCHAR(32)          COMMENT 'delivered/shipped/canceled/...',
    order_purchase_timestamp         DATETIME             COMMENT '下单时间，按天回放的切片依据',
    order_approved_at                DATETIME             COMMENT '支付审批时间',
    order_delivered_carrier_date     DATETIME             COMMENT '交给物流时间',
    order_delivered_customer_date    DATETIME             COMMENT '送达客户时间',
    order_estimated_delivery_date    DATETIME             COMMENT '预计送达时间',
    PRIMARY KEY (order_id),
    KEY idx_customer (customer_id),
    KEY idx_status (order_status),
    KEY idx_purchase (order_purchase_timestamp)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单主表，新增及变化同步';

DROP TABLE IF EXISTS olist_order_items;

CREATE TABLE olist_order_items (
    order_id            VARCHAR(32)    NOT NULL,
    order_item_id       INT            NOT NULL COMMENT '订单内商品序号',
    product_id          VARCHAR(32)             COMMENT '商品ID',
    seller_id           VARCHAR(32)             COMMENT '卖家ID',
    shipping_limit_date DATETIME                COMMENT '发货截止',
    price               DECIMAL(12,2)           COMMENT '商品价格（GMV口径之一）',
    freight_value       DECIMAL(12,2)           COMMENT '运费',
    PRIMARY KEY (order_id, order_item_id),
    KEY idx_product (product_id),
    KEY idx_seller (seller_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单明细事实表，增量同步';

DROP TABLE IF EXISTS olist_order_payments;

CREATE TABLE olist_order_payments (
    order_id             VARCHAR(32)   NOT NULL,
    payment_sequential   INT           NOT NULL COMMENT '同一订单的支付序号',
    payment_type         VARCHAR(32)            COMMENT 'credit_card/boleto/voucher/debit_card',
    payment_installments INT                    COMMENT '分期数',
    payment_value        DECIMAL(12,2)          COMMENT '实付金额（GMV口径之一）',
    PRIMARY KEY (order_id, payment_sequential),
    KEY idx_type (payment_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='支付事实表，增量同步';

DROP TABLE IF EXISTS olist_order_reviews;

CREATE TABLE olist_order_reviews (
    review_id               VARCHAR(32) NOT NULL,
    order_id                VARCHAR(32)          COMMENT '订单ID',
    review_score            TINYINT              COMMENT '1~5分',
    review_comment_title    VARCHAR(512)         COMMENT '评论标题',
    review_comment_message  TEXT                 COMMENT '评论正文',
    review_creation_date    DATETIME             COMMENT '评论时间',
    review_answer_timestamp DATETIME             COMMENT '商家回复时间',
    PRIMARY KEY (review_id),
    KEY idx_order (order_id),
    KEY idx_score (review_score)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评价事实表，增量同步';

DROP TABLE IF EXISTS olist_products;

CREATE TABLE olist_products (
    product_id                    VARCHAR(32) NOT NULL,
    product_category_name         VARCHAR(128)         COMMENT '葡语品类名，关联翻译表',
    product_name_lenght           INT                  COMMENT '原名拼写错误，保留',
    product_description_lenght    INT                  COMMENT '原名拼写错误，保留',
    product_photos_qty            INT,
    product_weight_g              INT,
    product_length_cm             INT,
    product_height_cm             INT,
    product_width_cm              INT,
    PRIMARY KEY (product_id),
    KEY idx_category (product_category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='商品维度，全量同步';

DROP TABLE IF EXISTS olist_sellers;

CREATE TABLE olist_sellers (
    seller_id              VARCHAR(32) NOT NULL,
    seller_zip_code_prefix INT,
    seller_city            VARCHAR(128),
    seller_state           VARCHAR(8),
    PRIMARY KEY (seller_id),
    KEY idx_zip (seller_zip_code_prefix)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='卖家维度，全量同步';

DROP TABLE IF EXISTS olist_geolocation;

CREATE TABLE olist_geolocation (
    geolocation_zip_code_prefix INT,
    geolocation_lat             DECIMAL(12,6),
    geolocation_lng             DECIMAL(12,6),
    geolocation_city            VARCHAR(128),
    geolocation_state           VARCHAR(8),
    KEY idx_zip (geolocation_zip_code_prefix)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='地理维度，全量同步，无主键';

DROP TABLE IF EXISTS product_category_name_translation;

CREATE TABLE product_category_name_translation (
    product_category_name         VARCHAR(128) NOT NULL,
    product_category_name_english VARCHAR(128),
    PRIMARY KEY (product_category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='品类字典，全量同步';
