-- =============================================================
-- 05_extreme_weather_days.sql
-- PROJECT 7 — NOAA Weather Analysis
-- Purpose: Identify days exceeding defined extreme thresholds
--          for temperature, wind speed, and precipitation.
-- Thresholds used:
--   Temperature high : > 95°F  (35°C)
--   Temperature low  : < 14°F  (-10°C)
--   Wind speed       : > 34 knots  (~39 mph / gale force)
--   Precipitation    : > 1.0 inch in a day
-- =============================================================

WITH all_years AS (
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp
  FROM `bigquery-public-data.noaa_gsod.gsod2014`
  UNION ALL
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp FROM `bigquery-public-data.noaa_gsod.gsod2015`
  UNION ALL
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp FROM `bigquery-public-data.noaa_gsod.gsod2016`
  UNION ALL
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp FROM `bigquery-public-data.noaa_gsod.gsod2017`
  UNION ALL
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp FROM `bigquery-public-data.noaa_gsod.gsod2018`
  UNION ALL
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp FROM `bigquery-public-data.noaa_gsod.gsod2019`
  UNION ALL
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp FROM `bigquery-public-data.noaa_gsod.gsod2020`
  UNION ALL
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp FROM `bigquery-public-data.noaa_gsod.gsod2021`
  UNION ALL
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp FROM `bigquery-public-data.noaa_gsod.gsod2022`
  UNION ALL
  SELECT stn, wban, year, mo, da, temp, max, min, wdsp, prcp FROM `bigquery-public-data.noaa_gsod.gsod2023`
),

filtered AS (
  SELECT *
  FROM all_years
  WHERE
    stn  IN ('722950', '725300', '912180', '726300', '947670')
    AND temp  != 9999.9
    AND wdsp  != 999.9
)

SELECT
  f.stn,
  s.name                                    AS station_name,
  CAST(f.year AS INT64)                     AS year,
  CAST(f.mo   AS INT64)                     AS month,
  CAST(f.da   AS INT64)                     AS day,
  DATE(CAST(f.year AS INT64),
       CAST(f.mo   AS INT64),
       CAST(f.da   AS INT64))               AS obs_date,
  ROUND(f.temp, 1)                          AS mean_temp_f,
  ROUND((f.temp - 32) * 5/9, 1)            AS mean_temp_c,
  ROUND(f.max,  1)                          AS max_temp_f,
  ROUND(f.min,  1)                          AS min_temp_f,
  ROUND(f.wdsp, 1)                          AS mean_wind_knots,
  ROUND(f.prcp, 2)                          AS precip_inches,
  -- Categorise the extreme event(s) for the day
  CASE
    WHEN f.max  >  95   THEN 'EXTREME_HEAT'
    WHEN f.min  <  14   THEN 'EXTREME_COLD'
    ELSE NULL
  END                                        AS temp_extreme,
  CASE WHEN f.wdsp > 34   THEN 'GALE_WIND'  ELSE NULL END AS wind_extreme,
  CASE WHEN f.prcp >  1.0 THEN 'HEAVY_RAIN' ELSE NULL END AS precip_extreme
FROM filtered f
JOIN `bigquery-public-data.noaa_gsod.stations` s
  ON f.stn = s.usaf AND f.wban = s.wban
WHERE
  f.max  >  95
  OR f.min  <  14
  OR f.wdsp > 34
  OR f.prcp >  1.0
ORDER BY
  f.stn, obs_date;


-- ---------------------------------------------------------------
-- Bonus: Top 10 hottest and coldest days per station
-- ---------------------------------------------------------------

WITH all_years AS (
  SELECT stn, wban, year, mo, da, temp, max, min
  FROM `bigquery-public-data.noaa_gsod.gsod2014` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp, max, min FROM `bigquery-public-data.noaa_gsod.gsod2015` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp, max, min FROM `bigquery-public-data.noaa_gsod.gsod2016` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp, max, min FROM `bigquery-public-data.noaa_gsod.gsod2017` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp, max, min FROM `bigquery-public-data.noaa_gsod.gsod2018` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp, max, min FROM `bigquery-public-data.noaa_gsod.gsod2019` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp, max, min FROM `bigquery-public-data.noaa_gsod.gsod2020` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp, max, min FROM `bigquery-public-data.noaa_gsod.gsod2021` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp, max, min FROM `bigquery-public-data.noaa_gsod.gsod2022` WHERE temp != 9999.9
  UNION ALL SELECT stn, wban, year, mo, da, temp, max, min FROM `bigquery-public-data.noaa_gsod.gsod2023` WHERE temp != 9999.9
),
ranked AS (
  SELECT
    stn, year, mo, da, temp,
    ROW_NUMBER() OVER (PARTITION BY stn ORDER BY temp DESC) AS rank_hot,
    ROW_NUMBER() OVER (PARTITION BY stn ORDER BY temp ASC)  AS rank_cold
  FROM all_years
  WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
)
SELECT
  stn,
  CAST(year AS INT64) AS year,
  CAST(mo   AS INT64) AS month,
  CAST(da   AS INT64) AS day,
  temp,
  CASE WHEN rank_hot  <= 10 THEN rank_hot  END AS top10_hottest_rank,
  CASE WHEN rank_cold <= 10 THEN rank_cold END AS top10_coldest_rank
FROM ranked
WHERE rank_hot <= 10 OR rank_cold <= 10
ORDER BY stn, rank_hot;
