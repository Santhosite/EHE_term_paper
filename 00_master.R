# =============================================================================
# 00_master.R — builds the cleaned TUS 2019 and TUS 2024 datasets.
#
# Before running: put the raw data in 01_data_raw/ (see 01_data_raw/README.md).
# Usage: open EHE_term_paper.Rproj in RStudio, then source("00_master.R")
# =============================================================================

library(here)

source(here("00_install_packages.R"))

scripts <- c(
  "01_tus2019_import_merge.R",      # -> 02_data_clean/tus19_merged.rds
  "02_tus2019_add_reading_time.R",  # -> 02_data_clean/tus19_with_reading_time.rds
  "04_tus2024_clean_merge.R",       # -> 02_data_clean/final_24.rds
  "03_tus2019_structure.R",         # -> 02_data_clean/final_19.rds (needs final_24.rds)
  "05_covid_district_reference.R"   # -> 02_data_clean/state_district_reference.csv
)

for (s in scripts) {
  message("\n>>> Running ", s)
  source(here("03_scripts", s))
  rm(list = setdiff(ls(), "scripts"))   # start each script with a clean workspace
}
message("\nDone. Final datasets: 02_data_clean/final_19.rds and final_24.rds")
