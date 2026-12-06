USE olist;

SELECT 'rowcount' AS chk, 'ads_platform_kpi'      AS tbl, count(*) AS val FROM ads_platform_kpi
UNION ALL SELECT 'rowcount', 'ads_gmv_monthly',     count(*) FROM ads_gmv_monthly
UNION ALL SELECT 'rowcount', 'ads_category_topn',   count(*) FROM ads_category_topn
UNION ALL SELECT 'rowcount', 'ads_seller_topn',     count(*) FROM ads_seller_topn
UNION ALL SELECT 'rowcount', 'ads_repurchase',      count(*) FROM ads_repurchase
UNION ALL SELECT 'rowcount', 'ads_delivery_quality',count(*) FROM ads_delivery_quality;

SELECT * FROM ads_platform_kpi;

SELECT ym, gmv, order_count, item_count, avg_order_value, mom_growth
FROM ads_gmv_monthly
ORDER BY ym;

SELECT rank_no, category_name, gmv, gmv_share FROM ads_category_topn ORDER BY rank_no;

SELECT rank_no, seller_id, gmv FROM ads_seller_topn ORDER BY rank_no;

SELECT * FROM ads_repurchase;

SELECT * FROM ads_delivery_quality ORDER BY delivered_count DESC;
