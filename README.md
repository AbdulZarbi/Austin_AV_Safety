# Self-Driving Vehicle Crashes in the US, 2021–2025

Which companies, cities and states have the most reported self-driving vehicle crashes, and how does Austin, Texas compare? This project turns crash reports from the National Highway Traffic Safety Administration (NHTSA) into a table with one row per crash and an interactive Tableau dashboard.

**[View the interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/abdul.zarbi/viz/USAutonomousVehicleCrashAnalysis20212025/Dashboard1)**

![Dashboard with headline counts, a monthly trend, crashes by company, city and state, and injury outcomes](output/figures/dashboard.png)

**Tools:** R (tidyverse, janitor) · Tableau Public

## Key findings

- **1,986 crashes** were reported in 17 states and Washington, DC, from July 2021 through December 2025. December 2025 is only partly reported.
- **Waymo accounts for 76% of them** (1,513). Cruise follows with 155 and Zoox with 115. These are counts, not crash rates, so they do not show which company is safer.
- **About 1 in 10 crashes had a reported injury** (194, or 9.8%). Of those, seven had a serious injury and two were fatal. Another 36 crashes have an unknown injury outcome. A crash in this data does not mean the self-driving vehicle was at fault.
- **Austin ranks fourth among US cities** with 140 crashes, after San Francisco (880), Los Angeles (206) and Phoenix (204). Austin had 27 crashes in 2024 and 82 in January–November 2025; 70 of those 82 involved Waymo. These counts do not show whether the risk per mile changed.
- **Cruise peaked at 30 crashes in August 2023**, then fell to 16 in September and 11 in October. California [suspended its driverless permits](https://www.dmv.ca.gov/portal/news-and-media/dmv-statement-on-cruise-llc-suspension/) on October 24, 2023, and Cruise [paused driverless operations nationwide](https://techcrunch.com/2023/10/26/cruise-pauses-all-driverless-robotaxi-operations-to-rebuild-public-trust/) two days later. Only four Cruise crashes appear after October 2023.

## Data

| | |
|---|---|
| Source | [NHTSA Standing General Order 2021-01](https://www.nhtsa.gov/laws-regulations/standing-general-order-crash-reporting), Automated Driving Systems (ADS) incident reports |
| Files | Archive file and current file, downloaded February 11, 2026 |
| Covers | Crashes from July 2021 through December 2025 (December is partial) |
| One row is | One crash, after updated and duplicate reports are combined |
| Driver assistance | NHTSA publishes driver-assistance (Level 2) crashes separately. A few may remain here; see Limitations. |

### Why 1,986 crashes and not 2,372?

An earlier version of this project counted 2,372 incidents. Those were reports, not crashes. One crash can have more than one report, usually because more than one company filed one.

| Step | Rows left |
|---|---|
| Raw rows in both files | 2,776 |
| Keep the latest version of each report | 2,372 |
| Remove 1 report with no date and 2 driver-assistance reports | 2,369 |
| Combine reports about the same crash | **1,986** |

When reports about one crash disagree, the script keeps the worst injury level.

## How to reproduce

**To use the numbers shown here,** open `output/tables/tableau_av_crashes.csv`. You do not need to run anything.

**To rebuild the table from NHTSA's latest files** (this replaces that CSV, and the counts will differ because NHTSA updates its data):

1. Clone the repo and open `Austin_AV_Safety.Rproj` in RStudio (R 4.1 or later).
2. Install the packages once: `install.packages(c("tidyverse", "janitor"))`
3. Run `scripts/01_download_data.R` to download the two NHTSA files into `data/raw/`.
4. Run `scripts/02_clean_data.R`. It writes `output/tables/tableau_av_crashes.csv`, then runs data checks and stops with an error if one fails.

## Repo status

| Files | Status |
|---|---|
| `01_download_data.R`, `02_clean_data.R`, `tableau_av_crashes.csv` | Current. The dashboard uses these. |
| `03_mysql_setup.sql`, `04b_data_validation.R`, `05_analysis.R` | From the first version. They need a rewrite and do not run cleanly yet. |
| `data/clean/`, charts `01`–`06` in `output/figures/`, other tables in `output/tables/` | From the first version. They count reports or report versions, not crashes, and the charts cover Texas only. Do not compare them with the numbers above. |

## Limitations

- **Counts are not rates.** The reports do not include each company's fleet size or total miles driven. A company with more vehicles on the road will usually report more crashes.
- **Involved does not mean at fault.** The reports show that a self-driving vehicle was in the crash, not who caused it.
- **Companies report their own crashes.** What gets reported depends on the company and on what its vehicles record.
- **A few driver-assistance crashes may remain.** NHTSA's data still labels 12 of the 1,986 crashes as driver assistance. Some labels look wrong, but up to seven (0.4%) may be correct. Removing those seven would leave 1,979 crashes in 16 states and DC, and would not change the main findings.
- **The reporting rules changed.** NHTSA amended the order in 2021, 2023 and 2025, so crash counts from different years are not fully comparable.
- **Recent months can still change** as companies file late or updated reports.

## Author

Abdul Zarbi, data analyst in Austin, Texas

[Portfolio](https://abdulzarbi.com) · [LinkedIn](https://linkedin.com/in/abdulzarbi) · [GitHub](https://github.com/AbdulZarbi)
