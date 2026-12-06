# -*- coding: utf-8 -*-
"""
批量把 olist_report 下的 ADS 结果表登记成 Superset 数据集。

为什么需要这个脚本：
  Superset 的「+ 数据集」在界面上一次只能加一张表，6 张要点 6 遍。
  这个脚本直接调用 Superset 自己的模型（SqlaTable）做同样的事，
  等价于在界面上点「添加」并勾选「从源同步列」。

用法（在虚拟机、已激活 superset 环境的前提下）：
  export SUPERSET_CONFIG_PATH=/home/atguigu/superset_config.py
  python /home/atguigu/create_datasets.py

幂等：已存在的数据集会跳过，可以反复执行。
"""
import sys

from superset.app import create_app

DATABASE_NAME = "olist_report"
SCHEMA = "olist_report"
TABLES = [
    "ads_platform_kpi",
    "ads_gmv_monthly",
    "ads_category_topn",
    "ads_seller_topn",
    "ads_repurchase",
    "ads_delivery_quality",
]

app = create_app()
with app.app_context():
    from superset import db
    from superset.connectors.sqla.models import SqlaTable
    from superset.models.core import Database

    database = (
        db.session.query(Database).filter_by(database_name=DATABASE_NAME).one_or_none()
    )
    if database is None:
        sys.exit("找不到数据源 %s，请先在界面上把 MySQL 连接加好" % DATABASE_NAME)

    for name in TABLES:
        exists = (
            db.session.query(SqlaTable)
            .filter_by(table_name=name, database_id=database.id, schema=SCHEMA)
            .one_or_none()
        )
        if exists:
            print("[跳过] %-22s 已存在（%d 列）" % (name, len(exists.columns)))
            continue

        table = SqlaTable(table_name=name, database=database, schema=SCHEMA)
        db.session.add(table)
        db.session.commit()

        # 等价于界面上的「从源同步列」：去 MySQL 读一次表结构
        table.fetch_metadata()
        db.session.commit()
        print("[新建] %-22s %d 列" % (name, len(table.columns)))

    print("\n=== 当前所有数据集 ===")
    for t in db.session.query(SqlaTable).order_by(SqlaTable.table_name).all():
        print("  %-24s 列=%-3d 指标=%d" % (t.table_name, len(t.columns), len(t.metrics)))
