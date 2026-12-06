USE olist;

INSERT OVERWRITE TABLE ads_platform_kpi
SELECT round(sum(p.gmv), 2)                                   AS gmv,
       sum(p.order_count)                                    AS order_count,
       sum(p.item_count)                                     AS item_count,
       round(sum(p.freight_total), 2)                        AS freight_total,
       round(sum(p.payment_total), 2)                        AS payment_total,
       cast(round(sum(p.gmv) / sum(p.order_count), 2) as decimal(12,2)) AS avg_order_value,
       cast(round(sum(p.gmv) / d.days, 2) as decimal(14,2))              AS avg_daily_gmv,
       cast(round(sum(p.customer_count) / d.days, 2) as decimal(12,2))   AS avg_daily_customers,
       sum(p.delivered_count)                               AS delivered_count,
       sum(p.late_order_count)                              AS late_order_count,
       cast(round(sum(p.late_order_count) / sum(p.delivered_count), 6) as decimal(10,6)) AS late_rate,
       sum(p.review_count)                                  AS review_count,
       cast(round(sum(p.avg_review_score * p.review_count) / sum(p.review_count), 2) as decimal(4,2)) AS avg_review_score
FROM dws_trade_platform_day p
CROSS JOIN (SELECT count(*) AS days FROM dim_date) d
GROUP BY d.days;

INSERT OVERWRITE TABLE ads_gmv_monthly
SELECT m.yr, m.mon, m.ym, m.gmv, m.order_count, m.item_count,
       m.avg_order_value,
       CASE WHEN m.prev_gmv IS NOT NULL AND m.prev_gmv > 0
            THEN cast(round((m.gmv - m.prev_gmv) / m.prev_gmv, 6) as decimal(10,6))
            ELSE cast(NULL as decimal(10,6)) END AS mom_growth
FROM (
  SELECT t.yr, t.mon, t.ym, t.gmv, t.order_count, t.item_count, t.avg_order_value,
         lag(t.gmv) OVER (ORDER BY t.ym) AS prev_gmv
  FROM (
    SELECT d.yr, d.mon,
           substr(min(p.dt), 1, 7)                                  AS ym,
           round(sum(p.gmv), 2)                                       AS gmv,
           sum(p.order_count)                                         AS order_count,
           sum(p.item_count)                                          AS item_count,
           cast(round(sum(p.gmv) / sum(p.order_count), 2) as decimal(12,2)) AS avg_order_value
    FROM dws_trade_platform_day p
    JOIN dim_date d ON p.dt = d.date_id
    GROUP BY d.yr, d.mon
  ) t
) m;

INSERT OVERWRITE TABLE ads_category_topn
SELECT r.rank_no, r.category_name, r.gmv, r.order_count, r.item_count,
       cast(round(r.gmv / a.total_gmv, 6) as decimal(10,6)) AS gmv_share
FROM (
  SELECT row_number() OVER (ORDER BY sum(gmv) DESC) AS rank_no,
         category_name,
         round(sum(gmv), 2)   AS gmv,
         sum(order_count)     AS order_count,
         sum(item_count)      AS item_count
  FROM dws_trade_category_order_day
  WHERE category_name IS NOT NULL AND trim(category_name) <> ''
  GROUP BY category_name
) r
CROSS JOIN (SELECT round(sum(gmv), 2) AS total_gmv FROM dws_trade_platform_day) a
WHERE r.rank_no <= 10;

INSERT OVERWRITE TABLE ads_seller_topn
SELECT r.rank_no, r.seller_id, r.gmv, r.order_count, r.item_count
FROM (
  SELECT row_number() OVER (ORDER BY sum(gmv) DESC) AS rank_no,
         seller_id,
         round(sum(gmv), 2) AS gmv,
         sum(order_count)   AS order_count,
         sum(item_count)    AS item_count
  FROM dws_trade_seller_order_day
  GROUP BY seller_id
) r
WHERE r.rank_no <= 10;

INSERT OVERWRITE TABLE ads_repurchase
SELECT count(*)                                                  AS total_customers,
       sum(CASE WHEN t.order_cnt >= 2 THEN 1 ELSE 0 END)          AS repurchase_customers,
       cast(round(sum(CASE WHEN t.order_cnt >= 2 THEN 1 ELSE 0 END) / count(*), 6) as decimal(10,6)) AS repurchase_rate,
       cast(round(sum(t.order_cnt) / count(*), 6) as decimal(10,6)) AS avg_orders_per_customer
FROM (
  SELECT customer_unique_id, count(DISTINCT order_id) AS order_cnt
  FROM dwd_order_info
  WHERE customer_unique_id IS NOT NULL
  GROUP BY customer_unique_id
) t;

INSERT OVERWRITE TABLE ads_delivery_quality
SELECT c.customer_state,
       sum(CASE WHEN o.order_delivered_customer_date IS NOT NULL THEN 1 ELSE 0 END) AS delivered_count,
       sum(coalesce(o.is_late, 0))                                  AS late_order_count,
       cast(round(sum(coalesce(o.is_late, 0)) /
             sum(CASE WHEN o.order_delivered_customer_date IS NOT NULL THEN 1 ELSE 0 END), 6) as decimal(10,6)) AS late_rate,
       cast(round(avg(o.delivery_days), 2) as decimal(10,2))           AS avg_delivery_days,
       cast(round(avg(o.estimated_delivery_days), 2) as decimal(10,2)) AS avg_estimated_days
FROM dwd_order_info o
JOIN dim_customer c ON o.customer_unique_id = c.customer_unique_id
GROUP BY c.customer_state;
