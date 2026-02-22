# Data Validation Framework
# Checkup the data set with these following issues  
#CHECK 1: Row Count & Duplicates     → "Do I have the right amount of data?"
#CHECK 2: Missing Values (NAs)       → "Is anything blank that shouldn't be?"
#CHECK 3: Data Types                  → "Are numbers stored as numbers?"
#CHECK 4: Value Consistency           → "Are categories spelled the same way?"
#CHECK 5: Logical Relationships       → "Does City match State? Do dates make sense?"
#CHECK 6: Outliers & Anomalies       → "Is anything suspiciously high or low?"


#=======================================================================================
# DATA VALIDATION CHECKLIST
# Run this BEFORE any visualization or export

library(tidyverse)

cat("====================================\n")
cat("CHECK 1: ROW COUNT & DUPLICATES\n")
cat("====================================\n\n")

#Total rows 
cat("Total rows:", nrow(us_clean), "\n")

# Check for duplicate report IDs
dupes <- us_clean |>
      count(report_id, sort = TRUE) |>
      filter(n >1)
dupes

cat("Duplicate report IDs:", nrow(dupes), "\n")

if (nrow(dupes) > 0) {
      cat("\n️  Duplicates found:\n")
      print(dupes |> head(10))
} else {
      cat("✓ No duplicates\n")
}
install.packages("shinychat")

us_clean |>
      filter(report_id == "28349-5694") |>
      select(report_id, report_version, company, report_type, report_date, city, state)
us_clean |>
      filter(report_id %in% dupes$report_id) |>
      count(report_type, sort = TRUE)

# Before dedup
cat("Before:", nrow(us_clean), "rows\n")

# Keep only the highest version of each report
us_clean <- us_clean |>
      mutate(report_version = as.numeric(report_version)) |>
      group_by(report_id) |>
      filter(report_version == max(report_version, na.rm = TRUE)) |>
      ungroup()

cat("After:", nrow(us_clean), "rows\n")

# Verify — no more duplicates
us_clean |>
      count(report_id, sort = TRUE) |>
      filter(n > 1) |>
      nrow() |>
      cat("Remaining duplicates:", ., "\n")


# Confirm zero duplicates
us_clean |>
      count(report_id, sort = TRUE) |>
      filter(n > 1) |>
      nrow() |>
      cat("Remaining duplicates:", ., "\n")

dupes_remaining <- us_clean |>
      count(report_id, sort = TRUE) |>
      filter(n > 1)

cat("Remaining duplicates:", nrow(dupes_remaining), "\n")

key_columns <- c("report_id", "company", "report_type", "severity",
                 "report_date", "report_year", "city", "state",
                 "latitude", "longitude")

us_clean |>
      select(all_of(key_columns)) |>
      summarise(across(everything(), ~sum(is.na(.)))) |>
      pivot_longer(everything(), names_to = "column", values_to = "na_count") |>
      mutate(
            total = nrow(us_clean),
            pct   = round(na_count / total * 100, 1)
      ) |>
      print()
key_columns <- c("report_id", "company", "report_type", "severity",
                 "report_date", "report_year", "city", "state",
                 "latitude", "longitude")

us_clean |> select(latitude, longitude) |> head(10)
us_clean |>
      select(all_of(key_columns)) |>
      summarise(across(everything(), ~sum(is.na(.)))) |>
      pivot_longer(everything(), names_to = "column", values_to = "na_count") |>
      mutate(
            total = nrow(us_clean),
            pct   = round(na_count / total * 100, 1)
      ) |>
      print()

archive <- read_csv("data/raw/nhtsa_ads_archive.csv", col_types = cols(.default = "c"))
names(archive)[str_detect(names(archive), regex("lat|long", ignore_case = TRUE))]
archive |> select(matches("lat|long")) |> filter(!is.na(Latitude)) |> head(5)
# Check what the redacted values look like
us_clean |> pull(latitude) |> head(3)

# Fix city and state NAs
us_clean |> filter(is.na(city)) |> select(report_id, company, city, state)
us_clean |> filter(is.na(state)) |> select(report_id, company, city, state)

# Fix what we can
us_clean <- us_clean |>
      mutate(
            city  = ifelse(is.na(city), "Unknown", city),
            state = ifelse(is.na(state), "Unknown", state)
      )

# Verify — zero NAs in city and state
cat("City NAs:", sum(is.na(us_clean$city)), "\n")
cat("State NAs:", sum(is.na(us_clean$state)), "\n")

tableau_us <- us_clean |>
      select(
            report_id, company, report_type, severity,
            report_date, report_year, report_month,
            city, state, is_austin, is_texas,
            make, model,
            crash_with, highest_injury_severity_alleged,
            roadway_type, lighting,
            cp_pre_crash_movement, sv_pre_crash_movement,
            narrative
      ) |>
      mutate(
            narrative = str_replace_all(narrative, "[\r\n]+", " "),
            narrative = str_squish(narrative)
      )

write_csv(tableau_us, "output/tables/tableau_us_full.csv")
cat("Final export:", nrow(tableau_us), "rows x", ncol(tableau_us), "columns\n")


cat("\n=== FINAL DATA SUMMARY ===\n")
cat("Total incidents:", nrow(tableau_us), "\n")
cat("Companies:", n_distinct(tableau_us$company), "\n")
cat("States:", n_distinct(tableau_us$state), "\n")
cat("Cities:", n_distinct(tableau_us$city), "\n")
cat("Date coverage:", sum(!is.na(tableau_us$report_date)), 
    "of", nrow(tableau_us), "have dates\n")

cat("\nTop 5 companies:\n")
tableau_us |> count(company, sort = TRUE) |> head(5) |> print()

cat("\nTop 5 states:\n")
tableau_us |> count(state, sort = TRUE) |> head(5) |> print()

cat("\nSeverity:\n")
tableau_us |> count(severity, sort = TRUE) |> print()

