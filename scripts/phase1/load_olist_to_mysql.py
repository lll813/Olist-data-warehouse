# -*- coding: utf-8 -*-
"""
把 Olist 9 个 CSV 导入 MySQL 业务库

用法:
    pip install pymysql
    cp conf/mysql.example.properties conf/mysql.properties
    python scripts/phase1/load_olist_to_mysql.py
    python scripts/phase1/load_olist_to_mysql.py --table olist_orders
    python scripts/phase1/load_olist_to_mysql.py --check-only

依赖: Python 3.8+ / pymysql
"""

import argparse
import configparser
import csv
import os
import sys
from pathlib import Path

try:
    import pymysql
except ImportError:
    sys.exit("缺少 pymysql，请先执行：pip install pymysql")

# 项目根目录 = 本文件往上两级
ROOT = Path(__file__).resolve().parents[2]
CONF_FILE = ROOT / "conf" / "mysql.properties"

# ---------------------------------------------------------------
# 表清单：csv 文件名 -> (表名, 期望行数, 是否带 BOM)
# 期望行数来自对原始 CSV 的实测（不含表头），导入后逐表核对
# ---------------------------------------------------------------
TABLES = [
    ("olist_customers_dataset.csv",                 "olist_customers",                    99441,    False),
    ("olist_orders_dataset.csv",                    "olist_orders",                       99441,    False),
    ("olist_order_items_dataset.csv",               "olist_order_items",                 112650,   False),
    ("olist_order_payments_dataset.csv",            "olist_order_payments",              103886,   False),
    # 注意：评论正文含内嵌换行，用 csv 模块数出来是 99,224 条，
    # 而 wc -l 会得到 104,720 行（多出来的都是正文里的换行），别被误导
    ("olist_order_reviews_dataset.csv",             "olist_order_reviews",                99224,   False),
    ("olist_products_dataset.csv",                  "olist_products",                    32951,    False),
    ("olist_sellers_dataset.csv",                   "olist_sellers",                      3095,    False),
    ("olist_geolocation_dataset.csv",               "olist_geolocation",                1000163,  False),
    # 翻译表末尾没有换行符，wc -l 只有 71，实际 csv 记录就是 71 条
    ("product_category_name_translation.csv",       "product_category_name_translation",     71,  True),
]

# 日期/时间列：空字符串必须转 NULL，否则 MySQL 严格模式会报
# Incorrect datetime value: ''
DATETIME_COLS = {
    "order_purchase_timestamp", "order_approved_at", "order_delivered_carrier_date",
    "order_delivered_customer_date", "order_estimated_delivery_date",
    "shipping_limit_date", "review_creation_date", "review_answer_timestamp",
}


def load_conf():
    if not CONF_FILE.exists():
        sys.exit(f"找不到 {CONF_FILE}\n请先复制 conf/mysql.example.properties 并填好连接信息")
    cp = configparser.ConfigParser()
    cp.read(CONF_FILE, encoding="utf-8")
    return cp


def connect(cp):
    return pymysql.connect(
        host=cp.get("mysql", "host"),
        port=cp.getint("mysql", "port"),
        user=cp.get("mysql", "user"),
        password=cp.get("mysql", "password"),
        database=cp.get("mysql", "database"),
        charset=cp.get("mysql", "charset", fallback="utf8mb4"),
        local_infile=False,
        autocommit=False,
    )


def clean_row(row, header):
    """空串 -> None；日期列的空串尤其要处理。csv 模块已正确处理引号与换行。"""
    out = []
    for col, val in zip(header, row):
        v = val.strip() if isinstance(val, str) else val
        if v == "" or v == "\\N":
            out.append(None)
        else:
            out.append(v)
    return out


def import_one(conn, cp, csv_name, table, expected, has_bom, batch_size, truncate):
    csv_dir = Path(cp.get("source", "csv_dir"))
    path = csv_dir / csv_name
    if not path.exists():
        print(f"[跳过] 找不到文件：{path}")
        return False

    # utf-8-sig 会自动吃掉 BOM；其他文件用它也没副作用
    encoding = "utf-8-sig" if has_bom else "utf-8"
    with open(path, "r", encoding=encoding, newline="") as f:
        reader = csv.reader(f)
        header = next(reader)
        # 双保险：万一首列还带 BOM 字符，去掉
        header = [h.lstrip("\ufeff") for h in header]

        cols = ", ".join(f"`{h}`" for h in header)
        placeholders = ", ".join(["%s"] * len(header))
        sql = f"INSERT INTO `{table}` ({cols}) VALUES ({placeholders})"

        cur = conn.cursor()
        if truncate:
            cur.execute(f"TRUNCATE TABLE `{table}`")

        buf, total = [], 0
        for row in reader:
            if len(row) != len(header):
                # 真实数据里极少数行字段数异常，打印出来但不静默丢
                print(f"[警告] {csv_name} 字段数不符（期望 {len(header)}，实际 {len(row)}），跳过：{row[:2]}")
                continue
            buf.append(clean_row(row, header))
            if len(buf) >= batch_size:
                cur.executemany(sql, buf)
                conn.commit()
                total += len(buf)
                buf = []
                if total % 100000 == 0:
                    print(f"    ... 已导入 {total:,} 行")
        if buf:
            cur.executemany(sql, buf)
            conn.commit()
            total += len(buf)
        cur.close()

    print(f"[{table}] 导入 {total:,} 行")
    # 立刻核对：这里对不上，后面所有分层都是错的
    cur = conn.cursor()
    cur.execute(f"SELECT COUNT(*) FROM `{table}`")
    actual = cur.fetchone()[0]
    cur.close()
    ok = actual == expected
    print(f"    {'OK' if ok else '失败'}：库中 {actual:,} 行 / 期望 {expected:,} 行")
    return ok


def check_only(conn):
    print("=== 仅核对行数，不导入 ===")
    cur = conn.cursor()
    all_ok = True
    for _, table, expected, _ in TABLES:
        cur.execute(f"SELECT COUNT(*) FROM `{table}`")
        actual = cur.fetchone()[0]
        ok = actual == expected
        all_ok &= ok
        print(f"  {'OK' if ok else '失败'}  {table:<40} {actual:>10,} / {expected:,}")
    cur.close()
    return all_ok


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--table", help="只导入指定表名（重跑单表用）")
    ap.add_argument("--check-only", action="store_true", help="只核对行数")
    args = ap.parse_args()

    cp = load_conf()
    conn = connect(cp)
    try:
        if args.check_only:
            return 0 if check_only(conn) else 1

        batch_size = cp.getint("import", "batch_size", fallback=5000)
        truncate = cp.getboolean("import", "truncate_before_load", fallback=True)
        targets = [t for t in TABLES if not args.table or t[1] == args.table]
        if not targets:
            sys.exit(f"--table 参数无效。可选：{[t[1] for t in TABLES]}")

        print(f"数据源：{cp.get('source', 'csv_dir')}")
        print(f"共 {len(targets)} 张表，批大小 {batch_size}\n")
        results = []
        for csv_name, table, expected, has_bom in targets:
            results.append((table, import_one(conn, cp, csv_name, table,
                                             expected, has_bom, batch_size, truncate)))
            print()

        print("=== 汇总 ===")
        for table, ok in results:
            print(f"  {'OK' if ok else '失败'}  {table}")
        return 0 if all(ok for _, ok in results) else 1
    finally:
        conn.close()


if __name__ == "__main__":
    sys.exit(main())
