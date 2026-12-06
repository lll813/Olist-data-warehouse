#!/bin/bash
# DataX 同步：HDFS 文本 -> MySQL olist_report
# 用法: sh hdfs_to_mysql.sh all
#       sh hdfs_to_mysql.sh ads_platform_kpi

source /etc/profile.d/olist_env.sh

DATAX_HOME=/opt/module/datax
JOB_DIR=/home/atguigu/datax_job
EXPORT_ROOT=/olist/export
TABLES="ads_platform_kpi ads_gmv_monthly ads_category_topn ads_seller_topn ads_repurchase ads_delivery_quality"

# hdfsreader 不允许目录中存在 0 字节文件
handle_export_path() {
  for i in $(hdfs dfs -ls -R "$1" 2>/dev/null | awk '$1 ~ /^-/ {print $8}'); do
    if hdfs dfs -test -z "$i"; then
      echo "$i 是 0 字节，删除"
      hdfs dfs -rm -f "$i"
    fi
  done
}

export_data() {
  table=$1
  export_dir=$EXPORT_ROOT/$table
  config=$JOB_DIR/$table.json
  echo "===== 开始导出 $table -> olist_report.$table ====="
  handle_export_path "$export_dir"
  python3 "$DATAX_HOME/bin/datax.py" -p"-Dexportdir=$export_dir" "$config"
  if [ $? -ne 0 ]; then
    echo "!!!!! $table 导出失败 !!!!!"
    exit 1
  fi
}

case "$1" in
  all)
    for t in $TABLES; do export_data "$t"; done
    ;;
  ads_platform_kpi|ads_gmv_monthly|ads_category_topn|ads_seller_topn|ads_repurchase|ads_delivery_quality)
    export_data "$1"
    ;;
  *)
    echo "用法: sh hdfs_to_mysql.sh all | <表名>"
    echo "可选表名: $TABLES"
    exit 1
    ;;
esac
