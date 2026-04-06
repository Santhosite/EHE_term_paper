library(tidyverse)
library(here)

covid <- read_excel("01_data_raw/github API Covid19 dataset.xlsx")

names(covid)

district_map <- covid %>%
  distinct(State, District) %>%
  arrange(State, District) # Sorts them alphabetically

# View the first few rows
head(district_map)

view(district_map)

write.csv(district_map, here("02_data_clean","state_district_reference.csv"), 
          row.names = FALSE)

