# =============================================================================
# Script: 02_clean_data.R
# Purpose: Turn the two raw NHTSA SGO ADS files into ONE ROW PER CRASH
# for Tableau and the R charts.
# Input: data/raw/nhtsa_ads_archive.csv, data/raw/nhtsa_ads_current.csv
# (run 01_download_data.R first)
# Output: output/tables/tableau_av_crashes.csv
# Author: Abdul Zarbi
# =============================================================================

library(tidyverse)
library(janitor)

# ---- 1. Read and stack the two raw files -----------------------------------
# Read every column as text so nothing is silently mis-typed.
# Note: read_csv() turns blank / whitespace-only cells into NA. base read.csv()
# does NOT, and would merge 15 unrelated crashes with a blank same_incident_id.
archive <- read_csv("data/raw/nhtsa_ads_archive.csv", col_types = cols(.default = "c"))
current <- read_csv("data/raw/nhtsa_ads_current.csv", col_types = cols(.default = "c"))

# NHTSA changed the form in 2025, so the files have different columns.
# bind_rows() keeps all columns and fills the missing ones with NA.
raw <- bind_rows(archive, current) |>
  clean_names() |>
  mutate(report_version = as.integer(report_version))

# ---- 2. One row per REPORT: keep the latest version -------------------------
# A report can be updated (version 2, 3, ...). The latest version has the most
# complete facts, but its report_type becomes "Update", so we save the
# original type first (skipping empty placeholder versions).
first_type <- raw |>
  filter(!report_type %in% c("Update", "10-Day Update", "No New or Updated Incident Reports")) |>
  group_by(report_id) |>
  slice_min(report_version, n = 1, with_ties = FALSE) |>
  ungroup() |>
  select(report_id, original_report_type = report_type)

reports <- raw |>
  group_by(report_id) |>
  slice_max(report_version, n = 1, with_ties = FALSE) |>
  ungroup() |>
  left_join(first_type, by = "report_id", relationship = "one-to-one")

# A crash with no incident date can't go on a timeline. Print it, then drop it.
cat("Reports dropped (no incident date):", sum(is.na(reports$incident_date)), "\n")
reports <- reports |> filter(!is.na(incident_date))

# Two reports are driver-assist (Level 2) crashes filed in the ADS file.
l2_reports <- c("10003-2932", "669-5206") # Navistar Lane Keep Assist, Hyundai HDA
reports <- reports |> filter(!report_id %in% l2_reports)

# ---- 3. Injury level per report --------------------------------------------
# Order matters: check the worst level first.
# Only the 2025 form records hospitalization ("W/ Hosp"), so it gets its own
# flag instead of being mixed into "Serious".
injury_order <- c("Fatal", "Serious", "Minor / moderate", "No injury reported", "Unknown")

reports <- reports |>
  mutate(
    injury_level = case_when(
      str_detect(highest_injury_severity_alleged, "Fatal") ~ "Fatal",
      str_detect(highest_injury_severity_alleged, "Serious") ~ "Serious",
      str_detect(highest_injury_severity_alleged, "Minor|Moderate") ~ "Minor / moderate",
      str_detect(highest_injury_severity_alleged, "No Injur") ~ "No injury reported",
      TRUE ~ "Unknown"
    ),
    # ordered factor: lets min() pick the worst level within a crash
    injury_level = factor(injury_level, levels = injury_order, ordered = TRUE),
    hospitalized = case_when(
      str_detect(highest_injury_severity_alleged, "W/ Hosp") ~ TRUE,
      str_detect(highest_injury_severity_alleged, "W/O Hosp") ~ FALSE,
      TRUE ~ NA # NA = not recorded (old form) or no injury
    )
  )

# ---- 4. One row per CRASH: merge co-reports ---------------------------------
# When two companies are tied to one crash, EACH files a report with the same
# same_incident_id. Keep the ADS developer's report, drop the partner's copy.
partner_entities <- c(
  "General Motors", # partner of Cruise
  "Transdev", # fleet operator for Waymo
  "Ford Motor", # partner of Argo AI
  "PACCAR", # truck maker for Aurora and Kodiak
  "Hyundai", # vehicle maker for Motional and Pony.ai
  "Toyota", # vehicle maker for May Mobility
  "Daimler Trucks", # partner of Torc
  "NVIDIA", # supplier to Mercedes-Benz
  "Bosch", # supplier to Mercedes-Benz
  "Local Motors", # vehicle maker for Beep
  "First Transit", # operator for Easymile
  "Navistar" # partner of TuSimple
) |>
  str_c(collapse = "|")

# Three partner copies that NHTSA did not link (checked in the narratives).
manual_links <- tribble(
  ~report_id, ~crash_id_fix,
  "540-6151", "250a095dea0e0fd", # GM copy of Cruise 30412-6145 ("Reference file")
  "30531-7368", "7cc5701d8d54ecb", # Transdev copy of Waymo 30270-7310
  "30531-2", "c26d492ac568c12" # Transdev copy of Waymo 30270-1 (same month, 15:10, SF, van)
)

crashes <- reports |>
  left_join(manual_links, by = "report_id", relationship = "one-to-one") |>
  mutate(
    crash_id = coalesce(crash_id_fix, same_incident_id, report_id),
    is_partner = str_detect(reporting_entity, regex(partner_entities, ignore_case = TRUE))
  ) |>
  group_by(crash_id) |>
  mutate(
    reports_filed = n(),
    # if the reports disagree, keep the WORST injury and any known location
    injury_level = min(injury_level), # factor order: Fatal is "smallest"
    hospitalized = if (any(hospitalized, na.rm = TRUE)) TRUE else first(hospitalized),
    city = coalesce(city, first(na.omit(city))),
    state = coalesce(state, first(na.omit(state)))
  ) |>
  arrange(is_partner, desc(report_version), .by_group = TRUE) |>
  slice(1) |> # developer's report first, then its latest version
  ungroup()

# ---- 5. Clean company, place and date ---------------------------------------
crashes <- crashes |>
  mutate(
    company = case_when(
      str_detect(reporting_entity, regex("waymo", ignore_case = TRUE)) ~ "Waymo",
      str_detect(reporting_entity, regex("cruise|general motors", ignore_case = TRUE)) ~ "Cruise",
      str_detect(reporting_entity, regex("zoox", ignore_case = TRUE)) ~ "Zoox",
      str_detect(reporting_entity, regex("tesla", ignore_case = TRUE)) ~ "Tesla",
      str_detect(reporting_entity, regex("may mobility", ignore_case = TRUE)) ~ "May Mobility",
      str_detect(reporting_entity, regex("aurora", ignore_case = TRUE)) ~ "Aurora",
      str_detect(reporting_entity, regex("kodiak", ignore_case = TRUE)) ~ "Kodiak",
      str_detect(reporting_entity, regex("argo", ignore_case = TRUE)) ~ "Argo AI",
      str_detect(reporting_entity, regex("motional", ignore_case = TRUE)) ~ "Motional",
      str_detect(reporting_entity, regex("avride", ignore_case = TRUE)) ~ "Avride",
      str_detect(reporting_entity, regex("mobileye", ignore_case = TRUE)) ~ "Mobileye",
      str_detect(reporting_entity, regex("volkswagen|vw admt", ignore_case = TRUE)) ~ "VW ADMT",
      str_detect(reporting_entity, regex("nuro", ignore_case = TRUE)) ~ "Nuro",
      # anything else: drop legal suffixes like ", LLC" / " Inc."
      TRUE ~ str_remove(reporting_entity, ",? (LLC|Inc\\.?|Corp\\.?|CORP|Incorporated)$")
    ),

    # City spelling: one style, then fix known typos
    city = str_to_title(str_squish(city)),
    city = case_when(
      city == "Miliptas" ~ "Milpitas",
      city %in% c("Wdc", "Washington Dc") ~ "Washington",
      TRUE ~ city
    ),
    # Fixes checked against the narrative, keyed on IDs (not city names)
    state = case_when(
      report_id == "30610-3719" ~ "NV", # Las Vegas, coded CA
      report_id == "30270-7054" ~ "AZ", # Phoenix, coded CA
      crash_id == "fe1703e2c778a2a" ~ "CA", # narrative: Los Angeles
      TRUE ~ str_to_upper(str_trim(state))
    ),
    city = if_else(crash_id == "fe1703e2c778a2a", "Los Angeles", city),
    city = coalesce(city, "Unknown"),
    state = coalesce(state, "Unknown"),
    is_austin = city == "Austin" & state == "TX",
    is_texas = state == "TX",

    # "JUN-2025" -> 2025-06-01. Every report has this date;
    # report_month/report_year only exist for Monthly reports.
    incident_month = my(incident_date),
    incident_year = year(incident_month),
    # The newest month is incomplete: its Monthly reports are not filed yet.
    # Re-check this after every new download.
    partial_month = incident_month == max(incident_month),
    original_report_type = coalesce(original_report_type, "Unknown"),

    injury_level = as.character(injury_level),
    any_injury = injury_level %in% c("Fatal", "Serious", "Minor / moderate"),
    narrative = str_squish(str_replace_all(narrative, "[\r\n]+", " "))
  )

# ---- 6. Export for Tableau --------------------------------------------------
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)

tableau_crashes <- crashes |>
  select(
    crash_id, report_id, reports_filed, company, reporting_entity,
    original_report_type, incident_month, incident_year, partial_month,
    city, state, is_austin, is_texas,
    injury_level, any_injury, hospitalized, highest_injury_severity_alleged,
    crash_with, roadway_type, sv_pre_crash_movement, cp_pre_crash_movement,
    make, model, narrative
  )

write_csv(tableau_crashes, "output/tables/tableau_av_crashes.csv", na = "")

# ---- 7. Validation: the script STOPS if a rule is broken --------------------
stopifnot(
  !any(duplicated(tableau_crashes$crash_id)), # one row per crash
  !any(is.na(tableau_crashes$incident_month)), # every crash has a date
  all(tableau_crashes$state[tableau_crashes$city == "Las Vegas"] == "NV")
)

# GM narratives cite the Cruise report they copy. Both must share a crash_id.
gm_refs <- reports |>
  filter(str_detect(reporting_entity, "General Motors")) |>
  mutate(cruise_id = str_match(narrative, "Reference file: (\\d+-\\d+)")[, 2]) |>
  filter(!is.na(cruise_id))
crash_of <- set_names(crashes$crash_id, crashes$report_id)
gm_crash <- coalesce(manual_links$crash_id_fix[match(gm_refs$report_id, manual_links$report_id)], gm_refs$same_incident_id)
stopifnot(all(gm_crash == crash_of[gm_refs$cruise_id], na.rm = TRUE))

last_full <- max(tableau_crashes$incident_month[!tableau_crashes$partial_month])
cat("\n=== VALIDATION (all checks passed) ===\n")
cat("Raw rows (all versions):", nrow(raw), "\n")
cat("Reports (latest version):", n_distinct(raw$report_id), "\n")
cat("Unique crashes:", nrow(tableau_crashes), "\n")
cat("Complete months:", format(min(tableau_crashes$incident_month), "%b %Y"), "to", format(last_full, "%b %Y"), "\n")
cat("Partial month crashes:", sum(tableau_crashes$partial_month), "\n")
cat("States:", n_distinct(setdiff(tableau_crashes$state, c("DC", "Unknown"))), "+ DC\n")
cat("Austin crashes:", sum(tableau_crashes$is_austin), "of", sum(tableau_crashes$is_texas), "in Texas\n\n")
tableau_crashes |> count(company, sort = TRUE) |> mutate(pct = round(n / sum(n) * 100, 1)) |> head(6) |> print()
tableau_crashes |> count(injury_level, sort = TRUE) |> print()
tableau_crashes |> count(hospitalized) |> print()
