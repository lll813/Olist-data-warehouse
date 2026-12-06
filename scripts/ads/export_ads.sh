#!/bin/bash
# ADS 结果导出：Hive 表 -> 带表头的本地 CSV
# 用法: sh export_ads.sh

source /etc/profile.d/olist_env.sh

OUT=/home/atguigu/ads_export
mkdir -p "$OUT/csv"

hive -f /home/atguigu/04_export_ads.sql
if [ $? -ne 0 ]; then
  echo "导出失败"
  exit 1
fi

add_header () {
  name=$1
  header=$2
  { printf '%s\n' "$header"; cat "$OUT/$name"/*; } > "$OUT/csv/$name.csv"
}

add_header ads_platform_kpi     'gmv,order_count,item_count,freight_total,payment_total,avg_order_value,avg_daily_gmv,avg_daily_customers,delivered_count,late_order_count,late_rate,review_count,avg_review_score'
add_header ads_gmv_monthly      'yr,mon,ym,gmv,order_count,item_count,avg_order_value,mom_growth'
add_header ads_category_topn    'rank_no,category_name,gmv,order_count,item_count,gmv_share'
add_header ads_seller_topn      'rank_no,seller_id,gmv,order_count,item_count'
add_header ads_repurchase       'total_customers,repurchase_customers,repurchase_rate,avg_orders_per_customer'
add_header ads_delivery_quality 'customer_state,delivered_count,late_order_count,late_rate,avg_delivery_days,avg_estimated_days'

wc -l "$OUT"/csv/*.csv
