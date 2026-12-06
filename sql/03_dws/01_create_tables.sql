USE olist;

CREATE TABLE IF NOT EXISTS dws_trade_user_order_day (
  customer_id    STRING,
  order_count    BIGINT,
  item_count     BIGINT,
  gmv            DECIMAL(14,2),
  freight_total  DECIMAL(14,2)
)
PARTITIONED BY (dt STRING)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dws_trade_seller_order_day (
  seller_id      STRING,
  order_count    BIGINT,
  item_count     BIGINT,
  gmv            DECIMAL(14,2),
  freight_total  DECIMAL(14,2)
)
PARTITIONED BY (dt STRING)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dws_trade_category_order_day (
  category_name  STRING,
  order_count    BIGINT,
  item_count     BIGINT,
  gmv            DECIMAL(14,2)
)
PARTITIONED BY (dt STRING)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS dws_trade_platform_day (
  order_count          BIGINT,
  customer_count       BIGINT,
  item_count           BIGINT,
  gmv                  DECIMAL(14,2),
  freight_total        DECIMAL(14,2),
  payment_total        DECIMAL(14,2),
  delivered_count      BIGINT,
  late_order_count     BIGINT,
  review_count         BIGINT,
  avg_review_score     DECIMAL(4,2)
)
PARTITIONED BY (dt STRING)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');
