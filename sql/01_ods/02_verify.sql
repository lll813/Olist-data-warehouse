USE olist;

SELECT 'ods_category_translation' AS tbl, count(*) AS cnt FROM ods_category_translation
UNION ALL SELECT 'ods_customers',              count(*) FROM ods_customers
UNION ALL SELECT 'ods_geolocation',            count(*) FROM ods_geolocation
UNION ALL SELECT 'ods_order_items',            count(*) FROM ods_order_items
UNION ALL SELECT 'ods_order_payments',         count(*) FROM ods_order_payments
UNION ALL SELECT 'ods_order_reviews',          count(*) FROM ods_order_reviews
UNION ALL SELECT 'ods_orders',                 count(*) FROM ods_orders
UNION ALL SELECT 'ods_products',               count(*) FROM ods_products
UNION ALL SELECT 'ods_sellers',                count(*) FROM ods_sellers;
