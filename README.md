# Indonesia Sukuk Dashboard

[**Open the live dashboard**](https://machman.shinyapps.io/Indonesia_Sukuk_Insight_and_Forecast/) · [Run locally](#run-locally) · [Data and methods](#data-and-methods) · [Team](#team)

Who holds Indonesian sukuk, and where does government sukuk funding go? This R Shiny dashboard explores those questions through two distinct sources of evidence. Monthly securities records describe the market and its investors. Project allocations show how Indonesia's government sukuk programme, *Surat Berharga Syariah Negara* (SBSN), directs funding across sectors and provinces.

The dashboard covers **January 2023 through December 2024**. It combines interactive Plotly charts, a Leaflet map and an exploratory 24-month forecast.

[![Monthly sukuk coverage rose from 367 to 450 distinct codes. Transportation accounted for 227 of 346 SBSN project records.](docs/market-snapshot.png)](https://machman.shinyapps.io/Indonesia_Sukuk_Insight_and_Forecast/)

Across the 24 reporting dates, the dataset contains **935 distinct sukuk codes**. The monthly count rose from 367 to 450, an increase of 22.6%. Transportation accounted for **65.6% of SBSN project records**. This percentage measures the number of records. Use the dashboard's allocation charts to compare monetary values.

## Explore the dashboard

| View | Question | What to try |
| --- | --- | --- |
| Overview | How do sukuk compare with conventional bonds? | Select a security type, then open the instrument and issuer comparisons. |
| Investor Profile | How do holdings vary across investor groups? | Switch between local and foreign holdings. Select a bubble to update the trend, project and contract (*akad*) charts. |
| Sukuk Allocation | Which sectors appear in government and corporate sukuk holdings? | Follow the flows in the Sankey diagram, then compare sector values over time. |
| Future Outlook | How sensitive is the projection to the model settings? | Select a project type, adjust the seasonal and trend windows, then choose **Generate Forecast**. |
| Geospatial Analysis | Where are SBSN project allocations recorded? | Filter by sector and select a province to compare annual allocations with the national breakdown. |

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

The first launch needs internet access and permission to write to the project folder. The app downloads the Indonesian province boundaries from GADM, simplifies them and caches the result in `gadm_data/indonesia_simple.rds`. Later launches reuse this file. Leaflet still needs internet access for the background map tiles.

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

## Team

**ITI5147 · Group 9 · Assignment 2B**

| Contributor | Responsibilities |
| --- | --- |
| [Machrizal Perdana Putra](https://github.com/machrizal2022) | Led visual design and data storytelling. Framed the research questions, prepared data, built the initial R application structure and contributed to Shiny development, testing and documentation. |
| Rama Muharam | Led application architecture and reactive programming. Implemented forecasting, geospatial integration and performance improvements. |
| Kezia Florayn Magda | Led interface testing and quality assurance. Refined the user experience, accessibility and visual design, and contributed to Shiny development. |

The team collaborated on design reviews, data validation and debugging.
