#Script: 05_analysis.R 
#Purpose: Analyze and visualize Austin AV incident data
# By: Abdul Zarbi
# Date: 2026-02-15

# load libraries
library(tidyverse)
library(scales)
install.packages("Scales")

# load data
texas <- read_csv("data/clean/texas_av_incident_clean.csv",
                  show_col_types = FALSE)
austin <- texas |> filter(city == "Austin")

cat("Texas:", nrow(texas), "| Austin:", nrow(austin), "\n")

# Custom theme and colors

theme_av <- theme_minimal(base_size = 13) +
      theme(
            plot.title = element_text(face = "bold", size = 16), 
            plot.subtitle = element_text(color = "gray40"),
            legend.position = "bottom", 
            panel.grid.minor = element_blank()
      )

company_colors <- c(
      "Waymo" =    "#4285F4",
      "Cruise/GM"= "#FF6B35",
      "Tesla"    = "#CC0000",
      "Avride"   = "#7B2D8E",
      "VW ADMT"  = "#003087",
      "Argo AI"  = "#00A86B",
      "Ford"     = "#1C3F94",
      "Mobileye" = "#00B4D8",
      "Transdev" = "#E9C46A",
      "Aurora"   = "#FF9F1C",
      "PACCAR"   = "#6D6875",
      "Kodiak"   = "#2B9348",
      "Nuro"     = "#F72585",
      "Other"    = "#999999"
)

# Create output folder

dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)

#CHART 1: Totla Incident by Company ( Bar Chart)
#Purpose:P Show the big picture - which companise have the most crashes

p1 <- texas |>
      count(company, sort = TRUE) |>
      ggplot(aes(x = reorder(company, n), y = n, fill = company)) +
      geom_col(show.legend = FALSE) +
      geom_text(aes(label = n), hjust = 0.2, size = 4) +
      coord_flip() +
      scale_fill_manual(values = company_colors) +
      labs(
            title = "Av Crash Incident in Texas by Company",
            subtitle = "NHTSA Standing General Order Reports (ADS Only)", 
            x = NULL,
            y = "Number of Incidents",
            caption = "Source: NHTSA SGO Crash Reporting Data"
      ) +
      theme_av
p1 + theme(panel.grid = element_blank())

      p1 # Display the chart
     
      ggsave("output/figures/01_incident_by_company.png", p1,
             width = 10, height = 6, dpi = 300)
      cat("Chart 1 saved!\n")
      
#CHART 2 : Monthly Trend (Line Chart)
# Purpose: Show how AV Incident grew over time by company
      
p2 <- texas |>
      filter(!is.na(incident_ym)) |>
      count(incident_ym, company) |>
      ggplot(aes(x = incident_ym, y = n, color = company)) +
      geom_line(linewidth = 1) + 
      geom_point(size = 2) +
      scale_color_manual(values = company_colors) +
      scale_x_date(date_breaks = "3 months", date_labels = "%b %Y") +
      labs(
            title = "Monthly AV Crash Incidents in Texas", 
            subtitle = "Trend by Company Over Time",
            x = NULL,
            y = "Incidents per Month", 
            color = "Company", 
            caption = "Source: NHTSA SGO Crash Reporting Data"
      ) +
      theme_av +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave("output/figures/02_monthly_trend.png", p2,
       width = 12, height = 6, dpi = 300)
cat("Chart 2 Saved!\n")

top_5 <- texas |>
      count(company, sort = TRUE) |>
      head(5) |>
      pull(company)

top_5

p2 <- texas |>
      filter(company %in% top_5, !is.na(incident_ym)) |>
      count(incident_ym, company) |>
      ggplot(aes(x = incident_ym, y = n, color = company)) +
      geom_line(linewidth = 1.2) +
      geom_point(size = 2.5) +
      scale_color_manual(values = company_colors) +
      scale_x_date(date_breaks = "3 months", date_labels = "%b %Y") +
      labs(
            title = "Monthly AV Crash Incident in Texas (Top 5 Companies)",
            subtitle = "Cruise/GM, surged in 2023 then ceased; Waymo ramped up in 2025",
            x = NULL,
            y = "Incident per Month",
            color = "Company",
            caption = "Source: NHTSA SGO Crash Reporting Data"
      ) +
      theme_av +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
      
p2

# More cleaned Monthly trends 
p2b <- texas |>
      filter(company %in% top_5, !is.na(incident_ym)) |>
      count(incident_ym, company) |>
      ggplot(aes(x = incident_ym, y = n, color = company)) +
      geom_line(linewidth = 1) +
      geom_point(size = 1.5) +
      scale_color_manual(values = company_colors) +
      scale_x_date(date_breaks = "6 months", date_labels = "%b %Y") +
      facet_wrap(~company, ncol = 1, scales = "free_y") +
      labs(
            title    = "Monthly AV Crash Incidents by Company",
            subtitle = "Each company shown separately for clarity",
            x = NULL,
            y = "Incidents",
            caption  = "Source: NHTSA SGO Crash Reporting Data"
      ) +
      theme_av +
      theme(
            axis.text.x    = element_text(angle = 45, hjust = 1),
            legend.position = "none",
            strip.text     = element_text(face = "bold", size = 12)
      )

p2b

ggsave("output/figures/02_monthly_trend.png", p2,
       width = 12, height = 6, dpi = 300)

ggsave("output/figures/02b_monthly_faceted.png", p2b,
       width = 10, height = 10, dpi = 300)


p3 <- texas |>
      filter(company %in% top_5) |>
      mutate(location = ifelse(city == "Austin", "Austin", "Other Texas")) |>
      count(company, location) |>
      ggplot(aes(x = reorder(company, n), y = n, fill = location)) +
      geom_col(position = "dodge") +
      coord_flip() +
      scale_fill_manual(values = c("Austin" = "#2E86AB", "Other Texas" = "#D4D4D4")) +
      labs(
            title = "Austin vs. Rest of Texas: AV incidents by Company",
            subtitle = "Austin dominates AV activity in Texas", 
            x = NULL,
            y = "Number of Incidents",
            fill = "lcoation",
            caption = "Source: NHTSA SGO Crash Reporting Data"
      ) +
      theme_av
p3 + theme(panel.grid = element_blank())

p3

ggsave("output/figures/03_austin_vs_texas.png", p3,
       width = 10, height = 6, dpi = 300)
cat("Chart 3 saved!\n")

#CHART 4: Incident Severity by Company (Stacked Bar Chart)
#Purpose: Show how severe the crashes are by company  
# 5-day report: Sever (Injury, tow-way, airbag deployment)
# Monthly Report = less sever (property damage only)
p4 <- texas |>
    filter(company %in% top_5, !is.na(report_type)) |>
   count(company, report_type) |>
   ggplot(aes(x = reorder(company, n), y =n, fill = report_type)) +
   geom_col(position = "stack") +
   coord_flip() +
   scale_fill_manual(values = c(
      "5-Day" = "#E63946",
      "Monthly" = "#1D3557"
   )) +
   labs(
      title    = "Incident Severity by AV Company in Texas",
      subtitle = "5-Day reports indicate severe incidents; Monthly = less severe",
      x = NULL,
      y = "Number of Incidents",
      fill     = "Report Type",
      caption  = "Source: NHTSA SGO Crash Reporting Data"
   ) +
   theme_av
p4
ggsave("output/figures/04_severity_by_company.png", p4,
       width = 10, height = 6, dpi = 300)
cat("Chart 4 saved!\n")

texas |> count(report_type)

# CHART 4: Incident Severity by Company
# Group report types into Severe vs Routine

p4 <- texas |>
   filter(company %in% top_5, !is.na(report_type)) |>
   mutate(
      severity = case_when(
         report_type %in% c("1-Day", "5-Day") ~ "Severe (1-Day / 5-Day)",
         report_type == "Monthly"              ~ "Routine (Monthly)",
         TRUE                                  ~ "Follow-up Update"
      )
   ) |>
   count(company, severity) |>
   ggplot(aes(x = reorder(company, n), y = n, fill = severity)) +
   geom_col(position = "stack") +
   coord_flip() +
   scale_fill_manual(values = c(
      "Severe (1-Day / 5-Day)" = "#E63946",
      "Routine (Monthly)"      = "#457B9D",
      "Follow-up Update"       = "#A8DADC"
   )) +
   labs(
      title    = "Incident Severity by AV Company in Texas",
      subtitle = "1-Day and 5-Day reports indicate severe crashes (injury, fatality, tow-away)",
      x = NULL,
      y = "Number of Incidents",
      fill     = "Severity",
      caption  = "Source: NHTSA SGO Crash Reporting Data"
   ) +
   theme_av

p4

ggsave("output/figures/04_severity_by_company.png", p4,
       width = 10, height = 6, dpi = 300)
cat("Chart 4 saved!\n")

#CHART 5: Austin Montly Trend (Stacked Bar)
# purpose: Show growth of AV activity in Austin over time by company

p5 <- austin |>
   filter(!is.na(incident_ym)) |>
   count(incident_ym, company) |>
   ggplot(aes(x = incident_ym, y = n, fill = company)) +
   geom_col(position = "stack") +
   scale_fill_manual(values = company_colors) +
   scale_x_date(date_breaks = "3 months", date_labels = "%b %Y") +
   labs(
      title = "Austin AV Crash Incidents Over Time",
      subtitle = "Stacked by Company - showing the shift from Cruise to Waymo",
      x = NULL,
      y = "Incidents per Month",
      fill = "Company",
      caption = "Source: NHTSA SGO Crash Reporting Data"
   ) +
   theme_av +
   theme(axis.text.x = element_text(angle = 45, hjust = 1))

p5
ggsave("output/figures/05_austin_monthly_trned.png", p5,
       width = 12, height = 6, dpi = 300)
cat("Chart 5 saved!\n")


# CHART 6: Year-over-Year Comparison
# Purpose: Show the annual growth of AV incidents


p6 <- texas |>
   filter(!is.na(incident_year), company %in% top_5) |>
   count(incident_year, company) |>
   ggplot(aes(x = factor(incident_year), y = n, fill = company)) +
   geom_col(position = "dodge") +
   scale_fill_manual(values = company_colors) +
   labs(
      title    = "Year-over-Year AV Incidents in Texas",
      subtitle = "Annual growth by company (Top 5)",
      x = "Year",
      y = "Number of Incidents",
      fill     = "Company",
      caption  = "Source: NHTSA SGO Crash Reporting Data"
   ) +
   theme_av

p6

ggsave("output/figures/06_yearly_comparison.png", p6,
       width = 10, height = 6, dpi = 300)
cat("Chart 6 saved!\n")



# KEY FINDINGS SUMMARY


cat("\n=== KEY FINDINGS ===\n")
cat("─────────────────────────────────────────\n")

cat("\n1. TOTAL INCIDENTS\n")
cat("   Texas:", nrow(texas), "\n")
cat("   Austin:", nrow(austin), "\n")

cat("\n2. TOP COMPANIES (Texas)\n")
texas |> count(company, sort = TRUE) |> head(5) |>
   mutate(line = paste0("   ", row_number(), ". ", company, ": ", n)) |>
   pull(line) |> cat(sep = "\n")

cat("\n\n3. AUSTIN DOMINANCE\n")
cat("   Austin has", round(nrow(austin)/nrow(texas)*100, 1), 
    "% of all Texas AV incidents\n")

cat("\n4. TIMELINE\n")
cat("   Earliest:", as.character(min(texas$report_date, na.rm = TRUE)), "\n")
cat("   Latest:", as.character(max(texas$report_date, na.rm = TRUE)), "\n")

cat("\n─────────────────────────────────────────\n")
cat("All charts saved to: output/figures/\n")
cat("=== Analysis Complete ===\n")

# Summary1 : Monthly trend by company (for line chart)

texas |>
   filter(!is.na(incident_ym), company %in% top_5) |>
   count(incident_ym, company) |>
   rename(date = incident_ym, incidents = n) |>
   write_csv("output/tables/tableau_monthly_trend.csv")

# Summmary 2: Company comparison for bar charts and KPIs

texas |>
   group_by (company) |>
   summarise(
      total_incidents = n(),
      austin_incidents = sum(city == "Austin", na.rm = TRUE),
      first_report = min(report_date, na.rm = TRUE),
      last_report = max(report_date, na.rm = TRUE),
      .groups = "drop"
   ) |>
   arrange(desc(total_incidents)) |>
   write_csv("output/tables/tableau_company_summary.csv")

# Summary 3: Austin detail data for map and detailed views

austin |>
   select(report_id, company, report_date, incdident_year,
          report_type, city, model, latitude, longitude, crash_with, highest_injury_severity_alleged,
          roadway_type) |> 
   write_csv("output/tables/tableau_austin_details.csv")
cat("All 3 Tableau files saved to output/tables/\n")

list.files("output/tables")

# Create a all US state dataset for Tableau project 
all_us <- read_csv("data/raw/nhtsa_ads_combined.csv",
                   col_types = cols(.Defunct = "c"))

list.files("data/raw/")
library(tidyverse)
library(janitor)
install.packages("janitor")
archive <- read_csv("data/raw/nhtsa_ads_archive.csv",
                    col_types = cols(.default = "c"))
current <- read_csv("data/raw/nhtsa_ads_current.csv",
                    col_types = cols(.default = "c"))
all_us <- bind_rows(archive, current) |>
   clean_names() |>
   distinct()

cat("Combined (dedulicated):", nrow(all_us), "\n")

# Standardize company names (same logic as Phase 4)
us_clean <- all_us |>
   mutate(
      # Clean company name from reporting_entity
      company = case_when(
         str_detect(reporting_entity, regex("waymo", ignore_case = TRUE))    ~ "Waymo",
         str_detect(reporting_entity, regex("cruise|general motors", ignore_case = TRUE)) ~ "Cruise/GM",
         str_detect(reporting_entity, regex("tesla", ignore_case = TRUE))    ~ "Tesla",
         str_detect(reporting_entity, regex("aurora", ignore_case = TRUE))   ~ "Aurora",
         str_detect(reporting_entity, regex("paccar", ignore_case = TRUE))   ~ "PACCAR",
         str_detect(reporting_entity, regex("kodiak", ignore_case = TRUE))   ~ "Kodiak",
         str_detect(reporting_entity, regex("nuro", ignore_case = TRUE))     ~ "Nuro",
         str_detect(reporting_entity, regex("zoox", ignore_case = TRUE))     ~ "Zoox",
         str_detect(reporting_entity, regex("argo", ignore_case = TRUE))     ~ "Argo AI",
         str_detect(reporting_entity, regex("transdev", ignore_case = TRUE)) ~ "Transdev",
         str_detect(reporting_entity, regex("avride", ignore_case = TRUE))   ~ "Avride",
         str_detect(reporting_entity, regex("mobileye", ignore_case = TRUE)) ~ "Mobileye",
         str_detect(reporting_entity, regex("ford", ignore_case = TRUE))     ~ "Ford",
         str_detect(reporting_entity, regex("volkswagen|vw admt", ignore_case = TRUE)) ~ "VW ADMT",
         str_detect(reporting_entity, regex("may mobility", ignore_case = TRUE)) ~ "May Mobility",
         str_detect(reporting_entity, regex("toyota", ignore_case = TRUE))   ~ "Toyota",
         str_detect(reporting_entity, regex("daimler|torc", ignore_case = TRUE)) ~ "Daimler/Torc",
         str_detect(reporting_entity, regex("plus", ignore_case = TRUE))     ~ "PlusAI",
         str_detect(reporting_entity, regex("motional", ignore_case = TRUE)) ~ "Motional",
         str_detect(reporting_entity, regex("apple", ignore_case = TRUE))    ~ "Apple",
         str_detect(reporting_entity, regex("navya", ignore_case = TRUE))    ~ "Navya",
         str_detect(reporting_entity, regex("beep", ignore_case = TRUE))     ~ "Beep",
         str_detect(reporting_entity, regex("gatik", ignore_case = TRUE))    ~ "Gatik",
         TRUE ~ reporting_entity
      ),
      
      # Parse dates
      report_month = as.numeric(report_month),
      report_year  = as.numeric(report_year),
      report_date  = make_date(report_year, report_month, 1),
      
      # Parse coordinates
      latitude  = as.numeric(latitude),
      longitude = as.numeric(longitude),
      
      # Create useful flags
      is_austin = city == "Austin",
      is_texas  = state == "TX",
      
      # Clean state name
      state = toupper(str_trim(state)),
      
      # Severity grouping
      severity = case_when(
         report_type %in% c("1-Day")   ~ "Critical",
         report_type %in% c("5-Day")   ~ "Severe",
         report_type == "Monthly"       ~ "Routine",
         TRUE                           ~ "Follow-up"
      )
   )

cat("Cleaned rows:", nrow(us_clean), "\n")
cat("Companies:", n_distinct(us_clean$company), "\n")
cat("States:", n_distinct(us_clean$state, na.rm = TRUE), "\n")


us_clean |> count(company, sort = TRUE) |> print(n=25)
us_clean |> count(state, sort = TRUE) |> print(n = 15)
us_clean |> count(city, sort = TRUE) |> print(n = 15)
us_clean |> count(severity, sort = TRUE)

# Select the columns Tableau needs
tableau_us <- us_clean |>
   select(
      report_id,
      company,
      report_type,
      severity,
      report_date,
      report_year,
      report_month,
      city,
      state,
      is_austin,
      is_texas,
      latitude,
      longitude,
      make,
      model,
      crash_with,
      highest_injury_severity_alleged,
      roadway_type,
      lighting,
      cp_pre_crash_movement,
      sv_pre_crash_movement,
      narrative
   )

# Save it
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)

write_csv(tableau_us, "output/tables/tableau_us_full.csv")

cat("Saved:", nrow(tableau_us), "rows x", ncol(tableau_us), "columns\n")
cat("File: output/tables/tableau_us_full.csv\n")

# State summary (for the map)
us_clean |>
   count(state, sort = TRUE) |>
   rename(incidents = n) |>
   write_csv("output/tables/tableau_state_summary.csv")

# Company summary (for bar chart)
us_clean |>
   group_by(company) |>
   summarise(
      total_incidents = n(),
      states_active   = n_distinct(state, na.rm = TRUE),
      cities_active   = n_distinct(city, na.rm = TRUE),
      first_report    = min(report_date, na.rm = TRUE),
      last_report     = max(report_date, na.rm = TRUE),
      severe_count    = sum(severity %in% c("Critical", "Severe"), na.rm = TRUE),
      .groups = "drop"
   ) |>
   arrange(desc(total_incidents)) |>
   write_csv("output/tables/tableau_company_summary.csv")

# Monthly trend (for line chart)
us_clean |>
   filter(!is.na(report_date)) |>
   count(report_date, company) |>
   rename(date = report_date, incidents = n) |>
   write_csv("output/tables/tableau_monthly_trend.csv")

cat("\nAll Tableau files saved!\n")
list.files("output/tables/")

# Run these if you haven't already
us_clean |> count(company, sort = TRUE) |> print(n = 25)

us_clean |> count(state, sort = TRUE) |> print(n = 15)

us_clean |> count(city, sort = TRUE) |> print(n = 15)

us_clean |> count(severity, sort = TRUE)

tableau_us <- us_clean |>
   select(
      report_id,
      company,
      report_type,
      severity,
      report_date,
      report_year,
      report_month,
      city,
      state,
      is_austin,
      is_texas,
      latitude,
      longitude,
      make,
      model,
      crash_with,
      highest_injury_severity_alleged,
      roadway_type,
      lighting,
      mileage,
      cp_pre_crash_movement,
      sv_pre_crash_movement,
      narrative
   ) |>
   mutate(
      # Remove line breaks and extra spaces from narrative
      narrative = str_replace_all(narrative, "[\r\n]+", " "),
      narrative = str_squish(narrative)
   )

write_csv(tableau_us, "output/tables/tableau_us_full.csv")

cat("Rows:", nrow(tableau_us), "\n")

# Cleaning NA for a NV state for Tableau

us_clean |> filter(city == "Las Vegas") |> count(state)

us_clean |>
   filter(city == "Las Vegas", state != "NV") |>
   select(report_id, city, state, company)
us_clean <- us_clean |>
   mutate(
      state = case_when(
         city == "Las Vegas"     ~ "NV",
         city == "San Francisco" ~ "CA",
         city == "Phoenix"       ~ "AZ",
         city == "Austin"        ~ "TX",
         city == "Los Angeles"   ~ "CA",
         city == "Atlanta"       ~ "GA",
         city == "Houston"       ~ "TX",
         city == "Miami"         ~ "FL",
         TRUE ~ state
      )
   )

# Verify
us_clean |> filter(city == "Las Vegas") |> count(state)

tableau_us <- us_clean |>
   select(
      report_id, company, report_type, severity,
      report_date, report_year, report_month,
      city, state, is_austin, is_texas,
      latitude, longitude, make, model,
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
cat("Re-exported:", nrow(tableau_us), "rows\n")

# Verify Las Vegas is fixed
us_clean |> filter(city == "Las Vegas") |> count(state)
