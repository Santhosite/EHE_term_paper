
# setup -------------------------------------------------------------------

library(tidyverse)
library(here)


# upload level 5 data -------------------------------------------------------------

part1 <- read_csv("01_data_raw/leve5_parts_csv/TUS106_L05_1.csv", 
                  col_types = cols(.default = col_character()), 
                  na = "NA")

part2 <- read_csv("01_data_raw/leve5_parts_csv/TUS106_L05_2.csv", 
                  col_types = cols(.default = col_character()), 
                  na = "NA")

part3 <- read_csv("01_data_raw/leve5_parts_csv/TUS106_L05_3.csv", 
                  col_types = cols(.default = col_character()), 
                  na = "NA")

# row binding -----------------------------------------------------------------

part12 <- rbind(part1, part2, part3)
lev5 <- part12
rm("part12")


# changing column names ---------------------------------------------------

names(lev5) <- c(
  "sched_id",
  "fsu_no",
  "schedule",
  "year",
  "sector",
  "state",
  "nss_region",
  "district",
  "stratum",
  "sub_stratum",
  "sub_round",
  "fod_region",
  "hhld_no",
  "level",
  "fill",
  "person_serial_no",
  "age",
  "activity_serial",
  "time_start",
  "time_end",
  "is_multiple_activity",
  "is_simultaneous",
  "is_major_activity",
  "activity_code_3digit",
  "activity_location",
  "payment_status",
  "enterprise_type",
  "blank",
  "nsc",
  "multiplier"
)


# person id creation ------------------------------------------------------

lev5 <- lev5 %>% mutate(
  person_id = paste0(
    year,
    fsu_no,
    sector,
    state, #since the opencity as split the nss region to statewise
    nss_region,
    district,
    stratum,
    sub_stratum,
    sub_round,
    fod_region,
    hhld_no,
    person_serial_no
  )
)

length(unique(lev5$person_id))
any(duplicated(lev5$person_id)) #there are duplicates

# household id creation ---------------------------------------------------

lev5 <- lev5 %>% mutate(
  hhid = paste0( year,
                 fsu_no,
                 sector,
                 nss_region,
                 district,
                 stratum,
                 sub_stratum,
                 sub_round,
                 fod_region,
                 hhld_no)
)

length(unique(lev5$hhid))
any(duplicated(lev5$hhid))


# Dependent variable creation ---------------------------------------------

#converting hours into minutes
lev5 <- lev5 %>% separate(
  col=time_end, into = c("end_hr","end_min"), sep=":", remove=F
) %>% mutate( end_hr = as.numeric(end_hr),
              end_min = as.numeric(end_min),
              time_end_min = end_hr * 60 + end_min)

lev5 <- lev5 %>% separate(
  col= time_start, into =c("start_hr","start_min"),
  sep= ":", remove = F
) %>% mutate(
  start_hr = as.numeric(start_hr),
  start_min = as.numeric(start_min),
  time_start_min = start_hr * 60 + start_min
)

#calculating slot duration in minutes
lev5 <- lev5 %>% mutate( 
  slot_duration = time_end_min - time_start_min)

read_lev <- lev5 %>% group_by(person_id) %>% 
  summarise( 
    reads_any= if_else(any(activity_code_3digit == 841),1,0),
    reads_major= if_else(
      any(activity_code_3digit == 841 & is_major_activity ==1 ),1,0),
    
    reads_total = sum( slot_duration[activity_code_3digit ==841], 
                       na.rm = TRUE)
  )

dim(read_lev)
colnames(read_lev)
str(read_lev)
nrow(read_lev)
ncol(read_lev)
head(read_lev)

length(unique(read_lev$person_id))
any(duplicated(read_lev$person_id))


# merging -----------------------------------------------------------------


read <- left_join(read_lev, reading_summary, by = "person_id")
read_data <- data.frame(read)

head(read_data)

read_merge <- merge(read_lev, reading_summary, by = "person_id")

final_19 <- left_join(final_19, read, by="person_id")


# creating state column  --------------------------------------------------


# saving dataset ----------------------------------------------------------
saveRDS(final_19,here("02_data_clean","final_19.rds"))

final_19 <-  readRDS(here("02_data_clean","final_19.rds"))
