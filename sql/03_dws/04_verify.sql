USE olist;

SELECT 'user_order_day',    count(*) FROM dws_trade_user_order_day
UNION ALL
SELECT 'seller_order_day',  count(*) FROM dws_trade_seller_order_day
UNION ALL
SELECT 'category_order_day',count(*) FROM dws_trade_category_order_day
UNION ALL
SELECT 'platform_day',      count(*) FROM dws_trade_platform_day;

SELECT count(*)            AS order_total,
       sum(customer_count) AS customer_days,
       sum(item_count)     AS item_total,
       round(sum(gmv),2)       AS gmv_total,
       round(sum(freight_total),2) AS freight,
       round(sum(payment_total),2) AS payment,
       sum(delivered_count)  AS delivered,
       sum(late_order_count) AS late,
       sum(review_count)     AS reviews
FROM dws_trade_platform_day;

SELECT dt, order_count, customer_count, item_count,
       gmv, payment_total, delivered_count, late_order_count, review_count
FROM dws_trade_platform_day
WHERE dt = '2018-08-15';

SELECT dt, seller_id, order_count, item_count, gmv
FROM dws_trade_seller_order_day
WHERE dt = '2018-08-15'
ORDER BY gmv DESC
LIMIT 5;
