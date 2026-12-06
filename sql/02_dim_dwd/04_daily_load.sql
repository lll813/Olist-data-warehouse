USE olist;

INSERT OVERWRITE TABLE dwd_order_info PARTITION (dt='${hivevar:do_date}')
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
            THEN 1 ELSE 0 END
FROM ods_orders o
LEFT JOIN ods_customers c ON o.customer_id = c.customer_id
WHERE substr(o.order_purchase_timestamp, 1, 10) = '${hivevar:do_date}';

INSERT OVERWRITE TABLE dwd_order_items PARTITION (dt='${hivevar:do_date}')
SELECT i.order_id,
       cast(i.order_item_id as int),
       i.product_id,
       i.seller_id,
       cast(i.shipping_limit_date as timestamp),
       cast(i.price         as decimal(12,2)),
       cast(i.freight_value as decimal(12,2))
FROM ods_order_items i
JOIN ods_orders o ON i.order_id = o.order_id
WHERE substr(o.order_purchase_timestamp, 1, 10) = '${hivevar:do_date}';

INSERT OVERWRITE TABLE dwd_payment PARTITION (dt='${hivevar:do_date}')
SELECT p.order_id,
       cast(p.payment_sequential   as int),
       p.payment_type,
       cast(p.payment_installments as int),
       cast(p.payment_value        as decimal(12,2))
FROM ods_order_payments p
JOIN ods_orders o ON p.order_id = o.order_id
WHERE substr(o.order_purchase_timestamp, 1, 10) = '${hivevar:do_date}';

INSERT OVERWRITE TABLE dwd_review PARTITION (dt='${hivevar:do_date}')
SELECT DISTINCT
       r.review_id,
       r.order_id,
       cast(r.review_score as int),
       r.review_comment_title,
       r.review_comment_message,
       cast(r.review_creation_date    as timestamp),
       cast(r.review_answer_timestamp as timestamp)
FROM ods_order_reviews r
JOIN ods_orders o ON r.order_id = o.order_id
WHERE substr(o.order_purchase_timestamp, 1, 10) = '${hivevar:do_date}';
