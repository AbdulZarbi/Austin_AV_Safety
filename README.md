# Self-Driving Vehicle Crashes in the US, 2021–2025

Which companies, cities and states have the most reported self-driving vehicle crashes, and how does Austin, Texas compare? This project combines crash reports from the National Highway Traffic Safety Administration (NHTSA) into one row per crash and shows the results in an interactive Tableau dashboard.

**[View the interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/abdul.zarbi/viz/Self-DrivingVehicleCrashesintheUS20212025Updated/USAVIncidents)**

![Dashboard with headline counts, a monthly trend by company, crashes by company, city and state, injury outcomes and what the vehicles hit](output/figures/dashboard.png)

**Tools:** R (tidyverse, janitor) · Tableau Public

## Key findings

- **1,986 crashes** were reported in 17 states and Washington, DC, from July 2021 through December 2025 (December 2025 is partial). Crashes rose from 543 in 2024 to 923 in 2025, nearly half of the total.
- **Waymo had 76% of the crashes** (1,513). Cruise follows with 155 and Zoox with 115. These are counts, not crash rates, so they do not show which company is safer.
- **About 1 in 10 crashes had a reported injury** (194, or 9.8%). Seven had a serious injury and two were fatal. The yearly share with a reported injury stayed about 9% to 12% from 2022 to 2025, even as crashes rose. In 54% of crashes (1,081), companies reported the self-driving vehicle as stopped or parked just before the crash. This does not show who was at fault.
- **Austin ranks fourth among US cities** with 140 crashes, after San Francisco (880), Los Angeles (206) and Phoenix (204). Crashes in Austin tripled, from 27 in 2024 to 84 in 2025; Waymo had 72 of the 84. These are counts, not rates.
- **Cruise peaked at 30 crashes in August 2023**, then fell to 16 in September and 11 in October. California [suspended Cruise's driverless permits](https://www.dmv.ca.gov/portal/news-and-media/dmv-statement-on-cruise-llc-suspension/) on October 24, 2023. Two days later, Cruise [paused driverless operations nationwide](https://techcrunch.com/2023/10/26/cruise-pauses-all-driverless-robotaxi-operations-to-rebuild-public-trust/). Only four Cruise crashes appear after October 2023.

## The dashboard

The dashboard is a single page with headline counts, crashes per month by company, the top 10 companies and cities, injury outcomes, a state map and what the self-driving vehicles hit.

- Click a state, company, city or a type in "What the AV hit" (AV = autonomous vehicle) to filter the page; the Austin tile stays fixed. Ctrl-click (Cmd-click on a Mac) to select more than one.
- The pink line shows the share of crashes with a reported injury over the 3 months ending that month. It is hidden when there are fewer than 20 crashes in those 3 months.
- The monthly chart stops at November 2025 because December 2025 is only partly reported.

## Data

| | |
|---|---|
| Source | [NHTSA Standing General Order 2021-01](https://www.nhtsa.gov/laws-regulations/standing-general-order-crash-reporting), Automated Driving Systems (ADS) incident reports |
| Files | Archive file and current file, downloaded February 11, 2026 |
| Covers | Crashes from July 2021 through December 2025 (December is partial) |
| One row is | One crash (see Approach) |
| License | US government data, public domain |

## Approach

NHTSA publishes one row per report, not per crash. Companies file updated versions of their reports, and one crash can have reports from more than one company. `scripts/02_clean_data.R` builds one row per crash:

| Step | Rows left |
|---|---|
| Raw rows in both files | 2,776 |
| Keep only the latest version of each report | 2,372 |
| Remove 1 report with no date and 2 driver-assistance reports | 2,369 |
| Combine reports about the same crash | **1,986** |

NHTSA publishes driver-assistance (Level 2) crashes separately, so those reports are removed. Of the 1,986 crashes, 367 had more than one report. When reports about one crash disagree, the script keeps the most serious known injury level. The first version of this project counted reports (the second row of the table), not crashes. This version replaces it.

## How to reproduce

**To use the numbers shown here,** open `output/tables/tableau_av_crashes.csv`. You do not need to run anything.

**To rebuild the table from NHTSA's latest files** (this replaces that CSV, and the counts will differ because NHTSA updates its data):

1. Clone the repo and open `Austin_AV_Safety.Rproj` in RStudio (R 4.1 or later).
2. Install the packages once: `install.packages(c("tidyverse", "janitor"))` (tidyverse 2.0 or later).
3. Run `scripts/01_download_data.R` to download the two NHTSA files into `data/raw/`.
4. Run `scripts/02_clean_data.R`. It writes `output/tables/tableau_av_crashes.csv`, then runs data checks and stops with an error if one fails.

## Repo status

| Files | Status |
|---|---|
| `01_download_data.R`, `02_clean_data.R`, `tableau_av_crashes.csv`, `output/figures/dashboard.png` | Current. The scripts build the CSV that the dashboard uses; `dashboard.png` is the screenshot above. |
| `03_mysql_setup.sql`, `04b_data_validation.R`, `05_analysis.R` | From the first version. They need a rewrite and do not run cleanly yet. |
| `data/clean/`, charts `01`–`06` in `output/figures/`, other tables in `output/tables/` | From the first version. They count reports or report versions, not crashes, and the charts cover Texas only. Do not compare them with the numbers above. |

## Limitations

- **Counts are not rates.** The reports do not include miles driven or fleet size, so these counts cannot show whether self-driving vehicles are safer than human drivers. A company with more vehicles on the road will usually report more crashes.
- **Involved does not mean at fault.** The reports show that a self-driving vehicle was in the crash, not who caused it.
- **Companies report their own crashes.** Injuries are as reported by each company, and what gets reported depends on what its vehicles record. The injury outcome is unknown for 36 crashes.
- **A few driver-assistance crashes may remain.** NHTSA's data still labels 12 of the 1,986 crashes as driver assistance. Some labels look wrong, but up to seven (0.4%) may be correct. Removing those seven would leave 1,979 crashes in 16 states and DC; the counts would change slightly but not the main patterns.
- **The reporting rules changed.** NHTSA amended the order in 2021, 2023 and 2025, so crash counts from different years are not fully comparable.
- **Recent months can still change** as companies file late or updated reports.

## Author

Abdul Zarbi, data analyst in Austin, Texas

[Portfolio](https://abdulzarbi.com) · [LinkedIn](https://linkedin.com/in/abdulzarbi) · [GitHub](https://github.com/AbdulZarbi)