USE olist_report;

SELECT 'ads_platform_kpi'     AS tbl, COUNT(*) AS row_cnt FROM ads_platform_kpi
UNION ALL SELECT 'ads_gmv_monthly',      COUNT(*) FROM ads_gmv_monthly
UNION ALL SELECT 'ads_category_topn',    COUNT(*) FROM ads_category_topn
UNION ALL SELECT 'ads_seller_topn',      COUNT(*) FROM ads_seller_topn
UNION ALL SELECT 'ads_repurchase',       COUNT(*) FROM ads_repurchase
UNION ALL SELECT 'ads_delivery_quality', COUNT(*) FROM ads_delivery_quality;

SELECT * FROM ads_platform_kpi;

SELECT * FROM ads_repurchase;

SELECT yr, mon, ym, gmv, order_count, mom_growth
FROM ads_gmv_monthly ORDER BY yr, mon LIMIT 3;

SELECT customer_state, delivered_count, late_order_count, late_rate
FROM ads_delivery_quality ORDER BY delivered_count DESC LIMIT 3;
