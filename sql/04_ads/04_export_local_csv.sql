USE olist;

INSERT OVERWRITE LOCAL DIRECTORY '/home/atguigu/ads_export/ads_platform_kpi'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT * FROM ads_platform_kpi;

INSERT OVERWRITE LOCAL DIRECTORY '/home/atguigu/ads_export/ads_gmv_monthly'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT * FROM ads_gmv_monthly;

INSERT OVERWRITE LOCAL DIRECTORY '/home/atguigu/ads_export/ads_category_topn'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT * FROM ads_category_topn;

INSERT OVERWRITE LOCAL DIRECTORY '/home/atguigu/ads_export/ads_seller_topn'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT * FROM ads_seller_topn;

INSERT OVERWRITE LOCAL DIRECTORY '/home/atguigu/ads_export/ads_repurchase'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT * FROM ads_repurchase;

INSERT OVERWRITE LOCAL DIRECTORY '/home/atguigu/ads_export/ads_delivery_quality'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT * FROM ads_delivery_quality;
