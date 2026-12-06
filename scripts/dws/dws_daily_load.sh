#!/bin/bash
# DWS 每日装载，须在 dwd_daily_load.sh 之后执行
# 用法: sh dws_daily_load.sh 2018-08-15
#       sh dws_daily_load.sh

do_date=${1:-$(date -d "yesterday" +%F)}

echo "===== DWS 每日装载 dt = $do_date ====="

hive -hivevar do_date=$do_date -f /home/atguigu/04_daily_load_dws.sql

echo "===== $do_date 装载完成 ====="
