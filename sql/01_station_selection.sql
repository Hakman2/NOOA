-- =============================================================
-- 01_station_selection.sql
-- PROJECT 7 — NOAA Weather Analysis
-- Purpose: Explore the stations table and select 3–5 stations
--          from different climate zones for analysis.
-- Table: bigquery-public-data.noaa_gsod.stations
-- =============================================================

-- Step 1: Browse all stations with their metadata
SELECT
  usaf        AS stn,
  wban,
  name        AS station_name,
  country,
  state,
  lat,
  lon,
  elev        AS elevation_m,
  begin       AS data_from,
  end         AS data_to
FROM
  `bigquery-public-data.noaa_gsod.stations`
WHERE
  country IN ('US', 'ID', 'AU')   -- United States, Indonesia, Australia
  AND end   >= '2014-01-01'       -- Still active in our range
  AND begin <= '2014-01-01'       -- Available since start of range
ORDER BY
  country, name
LIMIT 50;


-- Step 2: Confirm our chosen stations have data in the target years
--         (run this after deciding on stations from Step 1)
SELECT
  stn,
  wban,
  year,
  COUNT(*)              AS observation_days,
  ROUND(AVG(temp), 2)   AS avg_temp_f,
  MIN(temp)             AS min_temp_f,
  MAX(temp)             AS max_temp_f
FROM
  `bigquery-public-data.noaa_gsod.gsod2023`
WHERE
  stn  IN ('722950', '725300', '912180', '726300', '947670')
  AND temp != 9999.9
GROUP BY
  stn, wban, year
ORDER BY
  stn, year;


-- Step 3: Validate data availability across all years 2014–2023
--         Using a UNION ALL across year-partitioned tables
SELECT stn, wban, year, COUNT(*) AS days_with_temp
FROM (
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2014` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2015` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2016` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2017` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2018` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2019` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2020` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2021` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2022` WHERE temp != 9999.9
  UNION ALL
  SELECT stn, wban, year FROM `bigquery-public-data.noaa_gsod.gsod2023` WHERE temp != 9999.9
)
WHERE stn IN ('722950', '725300', '912180', '726300', '947670')
GROUP BY stn, wban, year
ORDER BY stn, year;
