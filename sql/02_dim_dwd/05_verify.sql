USE olist;

SELECT 'dim_customer'     AS tbl, count(*) AS cnt FROM dim_customer
UNION ALL SELECT 'dim_product',       count(*) FROM dim_product
UNION ALL SELECT 'dim_seller',        count(*) FROM dim_seller
UNION ALL SELECT 'dim_geolocation',   count(*) FROM dim_geolocation
UNION ALL SELECT 'dwd_order_info',    count(*) FROM dwd_order_info
UNION ALL SELECT 'dwd_order_items',   count(*) FROM dwd_order_items
UNION ALL SELECT 'dwd_payment',       count(*) FROM dwd_payment
UNION ALL SELECT 'dwd_review',        count(*) FROM dwd_review;
