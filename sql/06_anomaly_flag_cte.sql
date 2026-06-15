-- =============================================================
-- 06_anomaly_flag_cte.sql
-- PROJECT 7 — NOAA Weather Analysis
-- Purpose: Flag temperature anomalies using a CTE that computes
--          the monthly baseline mean and standard deviation, then
--          marks any observation more than 2 SD from the mean.
--
-- Anomaly definition:
--   baseline_mean  = AVG(temp) for that station + month, 2014–2023
--   baseline_stddev = STDDEV(temp) for that station + month, 2014–2023
--   anomaly        = |temp - baseline_mean| > 2 × baseline_stddev
-- =============================================================

WITH all_years AS (
  SELECT stn, wban, year, mo, da, temp
  FROM `bigquery-public-data.noaa_gsod.gsod2014` WHERE temp != 9999.9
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

-- Step 1: Compute baseline statistics for each station × month
--         using the full 10-year window (2014–2023)
monthly_baseline AS (
  SELECT
    stn,
    mo                           AS month,
    ROUND(AVG(temp),    2)       AS baseline_mean_f,
    ROUND(STDDEV(temp), 2)       AS baseline_stddev_f
  FROM all_years
  WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
  GROUP BY stn, mo
),

-- Step 2: Join observations back to their baseline and compute Z-score
observations_with_baseline AS (
  SELECT
    a.stn,
    CAST(a.year AS INT64)        AS year,
    CAST(a.mo   AS INT64)        AS month,
    CAST(a.da   AS INT64)        AS day,
    DATE(CAST(a.year AS INT64),
         CAST(a.mo   AS INT64),
         CAST(a.da   AS INT64))  AS obs_date,
    a.temp,
    b.baseline_mean_f,
    b.baseline_stddev_f,
    ROUND((a.temp - b.baseline_mean_f) / NULLIF(b.baseline_stddev_f, 0), 3) AS z_score
  FROM all_years a
  JOIN monthly_baseline b
    ON a.stn = b.stn AND CAST(a.mo AS INT64) = b.month
  WHERE a.stn IN ('722950', '725300', '912180', '726300', '947670')
)

-- Step 3: Flag anomalies and add station name
SELECT
  o.stn,
  s.name                          AS station_name,
  o.year,
  o.month,
  o.day,
  o.obs_date,
  ROUND(o.temp, 1)                AS temp_f,
  ROUND((o.temp - 32) * 5/9, 1)  AS temp_c,
  o.baseline_mean_f,
  o.baseline_stddev_f,
  o.z_score,
  ABS(o.z_score) > 2              AS is_anomaly,
  CASE
    WHEN o.z_score >  2 THEN 'ANOMALY_HOT'
    WHEN o.z_score < -2 THEN 'ANOMALY_COLD'
    ELSE 'NORMAL'
  END                             AS anomaly_type
FROM observations_with_baseline o
JOIN `bigquery-public-data.noaa_gsod.stations` s
  ON o.stn = s.usaf
ORDER BY
  o.stn, o.obs_date;


-- ---------------------------------------------------------------
-- Summary: Total anomaly days per station per year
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
         AVG(temp)    AS baseline_mean_f,
         STDDEV(temp) AS baseline_stddev_f
  FROM all_years
  WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
  GROUP BY stn, mo
)
SELECT
  a.stn,
  CAST(a.year AS INT64)   AS year,
  COUNTIF(ABS((a.temp - b.baseline_mean_f) / NULLIF(b.baseline_stddev_f, 0)) > 2) AS anomaly_days,
  COUNT(*)                 AS total_observation_days,
  ROUND(
    COUNTIF(ABS((a.temp - b.baseline_mean_f) / NULLIF(b.baseline_stddev_f, 0)) > 2) / COUNT(*) * 100,
    1
  )                        AS pct_anomaly_days
FROM all_years a
JOIN monthly_baseline b ON a.stn = b.stn AND CAST(a.mo AS INT64) = b.month
WHERE a.stn IN ('722950', '725300', '912180', '726300', '947670')
GROUP BY a.stn, a.year
ORDER BY a.stn, a.year;
