#!/bin/bash
# DIM/DWD 每日装载，由调度系统按日触发
# 用法: sh dwd_daily_load.sh 2018-08-15
#       sh dwd_daily_load.sh

do_date=${1:-$(date -d "yesterday" +%F)}

echo "===== 每日装载 dt = $do_date ====="

hive -hivevar do_date=$do_date -f /home/atguigu/05_daily_load.sql

echo "===== $do_date 装载完成 ====="
