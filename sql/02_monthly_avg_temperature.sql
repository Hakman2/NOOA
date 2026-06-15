-- =============================================================
-- 02_monthly_avg_temperature.sql
-- PROJECT 7 — NOAA Weather Analysis
-- Purpose: Monthly average temperature per station (2014–2023)
--          grouped by stn, year, mo as required.
-- =============================================================

WITH all_years AS (
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2014` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2015` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2016` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2017` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2018` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2019` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2020` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2021` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2022` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2023` WHERE temp != 9999.9
),

filtered AS (
  SELECT *
  FROM all_years
  WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
)

SELECT
  f.stn,
  s.name                            AS station_name,
  s.country,
  CAST(f.year AS INT64)             AS year,
  CAST(f.mo   AS INT64)             AS month,
  COUNT(*)                          AS observation_days,
  ROUND(AVG(f.temp), 2)             AS avg_temp_f,
  -- Convert to Celsius for reference
  ROUND((AVG(f.temp) - 32) * 5/9, 2) AS avg_temp_c,
  ROUND(MIN(f.temp), 2)             AS min_temp_f,
  ROUND(MAX(f.temp), 2)             AS max_temp_f,
  ROUND(STDDEV(f.temp), 2)          AS stddev_temp_f
FROM
  filtered f
JOIN
  `bigquery-public-data.noaa_gsod.stations` s
  ON f.stn = s.usaf AND f.wban = s.wban
GROUP BY
  f.stn, s.name, s.country, f.year, f.mo
ORDER BY
  f.stn, f.year, f.mo;
