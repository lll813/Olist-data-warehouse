SELECT @@port AS port, @@hostname AS host, DATABASE() AS cur_db;

CREATE DATABASE IF NOT EXISTS olist_report
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE olist_report;

DROP TABLE IF EXISTS ads_platform_kpi;

CREATE TABLE ads_platform_kpi (
  gmv                  decimal(16,2) COMMENT '全期GMV=sum(items.price)',
  order_count          bigint        COMMENT '订单数',
  item_count           bigint        COMMENT '订单商品项数',
  freight_total        decimal(16,2) COMMENT '运费总额',
  payment_total        decimal(16,2) COMMENT '支付总额',
  avg_order_value      decimal(16,2) COMMENT '客单价',
  avg_daily_gmv        decimal(16,2) COMMENT '日均GMV(分母774天连续日历)',
  avg_daily_customers  decimal(16,2) COMMENT '日均下单客户数',
  delivered_count      bigint        COMMENT '已送达订单数',
  late_order_count     bigint        COMMENT '迟到订单数',
  late_rate            decimal(10,6) COMMENT '迟到率',
  review_count         bigint        COMMENT '评价数',
  avg_review_score     decimal(4,2)  COMMENT '平均评分'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全期核心KPI大卡片(1行)';

DROP TABLE IF EXISTS ads_gmv_monthly;

CREATE TABLE ads_gmv_monthly (
  yr              int           COMMENT '年',
  mon             int           COMMENT '月',
  ym              varchar(16)   COMMENT 'YYYY-MM',
  gmv             decimal(16,2) COMMENT '当月GMV',
  order_count     bigint        COMMENT '当月订单数',
  item_count      bigint        COMMENT '当月商品项数',
  avg_order_value decimal(16,2) COMMENT '当月客单价',
  mom_growth      decimal(10,6) COMMENT '环比,首月为NULL',
  PRIMARY KEY (yr, mon)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='月度GMV趋势(25行)';

DROP TABLE IF EXISTS ads_category_topn;

CREATE TABLE ads_category_topn (
  rank_no       int           COMMENT '排名',
  category_name varchar(128)  COMMENT '品类名(英文)',
  gmv           decimal(16,2) COMMENT '品类GMV',
  order_count   bigint        COMMENT '订单数',
  item_count    bigint        COMMENT '商品项数',
  gmv_share     decimal(10,6) COMMENT '占全期GMV比',
  PRIMARY KEY (rank_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='品类GMV Top10(10行)';

DROP TABLE IF EXISTS ads_seller_topn;

CREATE TABLE ads_seller_topn (
  rank_no     int          COMMENT '排名',
  seller_id   varchar(64)  COMMENT '卖家ID',
  gmv         decimal(16,2) COMMENT '卖家GMV',
  order_count bigint       COMMENT '订单数',
  item_count  bigint       COMMENT '商品项数',
  PRIMARY KEY (rank_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='卖家GMV Top10(10行)';

DROP TABLE IF EXISTS ads_repurchase;

CREATE TABLE ads_repurchase (
  total_customers          bigint        COMMENT '真实用户数(customer_unique_id)',
  repurchase_customers     bigint        COMMENT '下单>=2单的用户数',
  repurchase_rate          decimal(10,6) COMMENT '复购率',
  avg_orders_per_customer  decimal(10,6) COMMENT '人均下单数'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='复购率(1行)';

DROP TABLE IF EXISTS ads_delivery_quality;

CREATE TABLE ads_delivery_quality (
  customer_state     varchar(16)   COMMENT '客户州缩写',
  delivered_count    bigint        COMMENT '已送达订单数',
  late_order_count   bigint        COMMENT '迟到订单数',
  late_rate          decimal(10,6) COMMENT '迟到率',
  avg_delivery_days  decimal(10,2) COMMENT '平均实际配送天数',
  avg_estimated_days decimal(10,2) COMMENT '平均预计配送天数',
  PRIMARY KEY (customer_state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='各州配送质量(27行)';

CREATE USER IF NOT EXISTS 'olist_dw'@'%' IDENTIFIED BY 'YOUR_PASSWORD';

GRANT ALL PRIVILEGES ON olist_report.* TO 'olist_dw'@'%';

FLUSH PRIVILEGES;
