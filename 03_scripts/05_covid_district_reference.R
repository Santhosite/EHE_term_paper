# =============================================================================
# 05_covid_district_reference.R
# Purpose : List every State-District pair in the district-level COVID-19 dataset,
#           to be matched later with TUS district codes.
# Input   : 01_data_raw/github API Covid19 dataset.xlsx
#           ⚠ TO VERIFY: source of this file (it appears to be district-wise
#           data from the covid19india.org API).
# Output  : 02_data_clean/state_district_reference.csv
# Status  : Started; the district matching itself is not written yet.
# =============================================================================

library(tidyverse)
library(here)
library(readxl)   # read_excel() (was missing in the original)

covid <- read_excel(here("01_data_raw", "github API Covid19 dataset.xlsx"))

names(covid)

district_map <- covid %>%
  distinct(State, District) %>%
  arrange(State, District) # Sorts them alphabetically

# View the first few rows
head(district_map)

if (interactive()) view(district_map)

write.csv(district_map, here("02_data_clean","state_district_reference.csv"), 
          row.names = FALSE)

