# Olist 电商离线数仓

Olist 是巴西本土电商平台，公开数据集覆盖 2016 年 9 月至 2018 年 10 月的真实订单、商品、支付与评价记录。本项目以此为基础构建离线数仓，按贴源、维度、明细、汇总、应用五层建模，共 28 张表，并将应用层指标同步至 MySQL 结果库，最终由 Superset 完成可视化交付。

## 架构

```
9 张业务 CSV   1,550,922 行
        │
        ├──► MySQL olist             模拟源业务系统
        │
        └──► HDFS /olist/origin_data
                    │
                    ▼
Hive ODS    9 张    外部表，字段与源表一致，统一 STRING
                    │
                    ▼
Hive DIM    5 张    客户 商品 卖家 地理 品类
Hive DWD    4 张    订单 订单明细 支付 评价
                    │
                    ▼
Hive DWS    4 张    天粒度汇总
                    │
                    ▼
Hive ADS    6 张    应用指标
                    │
                    ▼    摊平为制表符分隔文本
DataX     hdfsreader → mysqlwriter
                    │
                    ▼
MySQL olist_report   6 张
                    │
                    ▼
Superset 仪表盘
```

## 数据规模

| 层 | 表数 | 字段数 |
|---|---|---|
| 业务库 | 9 | 52 |
| 贴源层 | 9 | 52 |
| 维度层 | 5 | 31 |
| 明细层 | 4 | 31 |
| 汇总层 | 4 | 24 |
| 应用层 | 6 | 42 |
| 结果库 | 6 | 42 |

## 技术栈

Hadoop 3.3.4 · Hive 3.1.3 · DataX 3.0 · MySQL 8.0 · Superset 2.0.0 · JDK 8 · CentOS Stream 10

## 目录结构

```
.
├── sql
│   ├── 00_source_mysql   业务库建表
│   ├── 01_ods            贴源层
│   ├── 02_dim_dwd        维度层与明细层
│   ├── 03_dws            汇总层
│   ├── 04_ads            应用层
│   └── 05_export         结果库与导出
├── scripts
│   ├── phase1            CSV 导入业务库
│   ├── ods               评价表规整
│   ├── dim_dwd           维度与明细每日装载
│   ├── dws               汇总层每日装载
│   ├── ads               应用层导出
│   ├── export            HDFS 到 MySQL 同步
│   └── superset          报表平台启停与初始化
├── conf
│   ├── datax             6 份同步作业配置
│   ├── mysql.example.properties
│   └── superset
├── data                  数据说明
└── docs                  字段总览
```

## 关键设计

### 存储选型

贴源层使用外部表指向 HDFS 原始文件，文本格式保留原始内容，不做类型转换，表只承载解析规则。维度层、明细层、汇总层、应用层统一采用 ORC 加 Snappy，明细层与汇总层按日期分区，维度层与应用层数据量小，不分区。

### 指标口径

商品交易总额存在三种口径。订单明细金额 1,359.16 万元，明细加运费 1,584.36 万元，支付金额 1,600.89 万元。差异来自一单多次支付与信用卡分期，本项目以订单明细金额为主口径，其余口径在字段注释中标注来源。

日均交易额的分母取 774 个自然日，而非 634 个有成交日。若按有成交日计算，日均值虚高 22%。

复购率按客户唯一标识去重计算。源表客户标识存在 3,345 个重复，直接按客户标识统计会把复购率算成 0。

### 导出链路

应用层为 ORC 格式，DataX 文本读取插件无法直接解析，因此先在 Hive 侧将结果覆盖写入为制表符分隔文本，空值统一标识，再由 DataX 加载至 MySQL。6 份作业配置通过动态传参复用，写入前清空目标表，保证重跑幂等。

结果库字段名与列序必须与应用层完全一致，DataX 按位置对应字段，列序错位不会报错但会导致数据整体错位。

### 增量设计

每日装载脚本按日期分区覆盖写入，支持指定日期重跑。当前数据集为静态历史快照，本仓库以首日全量装载为主，每日装载脚本一并提供。

## 交付结果

| 表 | 行数 | 关键指标 |
|---|---|---|
| ads_platform_kpi | 1 | 交易额 13,591,643.70，订单 99,441，迟到率 8.11%，评分 4.09 |
| ads_gmv_monthly | 25 | 峰值 2017 年 11 月，1,010,271.37 |
| ads_category_topn | 10 | 首位 health_beauty，1,258,681.34 |
| ads_seller_topn | 10 | 首位 229,472.63 |
| ads_repurchase | 1 | 复购客户 2,997，复购率 3.12% |
| ads_delivery_quality | 27 | SP 州 40,491 单，迟到率 5.90% |

全量同步耗时 89 秒，读写失败 0 条。结果库与 Hive 应用层逐表核对，行数与指标完全一致。

结果库六张表对账，行数依次为 1、25、10、10、1、27：

![结果库对账](docs/images/report_verify.png)

## 运行

### 1 准备源数据

下载 Olist 数据集并解压，将路径写入 `conf/mysql.properties` 的 `csv_dir`。

### 2 业务库

```bash
mysql -uroot -p < sql/00_source_mysql/01_create_olist.sql
python scripts/phase1/load_olist_to_mysql.py
```

### 3 贴源层

评价表评论正文含换行与逗号，上传前先规整，否则 Hive 按物理行切分会错列。

```bash
python scripts/ods/flatten_reviews.py

hdfs dfs -mkdir -p /olist/origin_data/orders
hdfs dfs -put raw/olist_orders_dataset.csv /olist/origin_data/orders/

hive -f sql/01_ods/01_create_tables.sql
hive -f sql/01_ods/02_verify.sql
```

其余 8 张表同样上传至对应目录，目录名与建表语句中的 LOCATION 一致。

### 4 维度层与明细层

```bash
hive -f sql/02_dim_dwd/01_create_tables.sql
hive -f sql/02_dim_dwd/02_first_day_load.sql
hive -f sql/02_dim_dwd/03_load_dim_date.sql
hive -f sql/02_dim_dwd/05_verify.sql
```

### 5 汇总层

```bash
hive -f sql/03_dws/01_create_tables.sql
hive -f sql/03_dws/02_first_day_load.sql
hive -f sql/03_dws/04_verify.sql
```

### 6 应用层

```bash
hive -f sql/04_ads/01_create_tables.sql
hive -f sql/04_ads/02_load.sql
hive -f sql/04_ads/03_verify.sql
```

### 7 导出至结果库

```bash
hive -f sql/05_export/02_export_ads_to_hdfs.sql
mysql -uroot -p < sql/05_export/01_create_olist_report.sql
bash scripts/export/hdfs_to_mysql.sh all
mysql -uroot -p olist_report < sql/05_export/03_verify_report.sql
```

同步配置位于 `conf/datax`，其中 `YOUR_MYSQL_HOST` 与 `YOUR_PASSWORD` 需替换为实际值。

### 8 可视化

```bash
bash scripts/superset/superset.sh start
```

启动后访问 8787 端口，数据源指向 `olist_report`，数据集与图表在界面中创建，`scripts/superset` 下提供了初始化与指标定义的脚本。

## 说明

数据集为静态历史快照，未接入调度系统。若改为日常任务，可用 DolphinScheduler 将摊平、同步、校验编排为一条依赖链，配置失败重试与告警。

字段级血缘与各层粒度说明见 `docs/字段总览.md`。
