-- =============================================================
-- 09_seasonal_summary.sql
-- PROJECT 7 — NOAA Weather Analysis
-- Purpose: Average weather conditions grouped by season per
--          station. Seasons are defined for Northern Hemisphere
--          (and inverted for Southern / tropical where noted).
--
--   DJF → Winter   (months 12, 1, 2)
--   MAM → Spring   (months 3, 4, 5)
--   JJA → Summer   (months 6, 7, 8)
--   SON → Autumn   (months 9, 10, 11)
-- =============================================================

WITH all_years AS (
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp,
         fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2014`
  WHERE temp != 9999.9 AND wdsp != 999.9
  UNION ALL
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp, fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2015` WHERE temp != 9999.9 AND wdsp != 999.9
  UNION ALL
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp, fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2016` WHERE temp != 9999.9 AND wdsp != 999.9
  UNION ALL
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp, fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2017` WHERE temp != 9999.9 AND wdsp != 999.9
  UNION ALL
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp, fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2018` WHERE temp != 9999.9 AND wdsp != 999.9
  UNION ALL
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp, fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2019` WHERE temp != 9999.9 AND wdsp != 999.9
  UNION ALL
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp, fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2020` WHERE temp != 9999.9 AND wdsp != 999.9
  UNION ALL
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp, fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2021` WHERE temp != 9999.9 AND wdsp != 999.9
  UNION ALL
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp, fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2022` WHERE temp != 9999.9 AND wdsp != 999.9
  UNION ALL
  SELECT stn, wban, year, mo, temp, wdsp, prcp, dewp, fog, rain_drizzle, snow_ice
  FROM `bigquery-public-data.noaa_gsod.gsod2023` WHERE temp != 9999.9 AND wdsp != 999.9
),

with_season AS (
  SELECT
    *,
    CASE
      WHEN CAST(mo AS INT64) IN (12, 1, 2) THEN 'Winter (DJF)'
      WHEN CAST(mo AS INT64) IN (3, 4, 5)  THEN 'Spring (MAM)'
      WHEN CAST(mo AS INT64) IN (6, 7, 8)  THEN 'Summer (JJA)'
      WHEN CAST(mo AS INT64) IN (9, 10,11) THEN 'Autumn (SON)'
    END AS season,
    CASE
      WHEN CAST(mo AS INT64) IN (12, 1, 2) THEN 1
      WHEN CAST(mo AS INT64) IN (3, 4, 5)  THEN 2
      WHEN CAST(mo AS INT64) IN (6, 7, 8)  THEN 3
      WHEN CAST(mo AS INT64) IN (9, 10,11) THEN 4
    END AS season_order
  FROM all_years
  WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
)

SELECT
  w.stn,
  s.name                          AS station_name,
  s.country,
  w.season,
  w.season_order,
  COUNT(*)                        AS observation_days,
  ROUND(AVG(w.temp),  1)          AS avg_temp_f,
  ROUND((AVG(w.temp) - 32) * 5/9, 1) AS avg_temp_c,
  ROUND(MAX(w.temp),  1)          AS max_temp_f,
  ROUND(MIN(w.temp),  1)          AS min_temp_f,
  ROUND(AVG(w.wdsp),  1)          AS avg_wind_knots,
  ROUND(AVG(w.prcp),  3)          AS avg_daily_precip_in,
  ROUND(AVG(w.dewp),  1)          AS avg_dewpoint_f,
  -- Weather event day counts
  COUNTIF(w.fog          = '1')   AS fog_days,
  COUNTIF(w.rain_drizzle = '1')   AS rain_days,
  COUNTIF(w.snow_ice     = '1')   AS snow_days
FROM with_season w
JOIN `bigquery-public-data.noaa_gsod.stations` s
  ON w.stn = s.usaf AND w.wban = s.wban
GROUP BY
  w.stn, s.name, s.country, w.season, w.season_order
ORDER BY
  w.stn, w.season_order;
