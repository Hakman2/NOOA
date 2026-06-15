-- =============================================================
-- 03_yoy_temperature_trend.sql
-- PROJECT 7 — NOAA Weather Analysis
-- Purpose: Year-over-year average temperature per station
--          with LAG() to compute annual change.
-- =============================================================

WITH all_years AS (
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2014` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2015` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2016` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2017` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2018` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2019` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2020` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2021` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2022` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, temp FROM `bigquery-public-data.noaa_gsod.gsod2023` WHERE temp != 9999.9
),

annual_avg AS (
  SELECT
    stn,
    CAST(year AS INT64)           AS year,
    COUNT(*)                      AS observation_days,
    ROUND(AVG(temp), 2)           AS avg_temp_f,
    ROUND((AVG(temp) - 32)*5/9, 2) AS avg_temp_c
  FROM all_years
  WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
  GROUP BY stn, year
)

SELECT
  a.stn,
  s.name                          AS station_name,
  a.year,
  a.observation_days,
  a.avg_temp_f,
  a.avg_temp_c,
  -- Year-over-year change in °F
  ROUND(
    a.avg_temp_f - LAG(a.avg_temp_f) OVER (PARTITION BY a.stn ORDER BY a.year),
    2
  )                               AS yoy_change_f,
  -- Cumulative change since first year of data
  ROUND(
    a.avg_temp_f - FIRST_VALUE(a.avg_temp_f) OVER (PARTITION BY a.stn ORDER BY a.year),
    2
  )                               AS cumulative_change_f
FROM annual_avg a
JOIN `bigquery-public-data.noaa_gsod.stations` s
  ON a.stn = s.usaf
ORDER BY
  a.stn, a.year;
