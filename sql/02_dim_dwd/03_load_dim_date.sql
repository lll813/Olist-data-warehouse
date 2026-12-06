USE olist;

INSERT OVERWRITE TABLE dim_date
SELECT
  date_format(d, 'yyyy-MM-dd')             AS date_id,
  year(d)                                  AS yr,
  cast(ceil(month(d) / 3.0) as int)        AS qtr,
  month(d)                                 AS mon,
  day(d)                                   AS day_of_month,
  pmod(datediff(d, '2016-01-04'), 7) + 1   AS day_of_week,
  weekofyear(d)                            AS week_of_year
FROM (
  SELECT date_add('2016-09-04', i) AS d
  FROM (
    SELECT posexplode(split(space(datediff('2018-10-17', '2016-09-04')), ' ')) AS (i, x)
  ) t
) s;
