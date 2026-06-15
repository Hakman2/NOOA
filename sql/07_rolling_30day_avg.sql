-- =============================================================
-- 07_rolling_30day_avg.sql
-- PROJECT 7 — NOAA Weather Analysis
-- Purpose: Compute a rolling 30-day average temperature for
--          each station using a window function.
-- =============================================================

WITH all_days AS (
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

daily_ordered AS (
  SELECT
    stn,
    DATE(CAST(year AS INT64),
         CAST(mo   AS INT64),
         CAST(da   AS INT64))  AS obs_date,
    temp
  FROM all_days
  WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
)

SELECT
  d.stn,
  s.name                                   AS station_name,
  d.obs_date,
  ROUND(d.temp, 1)                         AS daily_temp_f,
  ROUND(
    AVG(d.temp) OVER (
      PARTITION BY d.stn
      ORDER BY d.obs_date
      ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ), 2
  )                                         AS rolling_30d_avg_f,
  ROUND(
    (AVG(d.temp) OVER (
      PARTITION BY d.stn
      ORDER BY d.obs_date
      ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ) - 32) * 5/9, 2
  )                                         AS rolling_30d_avg_c
FROM daily_ordered d
JOIN `bigquery-public-data.noaa_gsod.stations` s
  ON d.stn = s.usaf
ORDER BY
  d.stn, d.obs_date;
