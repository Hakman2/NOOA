-- =============================================================
-- 04_missing_data_audit.sql
-- PROJECT 7 — NOAA Weather Analysis
-- Purpose: Count missing values (coded as 9999.9 / 999.9)
--          per station per year for key columns.
-- =============================================================

WITH all_years AS (
  SELECT stn, wban, year,
         temp, wdsp, prcp, dewp, slp
  FROM `bigquery-public-data.noaa_gsod.gsod2014`
  UNION ALL
  SELECT stn, wban, year, temp, wdsp, prcp, dewp, slp FROM `bigquery-public-data.noaa_gsod.gsod2015`
  UNION ALL
  SELECT stn, wban, year, temp, wdsp, prcp, dewp, slp FROM `bigquery-public-data.noaa_gsod.gsod2016`
  UNION ALL
  SELECT stn, wban, year, temp, wdsp, prcp, dewp, slp FROM `bigquery-public-data.noaa_gsod.gsod2017`
  UNION ALL
  SELECT stn, wban, year, temp, wdsp, prcp, dewp, slp FROM `bigquery-public-data.noaa_gsod.gsod2018`
  UNION ALL
  SELECT stn, wban, year, temp, wdsp, prcp, dewp, slp FROM `bigquery-public-data.noaa_gsod.gsod2019`
  UNION ALL
  SELECT stn, wban, year, temp, wdsp, prcp, dewp, slp FROM `bigquery-public-data.noaa_gsod.gsod2020`
  UNION ALL
  SELECT stn, wban, year, temp, wdsp, prcp, dewp, slp FROM `bigquery-public-data.noaa_gsod.gsod2021`
  UNION ALL
  SELECT stn, wban, year, temp, wdsp, prcp, dewp, slp FROM `bigquery-public-data.noaa_gsod.gsod2022`
  UNION ALL
  SELECT stn, wban, year, temp, wdsp, prcp, dewp, slp FROM `bigquery-public-data.noaa_gsod.gsod2023`
)

SELECT
  stn,
  CAST(year AS INT64)                   AS year,
  COUNT(*)                               AS total_rows,

  -- Temperature
  COUNTIF(temp = 9999.9)                AS missing_temp,
  ROUND(COUNTIF(temp = 9999.9) / COUNT(*) * 100, 1) AS pct_missing_temp,

  -- Wind speed
  COUNTIF(wdsp = 999.9)                 AS missing_wdsp,
  ROUND(COUNTIF(wdsp = 999.9) / COUNT(*) * 100, 1)  AS pct_missing_wdsp,

  -- Precipitation
  COUNTIF(prcp = 99.99)                 AS missing_prcp,
  ROUND(COUNTIF(prcp = 99.99) / COUNT(*) * 100, 1)  AS pct_missing_prcp,

  -- Dew point
  COUNTIF(dewp = 9999.9)               AS missing_dewp,
  ROUND(COUNTIF(dewp = 9999.9) / COUNT(*) * 100, 1) AS pct_missing_dewp,

  -- Sea level pressure
  COUNTIF(slp = 9999.9)                AS missing_slp,
  ROUND(COUNTIF(slp = 9999.9) / COUNT(*) * 100, 1)  AS pct_missing_slp

FROM all_years
WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
GROUP BY stn, year
ORDER BY stn, year;
