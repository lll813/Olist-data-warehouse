USE olist;

INSERT OVERWRITE DIRECTORY '/olist/export/ads_platform_kpi'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
SELECT * FROM ads_platform_kpi;

INSERT OVERWRITE DIRECTORY '/olist/export/ads_gmv_monthly'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
SELECT * FROM ads_gmv_monthly;

INSERT OVERWRITE DIRECTORY '/olist/export/ads_category_topn'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
SELECT * FROM ads_category_topn;

INSERT OVERWRITE DIRECTORY '/olist/export/ads_seller_topn'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
SELECT * FROM ads_seller_topn;

INSERT OVERWRITE DIRECTORY '/olist/export/ads_repurchase'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
SELECT * FROM ads_repurchase;

INSERT OVERWRITE DIRECTORY '/olist/export/ads_delivery_quality'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\t'
SELECT * FROM ads_delivery_quality;
