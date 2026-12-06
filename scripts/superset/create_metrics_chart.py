# -*- coding: utf-8 -*-
"""
在 Superset 里预置「常用指标」和第一张图表（GMV 数字卡）。

为什么要预置指标：
  Superset 自动生成的指标只有 COUNT(*)，做图时每次都要手填 SUM(gmv)、AVG(late_rate)。
  把口径固化成命名指标（GMV总额、迟到率…），后面所有图表直接选名字，
  也保证「迟到率一定是 AVG 不是 SUM」这种口径不会被人点错。

用法（虚拟机、已激活 superset 环境）：
  export SUPERSET_CONFIG_PATH=/home/atguigu/superset_config.py
  python /home/atguigu/create_metrics_chart.py

幂等：同名指标/图表已存在则跳过。
"""
import json

from superset.app import create_app

# 每个数据集要预置的指标：(指标名, SQL 表达式, 说明)
METRICS = {
    "ads_platform_kpi": [
        ("GMV总额", "SUM(gmv)", "已交付订单商品总额"),
        ("订单数", "SUM(order_count)", "已交付订单数"),
        ("迟到率", "AVG(late_rate)", "迟到订单占比，0.0811=8.11%"),
    ],
    "ads_gmv_monthly": [
        ("GMV", "SUM(gmv)", "当月 GMV"),
        ("订单数", "SUM(order_count)", "当月订单数"),
    ],
    "ads_category_topn": [("GMV", "SUM(gmv)", "品类 GMV")],
    "ads_seller_topn": [("GMV", "SUM(gmv)", "卖家 GMV")],
    "ads_repurchase": [("复购率", "AVG(repurchase_rate)", "复购客户占比")],
    "ads_delivery_quality": [
        ("迟到率", "AVG(late_rate)", "该州迟到订单占比"),
        ("订单数", "SUM(delivered_count)", "该州已交付订单数"),
    ],
}

app = create_app()
with app.app_context():
    from superset import db
    from superset.connectors.sqla.models import SqlMetric, SqlaTable
    from superset.models.slice import Slice

    # ---------- 1. 预置指标 ----------
    print("=== 指标 ===")
    for table_name, metrics in METRICS.items():
        ds = db.session.query(SqlaTable).filter_by(table_name=table_name).one_or_none()
        if ds is None:
            print("[跳过] 数据集 %s 不存在" % table_name)
            continue
        for name, expr, desc in metrics:
            hit = (
                db.session.query(SqlMetric)
                .filter_by(metric_name=name, table_id=ds.id)
                .one_or_none()
            )
            if hit:
                print("[跳过] %-22s %-8s 已存在" % (table_name, name))
                continue
            db.session.add(
                SqlMetric(
                    metric_name=name,
                    expression=expr,
                    verbose_name=name,
                    description=desc,
                    table_id=ds.id,
                )
            )
            db.session.commit()
            print("[新建] %-22s %-8s = %s" % (table_name, name, expr))

    # ---------- 2. 第一张图：GMV 数字卡 ----------
    print("\n=== 图表 ===")
    ds = db.session.query(SqlaTable).filter_by(table_name="ads_platform_kpi").one()
    chart_name = "GMV 总额"
    exists = db.session.query(Slice).filter_by(slice_name=chart_name).one_or_none()
    if exists:
        print("[跳过] 图表「%s」已存在 id=%d" % (chart_name, exists.id))
        chart = exists
    else:
        params = {
            "datasource": "%d__table" % ds.id,
            "viz_type": "big_number_total",
            "metric": "GMV总额",
            "adhoc_filters": [],
            "granularity_sqla": None,
            "time_range": "No filter",
            "subheader": "2016-09 ~ 2018-10 已交付订单",
            "y_axis_format": ",.2f",
            "header_font_size": 0.4,
            "subheader_font_size": 0.15,
        }
        chart = Slice(
            slice_name=chart_name,
            viz_type="big_number_total",
            datasource_type="table",
            datasource_id=ds.id,
            params=json.dumps(params, ensure_ascii=False),
        )
        db.session.add(chart)
        db.session.commit()
        print("[新建] 图表「%s」id=%d" % (chart_name, chart.id))

    print("\n图表地址: http://localhost:8787/superset/slice/%d/" % chart.id)
