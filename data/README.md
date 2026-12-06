# data

仓库不放原始数据。9 个 CSV 共 291 MB，通过 `conf/mysql.properties` 的 `csv_dir` 指向本地目录即可。

原始文件保持不动，任何指标都能从 CSV 复算。

## 数据源

Kaggle 公开数据集 `olistbr/brazilian-ecommerce`，下载后解压到 `csv_dir` 指定的目录。

```
curl -L -o olist.zip "https://www.kaggle.com/api/v1/datasets/download/olistbr/brazilian-ecommerce"
```

## 文件清单

| 文件 | 行数 |
|---|---|
| olist_customers_dataset.csv | 99,441 |
| olist_orders_dataset.csv | 99,441 |
| olist_order_items_dataset.csv | 112,650 |
| olist_order_payments_dataset.csv | 103,886 |
| olist_order_reviews_dataset.csv | 99,224 |
| olist_products_dataset.csv | 32,951 |
| olist_sellers_dataset.csv | 3,095 |
| olist_geolocation_dataset.csv | 1,000,163 |
| product_category_name_translation.csv | 71 |

合计 1,550,922 行。

## 运行时产物

`replay/`、`ods/`、`check/` 由脚本生成，已在 `.gitignore` 中排除。
