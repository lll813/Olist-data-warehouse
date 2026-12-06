USE olist;

SET hive.exec.dynamic.partition=true;

SET hive.exec.dynamic.partition.mode=nonstrict;

SET hive.exec.max.dynamic.partitions=100000;

SET hive.exec.max.dynamic.partitions.pernode=10000;

INSERT OVERWRITE TABLE dim_customer
SELECT customer_unique_id, customer_id, customer_zip_code_prefix, customer_city, customer_state
FROM (
  SELECT c.customer_unique_id, c.customer_id, c.customer_zip_code_prefix,
         c.customer_city, c.customer_state,
         ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                            ORDER BY o.order_purchase_timestamp, c.customer_id) AS rn
  FROM ods_customers c
  JOIN ods_orders o ON c.customer_id = o.customer_id
) t
WHERE rn = 1;

INSERT OVERWRITE TABLE dim_product
SELECT p.product_id,
       p.product_category_name,
       t.product_category_name_english,
       cast(p.product_name_lenght          as int),
       cast(p.product_description_lenght  as int),
       cast(p.product_photos_qty          as int),
       cast(p.product_weight_g            as int),
       cast(p.product_length_cm           as int),
       cast(p.product_height_cm           as int),
       cast(p.product_width_cm            as int)
FROM ods_products p
LEFT JOIN (
  SELECT DISTINCT product_category_name, product_category_name_english
  FROM ods_category_translation
) t ON p.product_category_name = t.product_category_name;

INSERT OVERWRITE TABLE dim_seller
SELECT seller_id, seller_zip_code_prefix, seller_city, seller_state
FROM ods_sellers;

INSERT OVERWRITE TABLE dim_geolocation
SELECT geolocation_zip_code_prefix,
       avg(cast(geolocation_lat as double)),
       avg(cast(geolocation_lng as double)),
       max(geolocation_city),
       max(geolocation_state)
FROM ods_geolocation
GROUP BY geolocation_zip_code_prefix;

INSERT OVERWRITE TABLE dwd_order_info PARTITION (dt)
SELECT o.order_id,
       o.customer_id,
       c.customer_unique_id,
       o.order_status,
       cast(o.order_purchase_timestamp         as timestamp),
       cast(o.order_approved_at                as timestamp),
       cast(o.order_delivered_carrier_date     as timestamp),
       cast(o.order_delivered_customer_date    as timestamp),
       cast(o.order_estimated_delivery_date    as timestamp),
       datediff(to_date(o.order_delivered_customer_date), to_date(o.order_purchase_timestamp)),
       datediff(to_date(o.order_estimated_delivery_date), to_date(o.order_purchase_timestamp)),
       CASE WHEN o.order_delivered_customer_date IS NOT NULL
                 AND trim(o.order_delivered_customer_date) <> ''
                 AND o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 1 ELSE 0 END,
       substr(o.order_purchase_timestamp, 1, 10)
FROM ods_orders o
LEFT JOIN ods_customers c ON o.customer_id = c.customer_id;

INSERT OVERWRITE TABLE dwd_order_items PARTITION (dt)
SELECT i.order_id,
       cast(i.order_item_id as int),
       i.product_id,
       i.seller_id,
       cast(i.shipping_limit_date as timestamp),
       cast(i.price         as decimal(12,2)),
       cast(i.freight_value as decimal(12,2)),
       substr(o.order_purchase_timestamp, 1, 10)
FROM ods_order_items i
JOIN ods_orders o ON i.order_id = o.order_id;

INSERT OVERWRITE TABLE dwd_payment PARTITION (dt)
SELECT p.order_id,
       cast(p.payment_sequential   as int),
       p.payment_type,
       cast(p.payment_installments as int),
       cast(p.payment_value        as decimal(12,2)),
       substr(o.order_purchase_timestamp, 1, 10)
FROM ods_order_payments p
JOIN ods_orders o ON p.order_id = o.order_id;

INSERT OVERWRITE TABLE dwd_review PARTITION (dt)
SELECT DISTINCT
       r.review_id,
       r.order_id,
       cast(r.review_score as int),
       r.review_comment_title,
       r.review_comment_message,
       cast(r.review_creation_date    as timestamp),
       cast(r.review_answer_timestamp as timestamp),
       substr(o.order_purchase_timestamp, 1, 10)
FROM ods_order_reviews r
JOIN ods_orders o ON r.order_id = o.order_id;
