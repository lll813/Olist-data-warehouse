# -*- coding: utf-8 -*-
"""
建剩下 3 张图 + 1 个仪表盘。

图表选型（为什么是这几种）：
  1) 月度 GMV 趋势 —— 折线图。分类有先后顺序（月份），折线才能看出走势
  2) 品类 GMV Top10 —— 条形图。分类无顺序，只比大小
  3) 各州迟到率 Top10 —— 条形图。同上，且用 AVG(late_rate) 而不是 SUM

注意：都用「经典图」（中文名），不用 Time-series 开头的 ECharts 新图，
因为 ads_gmv_monthly.ym 是字符串 '2016-09'，不是 DATETIME。

用法：
  export SUPERSET_CONFIG_PATH=/home/atguigu/superset_config.py
  python /home/atguigu/create_charts_dashboard.py
幂等：同名图表/仪表盘已存在则跳过。
"""
import json

from superset.app import create_app

app = create_app()

with app.app_context():
    from superset import db
    from superset.connectors.sqla.models import SqlaTable
    from superset.models.dashboard import Dashboard
    from superset.models.slice import Slice

    def ds(name):
        return db.session.query(SqlaTable).filter_by(table_name=name).one()

    def upsert_chart(name, viz_type, table_name, params):
        hit = db.session.query(Slice).filter_by(slice_name=name).one_or_none()
        if hit:
            print("[跳过] 图表「%s」id=%d" % (name, hit.id))
            return hit
        p = dict(params)
        p["datasource"] = "%d__table" % ds(table_name).id
        p["viz_type"] = viz_type
        chart = Slice(
            slice_name=name,
            viz_type=viz_type,
            datasource_type="table",
            datasource_id=ds(table_name).id,
            params=json.dumps(p, ensure_ascii=False),
        )
        db.session.add(chart)
        db.session.commit()
        print("[新建] 图表「%s」id=%d" % (name, chart.id))
        return chart

    # ---------- 图 2：月度 GMV 趋势（折线）----------
    c2 = upsert_chart(
        "月度 GMV 趋势",
        "line",
        "ads_gmv_monthly",
        {
            "granularity_sqla": None,
            "time_grain_sqla": None,
            "time_range": "No filter",
            "metrics": ["GMV"],
            "adhoc_filters": [],
            "groupby": [],
            "row_limit": 1000,
            "x_axis": "ym",
            "x_axis_label": "月份",
            "x_axis_force_timeseries_display": False,
            "x_axis_show_empty": False,
            "y_axis_format": ",.0f",
            "y_axis_label": "GMV（元）",
            "y_axis_bounds": [None, None],
            "line_interpolation": "linear",
            "show_legend": True,
            "rich_tooltip": True,
            "show_markers": True,
            "contribution": False,
            "comparison_type": "values",
            "rolling_type": "None",
            "annotation_layers": [],
            "bottom_margin": "auto",
            "left_margin": "auto",
            "x_ticks_layout": "45°",
            "send_time_range": False,
        },
    )

    # ---------- 图 3：品类 GMV Top10（条形）----------
    c3 = upsert_chart(
        "品类 GMV Top10",
        "dist_bar",
        "ads_category_topn",
        {
            "granularity_sqla": None,
            "time_grain_sqla": None,
            "time_range": "No filter",
            "metrics": ["GMV"],
            "adhoc_filters": [],
            "groupby": ["category_name"],
            "columns": [],
            "row_limit": 10,
            "timeseries_limit_metric": "GMV",
            "order_desc": True,
            "contribution": False,
            "show_legend": False,
            "show_bar_value": True,
            "bar_stacked": False,
            "y_axis_format": ",.0f",
            "x_axis_label": "品类",
            "y_axis_label": "GMV（元）",
            "x_ticks_layout": "45°",
            "bottom_margin": "auto",
            "left_margin": "auto",
            "annotation_layers": [],
            "send_time_range": False,
        },
    )

    # ---------- 图 4：各州迟到率 Top10（条形）----------
    c4 = upsert_chart(
        "各州迟到率 Top10",
        "dist_bar",
        "ads_delivery_quality",
        {
            "granularity_sqla": None,
            "time_grain_sqla": None,
            "time_range": "No filter",
            "metrics": ["迟到率"],
            "adhoc_filters": [],
            "groupby": ["customer_state"],
            "columns": [],
            "row_limit": 10,
            "timeseries_limit_metric": "迟到率",
            "order_desc": True,
            "contribution": False,
            "show_legend": False,
            "show_bar_value": True,
            "bar_stacked": False,
            "y_axis_format": ".2%",
            "x_axis_label": "州",
            "y_axis_label": "迟到率",
            "x_ticks_layout": "auto",
            "bottom_margin": "auto",
            "left_margin": "auto",
            "annotation_layers": [],
            "send_time_range": False,
        },
    )

    c1 = db.session.query(Slice).filter_by(slice_name="GMV 总额").one()

    # ---------- 仪表盘 ----------
    title = "Olist 电商数仓 · 经营看板"
    dash = db.session.query(Dashboard).filter_by(dashboard_title=title).one_or_none()
    if dash:
        print("[跳过] 仪表盘「%s」已存在 id=%d" % (title, dash.id))
    else:
        def chart_node(key, row, chart, width):
            return {
                "type": "CHART",
                "id": key,
                "children": [],
                "parents": ["ROOT_ID", "GRID_ID", row],
                "meta": {
                    "chartId": chart.id,
                    "sliceName": chart.slice_name,
                    "width": width,
                    "height": 50,
                    "uuid": str(chart.uuid) if chart.uuid else None,
                },
            }

        position = {
            "DASHBOARD_VERSION_KEY": "v2",
            "ROOT_ID": {"type": "ROOT", "id": "ROOT_ID", "children": ["GRID_ID"], "parents": []},
            "GRID_ID": {
                "type": "GRID",
                "id": "GRID_ID",
                "children": ["ROW-a", "ROW-b"],
                "parents": ["ROOT_ID"],
            },
            "ROW-a": {
                "type": "ROW",
                "id": "ROW-a",
                "children": ["CHART-a", "CHART-b"],
                "parents": ["ROOT_ID", "GRID_ID"],
                "meta": {"background": "BACKGROUND_TRANSPARENT"},
            },
            "ROW-b": {
                "type": "ROW",
                "id": "ROW-b",
                "children": ["CHART-c", "CHART-d"],
                "parents": ["ROOT_ID", "GRID_ID"],
                "meta": {"background": "BACKGROUND_TRANSPARENT"},
            },
            "CHART-a": chart_node("CHART-a", "ROW-a", c1, 4),
            "CHART-b": chart_node("CHART-b", "ROW-a", c2, 8),
            "CHART-c": chart_node("CHART-c", "ROW-b", c3, 6),
            "CHART-d": chart_node("CHART-d", "ROW-b", c4, 6),
        }
        metadata = {
            "default_filters": "{}",
            "expanded_slices": {},
            "refresh_frequency": 0,
            "timed_refresh_immune_slices": [],
            "color_scheme": None,
            "label_colors": {},
            "shared_label_colors": {},
            "filter_scopes": {},
            "chart_configuration": {},
        }
        dash = Dashboard(
            dashboard_title=title,
            slug="olist-dw",
            position_json=json.dumps(position, ensure_ascii=False),
            json_metadata=json.dumps(metadata),
            published=True,
        )
        dash.slices = [c1, c2, c3, c4]
        db.session.add(dash)
        db.session.commit()
        print("[新建] 仪表盘「%s」id=%d" % (title, dash.id))

    print("\n=== 全部图表 ===")
    for s in db.session.query(Slice).order_by(Slice.id).all():
        print("  id=%-2d %-18s %s" % (s.id, s.viz_type, s.slice_name))
    print("\n仪表盘: http://localhost:8787/superset/dashboard/olist-dw/")
