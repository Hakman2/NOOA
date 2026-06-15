-- =============================================================
-- 08_station_comparison_pivot.sql
-- PROJECT 7 — NOAA Weather Analysis
-- Purpose: Pivot-style comparison showing average temperature
--          for each station side by side, broken down by month.
-- =============================================================

WITH all_years AS (
  SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2014` WHERE temp != 9999.9
  UNION ALL SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2015` WHERE temp != 9999.9
  UNION ALL SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2016` WHERE temp != 9999.9
  UNION ALL SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2017` WHERE temp != 9999.9
  UNION ALL SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2018` WHERE temp != 9999.9
  UNION ALL SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2019` WHERE temp != 9999.9
  UNION ALL SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2020` WHERE temp != 9999.9
  UNION ALL SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2021` WHERE temp != 9999.9
  UNION ALL SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2022` WHERE temp != 9999.9
  UNION ALL SELECT stn, year, mo, temp FROM `bigquery-public-data.noaa_gsod.gsod2023` WHERE temp != 9999.9
)

SELECT
  CAST(mo AS INT64) AS month,
  -- Los Angeles (Mediterranean / Arid)
  ROUND(AVG(CASE WHEN stn = '722950' THEN temp END), 1) AS los_angeles_f,
  -- Chicago O'Hare (Temperate)
  ROUND(AVG(CASE WHEN stn = '725300' THEN temp END), 1) AS chicago_f,
  -- Manokwari Indonesia (Tropical)
  ROUND(AVG(CASE WHEN stn = '912180' THEN temp END), 1) AS manokwari_f,
  -- Minneapolis (Cold Continental)
  ROUND(AVG(CASE WHEN stn = '726300' THEN temp END), 1) AS minneapolis_f,
  -- Sydney (Oceanic)
  ROUND(AVG(CASE WHEN stn = '947670' THEN temp END), 1) AS sydney_f
FROM all_years
WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
GROUP BY mo
ORDER BY month;


-- ---------------------------------------------------------------
-- Station summary: Avg, max, min temp and anomaly count
-- (used directly for the dashboard comparison table)
-- ---------------------------------------------------------------

WITH all_years AS (
  SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2014` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2015` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2016` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2017` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2018` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2019` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2020` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2021` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2022` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp FROM `bigquery-public-data.noaa_gsod.gsod2023` WHERE temp != 9999.9
),
monthly_baseline AS (
  SELECT stn, mo,
         AVG(temp) AS bm, STDDEV(temp) AS bs
  FROM all_years
  WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
  GROUP BY stn, mo
)
SELECT
  a.stn,
  s.name                                     AS station_name,
  s.country,
  ROUND(AVG(a.temp), 1)                      AS avg_temp_f,
  ROUND(MAX(a.temp), 1)                      AS max_temp_f,
  ROUND(MIN(a.temp), 1)                      AS min_temp_f,
  COUNTIF(
    ABS((a.temp - b.bm) / NULLIF(b.bs, 0)) > 2
  )                                           AS anomaly_days,
  COUNT(*)                                    AS total_days
FROM all_years a
JOIN monthly_baseline b ON a.stn = b.stn AND CAST(a.mo AS INT64) = b.month
JOIN `bigquery-public-data.noaa_gsod.stations` s ON a.stn = s.usaf AND a.wban = s.wban
WHERE a.stn IN ('722950', '725300', '912180', '726300', '947670')
GROUP BY a.stn, s.name, s.country
ORDER BY a.stn;
