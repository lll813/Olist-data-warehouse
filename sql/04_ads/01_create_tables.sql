USE olist;

CREATE TABLE IF NOT EXISTS ads_platform_kpi (
  gmv                 DECIMAL(16,2),
  order_count         BIGINT,
  item_count          BIGINT,
  freight_total       DECIMAL(16,2),
  payment_total       DECIMAL(16,2),
  avg_order_value     DECIMAL(12,2),
  avg_daily_gmv       DECIMAL(14,2),
  avg_daily_customers DECIMAL(12,2),
  delivered_count     BIGINT,
  late_order_count    BIGINT,
  late_rate           DECIMAL(10,6),
  review_count        BIGINT,
  avg_review_score    DECIMAL(4,2)
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS ads_gmv_monthly (
  yr              INT,
  mon             INT,
  ym              STRING,
  gmv             DECIMAL(16,2),
  order_count     BIGINT,
  item_count      BIGINT,
  avg_order_value DECIMAL(12,2),
  mom_growth      DECIMAL(10,6)
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS ads_category_topn (
  rank_no       INT,
  category_name STRING,
  gmv           DECIMAL(16,2),
  order_count   BIGINT,
  item_count    BIGINT,
  gmv_share     DECIMAL(10,6)
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS ads_seller_topn (
  rank_no     INT,
  seller_id   STRING,
  gmv         DECIMAL(16,2),
  order_count BIGINT,
  item_count  BIGINT
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS ads_repurchase (
  total_customers          BIGINT,
  repurchase_customers     BIGINT,
  repurchase_rate          DECIMAL(10,6),
  avg_orders_per_customer  DECIMAL(10,6)
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');

CREATE TABLE IF NOT EXISTS ads_delivery_quality (
  customer_state     STRING,
  delivered_count    BIGINT,
  late_order_count   BIGINT,
  late_rate          DECIMAL(10,6),
  avg_delivery_days  DECIMAL(10,2),
  avg_estimated_days DECIMAL(10,2)
)
STORED AS ORC
TBLPROPERTIES ('orc.compress'='SNAPPY');
