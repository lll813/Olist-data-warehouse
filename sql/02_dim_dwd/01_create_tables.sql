USE olist;

CREATE TABLE IF NOT EXISTS dim_customer (
  customer_unique_id       STRING,
  customer_id              STRING,
  customer_zip_code_prefix STRING,
  customer_city            STRING,
  customer_state           STRING
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dim_product (
  product_id                    STRING,
  product_category_name         STRING,
  product_category_name_english STRING,
  product_name_length           INT,
  product_description_length    INT,
  product_photos_qty            INT,
  product_weight_g              INT,
  product_length_cm             INT,
  product_height_cm             INT,
  product_width_cm              INT
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dim_seller (
  seller_id              STRING,
  seller_zip_code_prefix STRING,
  seller_city            STRING,
  seller_state           STRING
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dim_geolocation (
  zip_code_prefix    STRING,
  geolocation_lat    DOUBLE,
  geolocation_lng    DOUBLE,
  geolocation_city   STRING,
  geolocation_state  STRING
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dim_date (
  date_id       STRING,
  yr            INT,
  qtr           INT,
  mon           INT,
  day_of_month  INT,
  day_of_week   INT,
  week_of_year  INT
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dwd_order_info (
  order_id                         STRING,
  customer_id                      STRING,
  customer_unique_id               STRING,
  order_status                     STRING,
  order_purchase_timestamp         TIMESTAMP,
  order_approved_at                TIMESTAMP,
  order_delivered_carrier_date     TIMESTAMP,
  order_delivered_customer_date    TIMESTAMP,
  order_estimated_delivery_date    TIMESTAMP,
  delivery_days                    INT,
  estimated_delivery_days          INT,
  is_late                          INT
)
PARTITIONED BY (dt STRING)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dwd_order_items (
  order_id            STRING,
  order_item_id       INT,
  product_id          STRING,
  seller_id           STRING,
  shipping_limit_date TIMESTAMP,
  price               DECIMAL(12,2),
  freight_value       DECIMAL(12,2)
)
PARTITIONED BY (dt STRING)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dwd_payment (
  order_id             STRING,
  payment_sequential   INT,
  payment_type         STRING,
  payment_installments INT,
  payment_value        DECIMAL(12,2)
)
PARTITIONED BY (dt STRING)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dwd_review (
  review_id               STRING,
  order_id                STRING,
  review_score            INT,
  review_comment_title    STRING,
  review_comment_message  STRING,
  review_creation_date    TIMESTAMP,
  review_answer_timestamp TIMESTAMP
)
PARTITIONED BY (dt STRING)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');
