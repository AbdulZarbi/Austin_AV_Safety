# =============================================================================
# Script: 01_download_data.R
# Purpose: Download NHTSA ADS crash data
# Author: Abdul Zarbi
# =============================================================================

library(tidyverse)

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

# Download archive data (2021-2024)
download.file(
  url = "https://static.nhtsa.gov/odi/ffdd/sgo-2021-01/Archive-2021-2025/SGO-2021-01_Incident_Reports_ADS.csv",
  destfile = "data/raw/nhtsa_ads_archive.csv",
  mode = "wb"
)

# Download current data (2025)
download.file(
  url = "https://static.nhtsa.gov/odi/ffdd/sgo-2021-01/SGO-2021-01_Incident_Reports_ADS.csv",
  destfile = "data/raw/nhtsa_ads_current.csv",
  mode = "wb"
)

cat("Downloads complete!\n")
