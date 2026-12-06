# -*- coding: utf-8 -*-
"""
修复「月度 GMV 趋势」折线图：给 ads_gmv_monthly 加一个日期类型的计算列。

为什么要这一步：
  Superset 的经典折线图强制要求数据集里有一个 DATETIME 类型的时间列
  （报错原文：没有提供该表配置的日期时间列，它是此类型图表所必需的）。
  ads_gmv_monthly 里 ym 是字符串 '2016-09'，不是时间类型，所以图出不来。

做法：
  在数据集上加一个「计算列」month_start，表达式 STR_TO_DATE(CONCAT(ym,'-01'),'%Y-%m-%d')，
  类型标成 DATE、is_dttm=True。这样 Superset 就认它是时间列，
  折线图可以按月（P1M）聚合，而不用改 MySQL 里的表结构。
  计算列只存在 Superset 元数据库里，查询时拼进 SQL，不改底层数据。

用法：
  export SUPERSET_CONFIG_PATH=/home/atguigu/superset_config.py
  python /home/atguigu/fix_monthly_chart.py
幂等：计算列已存在则跳过，图表参数每次覆盖。
"""
import json

from superset.app import create_app

app = create_app()

with app.app_context():
    from superset import db
    from superset.connectors.sqla.models import SqlaTable, TableColumn
    from superset.models.slice import Slice

    ds = db.session.query(SqlaTable).filter_by(table_name="ads_gmv_monthly").one()

    col = (
        db.session.query(TableColumn)
        .filter_by(table_id=ds.id, column_name="month_start")
        .one_or_none()
    )
    if col:
        print("[跳过] 计算列 month_start 已存在")
    else:
        col = TableColumn(
            column_name="month_start",
            expression="STR_TO_DATE(CONCAT(ym,'-01'),'%Y-%m-%d')",
            type="DATE",
            is_dttm=True,
            groupby=True,
            filterable=True,
            verbose_name="月初日期",
            table_id=ds.id,
        )
        db.session.add(col)
        db.session.commit()
        print("[新建] 计算列 month_start = STR_TO_DATE(CONCAT(ym,'-01'),'%Y-%m-%d')")

    chart = db.session.query(Slice).filter_by(slice_name="月度 GMV 趋势").one()
    params = json.loads(chart.params)
    params.update(
        {
            "granularity_sqla": "month_start",
            "time_grain_sqla": "P1M",
            "x_axis": "month_start",
            "x_axis_force_timeseries_display": True,
            "time_range": "No filter",
        }
    )
    chart.params = json.dumps(params, ensure_ascii=False)
    db.session.commit()
    print("[更新] 图表「月度 GMV 趋势」改为按 month_start 月度聚合")
