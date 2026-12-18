# Indonesia Sukuk Dashboard

[**Open the live dashboard**](https://machman.shinyapps.io/Indonesia_Sukuk_Insight_and_Forecast/) · [Video walkthrough](#video-walkthrough) · [Visual guide](#explore-the-dashboard) · [Run locally](#run-locally) · [Data and methods](#data-and-methods)

Who holds Indonesian sukuk, and where does government sukuk funding go? This R Shiny dashboard explores those questions through two distinct sources of evidence. Monthly securities records describe the market and its investors. Project allocations show how Indonesia's government sukuk programme, *Surat Berharga Syariah Negara* (SBSN), directs funding across sectors and provinces.

The dashboard covers **January 2023 through December 2024**. It combines interactive Plotly charts, a Leaflet map and an exploratory 24-month forecast.

[![Monthly sukuk coverage rose from 367 to 450 distinct codes. Transportation accounted for 227 of 346 SBSN project records.](docs/market-snapshot.png)](https://machman.shinyapps.io/Indonesia_Sukuk_Insight_and_Forecast/)

Across the 24 reporting dates, the dataset contains **935 distinct sukuk codes**. The monthly count rose from 367 to 450, an increase of 22.6%. Transportation accounted for **65.6% of SBSN project records**. This percentage measures the number of records. Use the dashboard's allocation charts to compare monetary values.

## Video walkthrough

[**Download the dashboard demo**](https://github.com/machrizal2022/indonesia-sukuk-dashboard/raw/refs/heads/main/docs/video/sukuk_dashboard.mp4) · MP4 · 1 min 8 sec · 30.2 MB

Follow the recording from a market comparison to a province-level breakdown. The final sequence returns to the allocation view to compare corporate sukuk with the full market.

| Time | What to look for |
| --- | --- |
| 0:00 | Compare bonds and sukuk by instrument and issuer sector. |
| 0:18 | Select investor groups and switch between contract preferences and monthly holdings. |
| 0:31 | Compare sector rankings across sukuk types. |
| 0:37 | Change the forecast settings and compare the resulting prediction bands. |
| 0:45 | Select a province to see how its project allocations change by year. |
| 0:55 | Trace corporate sukuk through the sector breakdown and Sankey diagram. |

## Explore the dashboard

[Market overview](#market-overview) · [Investor profile](#investor-profile) · [Sukuk allocation](#sukuk-allocation) · [Future outlook](#future-outlook) · [Geospatial analysis](#geospatial-analysis)

The first four views use securities and ownership records. The map uses a separate file of government project allocations. This distinction matters when comparing the **Government** category in the securities charts with individual projects on the map.

### Market overview

![Market overview showing the bond and sukuk shares alongside their cumulative monthly holdings](docs/screenshots/market.png)

**Sukuk account for 25.1% of the combined holding values across all 24 reporting dates.** Conventional bonds account for the remaining 74.9%. The same security can appear in multiple months, so these shares describe the full reporting period.

The blue and green lines add each month's holdings to the previous total. A line can keep rising even when the monthly balance falls. To compare monthly balances directly, use [the sector trend chart](#monthly-sector-trends). In the live app, **Comparison by Instrument** and **Top Issuer Sectors** open more detailed breakdowns.

### Investor profile

![Investor categories as bubbles, a local and foreign breakdown, and a monthly line chart for all investors](docs/screenshots/investors.png)

**Local holdings account for 84.4% of the security counts in this view**, with foreign holdings at 15.6%. The largest bubbles are Other (15.81%), Individual (14.35%) and Financial Institution (11.33%). The bubbles and the ring both count recorded security codes. They cannot tell us how many distinct people invested or what share of the money each group held.

The line chart measures **holding value**. With all investors selected, the series rises from 184.2 trillion in January 2023 to 253.0 trillion in December 2024, just below November's 256.1 trillion. Select **Foreign**, then click an investor bubble to compare that group's trend, project types and contract structures (*akad*). Click the same bubble again to clear the selection.

### Sukuk allocation

![Composition of sukuk holdings with all three instrument types selected](docs/screenshots/composition.png)

**Government sukuk (SBSN) account for 72.4% of recorded sukuk holding values.** Corporate sukuk contribute 26.3% and Bank Indonesia's SUVBI instruments 1.35%. These rounded shares use sukuk alone as the denominator. The 25.1% in the overview uses both bonds and sukuk.

#### From instruments to issuer sectors

![Sankey diagram linking SBSN to government, SUVBI to financial institutions and corporate sukuk to several sectors](docs/screenshots/flows.png)

Read the Sankey diagram from left to right. The width of each band represents the sum of recorded holdings for an instrument and issuer sector. SBSN connects to Government, while corporate sukuk span several sectors, with the widest corporate band leading to Financial. The chart classifies securities by issuer. To see how project allocations vary by province, use [Geospatial analysis](#geospatial-analysis).

#### Monthly sector trends

![Monthly sukuk balances by issuer sector, with government and financial holdings following different paths in late 2024](docs/screenshots/trends.png)

The **Impact (Value Trend)** tab shows each reporting date separately. Government holdings fell from 197.64 trillion in November 2024 to 190.60 trillion in December, while financial holdings rose from 29.65 trillion to 31.75 trillion. This is an example of a monthly decline that the cumulative overview obscures. Click **Government** in the legend to see the smaller series more clearly.

#### Sector ranking

![Horizontal bars ranking the government, financial and materials sectors first, second and third by summed holdings](docs/screenshots/sectors.png)

**Contribution by Sector** combines all reporting dates. Government represents 72.4% of the total, followed by Financial at 10.2% and Material at 5.0%. The government share matches the SBSN share because every SBSN record in the data maps to Government. Select **Corporate Sukuk** to examine the mix within corporate issuers.

### Future outlook

![STL and ARIMA projection with the all-project filter, seasonal window 7, trend window 11 and two shaded prediction intervals](docs/screenshots/forecast.png)

With **All Project Type** selected and the windows set to **7** and **11**, the green line shows observations through December 2024. The blue line shows the model's monthly projections for 2025 and 2026. The darker band is the 80% prediction interval and the lighter outer band extends to 95%. The wider range near the end of 2026 signals greater uncertainty.

| Date | Value in trillions | Change from December 2024 |
| --- | ---: | ---: |
| December 2024, observed | 261.21 | Baseline |
| November 2026, projected | 275.53 | +5.5% |
| December 2026, projected | 261.21 | 0.0% |

> **Why the two cards differ.** The [growth calculation](server.R#L610-L619) uses the penultimate forecast month, November 2026. The blue value card uses December 2026. For this scenario, the end-to-end change over 24 months is **0.0%**. The chart's axis title says billions, while its tick labels and the value card use **T** for trillions.

Change one window at a time and click **Generate Forecast** to see how the estimated pattern and interval widths respond.

### Geospatial analysis

![Live dashboard showing the 34-province allocation map, national sector totals and annual breakdown for 2023 and 2024](docs/screenshots/provinces.png)

Darker provinces have higher recorded allocations for the selected sector. Hovering over **Bangka Belitung** shows **IDR 118.7 billion across two education projects**. The 2023 allocation was IDR 56.7 billion and the 2024 allocation was IDR 62.0 billion. Click the province to show its annual breakdown in the right-hand chart. Click again to return to all provinces.

The national chart ranks sectors by **allocation amount**. Social leads with IDR 38.98 trillion across 26 records, while Transportation has IDR 18.72 trillion across 227 records. This explains why Transportation leads the opening figure by project count but ranks second by amount.

The [annotated map](docs/provincial-allocations.png) highlights Bangka Belitung. The [geographic coverage notes](#reading-the-results) explain why national totals exceed the sum of mapped records.

## Run locally

The project was tested on Windows with R 4.5.1. Install R and Git, then clone the repository.

```sh
git clone https://github.com/machrizal2022/indonesia-sukuk-dashboard.git
cd indonesia-sukuk-dashboard
```

Open [the RStudio project](ITI5147_Group9_Assignment2B.Rproj) or start R in the repository root. Install the required packages once.

```r
install.packages(c(
  "shiny", "shinydashboard", "shinycssloaders", "plotly", "tidyverse",
  "RColorBrewer", "forecast", "this.path", "packcircles", "sf",
  "leaflet", "geodata", "htmltools", "rmapshaper", "scales"
))
```

Start the application from the same directory.

```r
shiny::runApp()
```

The first launch needs internet access and permission to write to the project folder. The app downloads the Indonesian province boundaries from GADM, simplifies them and caches the result in `gadm_data/indonesia_simple.rds`. Leaflet draws the map directly from these local boundaries on subsequent launches.

## Data and methods

The three [CSV files](data/) are historical extracts. The dashboard does not pull live market prices. The project team prepared the securities data from KSEI's [securities archive](https://www.ksei.co.id/en/publication/data-and-statistics/effect-static) and [local and foreign ownership reports](https://www.ksei.co.id/en/publication/data-and-statistics/securities-ownership). The SBSN allocation data comes from Bappenas and Indonesia's Ministry of Finance.

| File | Rows | Unit of observation |
| --- | ---: | --- |
| [Securities and ownership](data/combined_master_securities_and_ownership_fixed.csv) | 33,350 | Security at a monthly reporting date, including 9,472 sukuk observations |
| [Investor profiles](data/master_securities_and_ownership_RQ2final.csv) | 3,420 | Aggregated holdings by month, investor category, origin and instrument characteristics |
| [SBSN allocations](data/sbsn_allocation_cleansed.csv) | 346 | Project allocation record with ministry, year, sector, location and allocation amount |

The [related KSEI data project](https://github.com/machrizal2022/KSEI-Securities-Data-Sukuk-Transactions-Holdings) contains separate extracts. The dashboard reads the three files above.

### Reading the results

- **Market coverage.** A security can appear in several months. The figure above counts distinct codes within each reporting month. The Overview trend accumulates monthly holdings over time, so a single point on that line represents a cumulative sum. Use individual monthly records for a point-in-time balance.
- **Investor composition.** Bubble sizes use the sum of `count_code` for records where `logic == 1`. They measure the distribution of recorded security counts across groups. The trend chart uses holding values. The dataset does not identify individual investors.
- **Currency.** The master file includes IDR and USD securities. The app sums the supplied ownership values without applying a separate foreign exchange conversion. Check the units of the source series before interpreting an aggregate as a rupiah balance.
- **Geography.** The current GADM 4.1 layer contains 34 province geometries. After name standardisation, 283 of 346 allocation records match a province. The remaining 63 include 51 national records, one regional record and 11 records for newer Papua provinces. These records contribute to the national totals, so the map and national chart have different coverage.
- **Forecasting.** The app fills gaps in monthly project series with adjacent observations, applies robust STL decomposition with a six-month seasonal cycle and fits an ARIMA model to the seasonally adjusted series. The chart displays 80% and 95% prediction intervals for January 2025 through December 2026. The training period is only 24 months long. The projections illustrate model behaviour and have no published out-of-sample accuracy assessment.

The repository excludes geographic boundary files. See [GADM's terms of use](https://gadm.org/license.html) before sharing derived spatial data.

## Implementation and checks

[global.R](global.R) declares the dependencies and loads [formatting helpers](R/utils-format.R) before [data preparation](R/data-prep.R). [ui.R](ui.R) defines the dashboard layout. [server.R](server.R) contains the reactive filters, charts, map and forecasting pipeline. [R/_disable_autoload.R](R/_disable_autoload.R) prevents Shiny from running the preparation scripts twice.

Run the following commands from the repository root. The first checks the default outputs across all five views and verifies that the model returns 24 finite predictions. The second rebuilds the figure in this README and requires the `ragg` package.

```sh
Rscript tests/smoke.R
Rscript docs/market-snapshot.R
```

For deployment, launch the application locally first to build the map cache. Include the simplified map in your authorised deployment and leave the full GADM download out of the bundle. Keep publishing credentials outside the project.
