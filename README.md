# PROJECT 7 — Energy & Weather Patterns
**Data Analytics Internship | NOAA Global Surface Summary | BigQuery + Python + SQL**

---

## Overview

This project analyses daily weather observations from the **NOAA Global Surface Summary of the Day (GSOD)** dataset hosted on Google BigQuery (`bigquery-public-data.noaa_gsod.*`). The goal is to identify weather anomalies, seasonal patterns, and long-term temperature trends across stations in different climate zones.

---

## Chosen Stations

| Station ID (stn) | WBAN | Station Name | Country | Climate Zone |
|---|---|---|---|---|
| 722950 | 23174 | Los Angeles Intl Airport | USA | Mediterranean (Arid) |
| 725300 | 14733 | Chicago O'Hare Intl Airport | USA | Humid Continental (Temperate) |
| 912180 | 99999 | Manokwari | Indonesia | Tropical |
| 726300 | 24229 | Minneapolis–Saint Paul Intl | USA | Continental (Cold) |
| 947670 | 99999 | Sydney Airport | Australia | Oceanic (Temperate) |

**Data range queried:** 2014–2023 (10 years)

---

## Project Structure

```
NOOA/
├── README.md
├── sql/
│   ├── 01_station_selection.sql
│   ├── 02_monthly_avg_temperature.sql
│   ├── 03_yoy_temperature_trend.sql
│   ├── 04_missing_data_audit.sql
│   ├── 05_extreme_weather_days.sql
│   ├── 06_anomaly_flag_cte.sql
│   ├── 07_rolling_30day_avg.sql
│   ├── 08_station_comparison_pivot.sql
│   └── 09_seasonal_summary.sql
├── notebooks/
│   └── PROJECT7_EDA.ipynb
├── dashboard/
│   └── dashboard.py
└── data/
    └── stations_reference.csv
```

---

## Setup

### 1. BigQuery Access
- Enable the BigQuery API in your Google Cloud project.
- Authenticate: `gcloud auth application-default login`

### 2. Python Environment
```bash
pip install google-cloud-bigquery pandas matplotlib seaborn plotly db-dtypes
```

### 3. Run the Notebook
Open `notebooks/PROJECT7_EDA.ipynb` in Google Colab or Jupyter and set your `PROJECT_ID` variable.

---

## Crown Metric

> **Which of the chosen stations showed the most statistically significant temperature anomaly in the last 5 years, and what was the nature of the anomaly?**

Anomaly definition: a day where the mean temperature deviates by **more than 2 standard deviations** from that station's historical monthly mean (calculated over the full 10-year baseline). Results and justification are in the notebook and dashboard.

---

## Week-by-Week Plan

| Week | Goal |
|---|---|
| 1 | Query stations table, choose stations, run first filtered temperature query |
| 2 | Complete all 8 EDA questions, seasonal patterns plotted |
| 3 | Complete SQL library including anomaly flag CTE |
| 4 | Complete dashboard — all charts live from BigQuery |
| 5–8 | Draft deliverables, rival visibility, polish, present |

---

*"The atmosphere has been keeping records for billions of years. You only need to read them."*
