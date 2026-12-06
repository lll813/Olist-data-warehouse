USE olist;

INSERT OVERWRITE TABLE dws_trade_user_order_day PARTITION (dt='${hivevar:do_date}')
SELECT o.customer_id,
       count(DISTINCT o.order_id) AS order_count,
       count(i.order_id)          AS item_count,
       sum(i.price)               AS gmv,
       sum(i.freight_value)       AS freight_total
FROM (SELECT * FROM dwd_order_info  WHERE dt='${hivevar:do_date}') o
LEFT JOIN (SELECT * FROM dwd_order_items WHERE dt='${hivevar:do_date}') i
       ON o.order_id = i.order_id
GROUP BY o.customer_id;

INSERT OVERWRITE TABLE dws_trade_seller_order_day PARTITION (dt='${hivevar:do_date}')
SELECT i.seller_id,
       count(DISTINCT i.order_id) AS order_count,
       count(*)                   AS item_count,
       sum(i.price)               AS gmv,
       sum(i.freight_value)       AS freight_total
FROM dwd_order_items i
WHERE i.dt = '${hivevar:do_date}'
GROUP BY i.seller_id;

INSERT OVERWRITE TABLE dws_trade_category_order_day PARTITION (dt='${hivevar:do_date}')
SELECT coalesce(p.product_category_name_english, p.product_category_name) AS category_name,
       count(DISTINCT i.order_id) AS order_count,
       count(*)                   AS item_count,
       sum(i.price)               AS gmv
FROM dwd_order_items i
JOIN dim_product p ON i.product_id = p.product_id
WHERE i.dt = '${hivevar:do_date}'
GROUP BY coalesce(p.product_category_name_english, p.product_category_name);

INSERT OVERWRITE TABLE dws_trade_platform_day PARTITION (dt='${hivevar:do_date}')
SELECT o.order_count,
       o.customer_count,
       coalesce(i.item_count, cast(0 as bigint))           AS item_count,
       coalesce(i.gmv, cast(0 as decimal(14,2)))           AS gmv,
       coalesce(i.freight_total, cast(0 as decimal(14,2))) AS freight_total,
       coalesce(p.payment_total, cast(0 as decimal(14,2))) AS payment_total,
       o.delivered_count,
       o.late_order_count,
       coalesce(r.review_count, cast(0 as bigint))          AS review_count,
       r.avg_review_score
FROM (SELECT 'k' AS k,
             count(*) AS order_count,
             count(DISTINCT customer_id) AS customer_count,
             sum(CASE WHEN order_delivered_customer_date IS NOT NULL THEN 1 ELSE 0 END) AS delivered_count,
             sum(coalesce(is_late, 0)) AS late_order_count
      FROM dwd_order_info
      WHERE dt='${hivevar:do_date}') o
LEFT JOIN (SELECT 'k' AS k, count(*) AS item_count,
                  sum(price) AS gmv, sum(freight_value) AS freight_total
           FROM dwd_order_items
           WHERE dt='${hivevar:do_date}') i ON o.k = i.k
LEFT JOIN (SELECT 'k' AS k, sum(payment_value) AS payment_total
           FROM dwd_payment
           WHERE dt='${hivevar:do_date}') p ON o.k = p.k
LEFT JOIN (SELECT 'k' AS k, count(*) AS review_count,
                  round(avg(review_score), 2) AS avg_review_score
           FROM dwd_review
           WHERE dt='${hivevar:do_date}') r ON o.k = r.k;
