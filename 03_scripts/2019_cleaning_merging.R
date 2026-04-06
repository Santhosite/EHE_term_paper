#setup

library(tidyverse)
library(here)

#importing level1 raw dataset:
block3 <- read_delim(file= here("01_data_raw","TUS2019","LEVEL - 02 (Block 3).txt"),
                     delim = "\t",
                     col_names = F,
                     col_types = cols(.default=col_character())
                     )
dim(block3)
str(block3)
names(block3)

#naming columns

names(block3) <- c(
  "sched_id",
  "fsu_no",
  "schedule",
  "year",
  "sector",
  "nss_region",
  "district",
  "stratum",
  "sub_stratum",
  "sub_round",
  "fod_region",
  "hhld_no",
  "level",

  "person_no",
  "rel_to_head",
  "gender",
  "age",
  "marital_status",
  "edu_level",
  "principal_status",
  "nic_2_digit",
  "nsc",
  "multiplier"
  
)

#creating person_id

block3 <- block3 %>% mutate(
  person_id = paste0(year,
                     fsu_no,
                     sector,
                     nss_region,
                     district,
                     stratum,
                     sub_stratum,
                     sub_round,
                     fod_region,
                     hhld_no,
                     person_no
  )
)

#creating hhid
block3 <- block3 %>% mutate(
  hhid = paste0(year,
                     fsu_no,
                     sector,
                     nss_region,
                     district,
                     stratum,
                     sub_stratum,
                     sub_round,
                     fod_region,
                     hhld_no
  )
)

# selecting columns:

block3 <- block3 %>% select(person_id,
                            hhid,
                            sector,
                            nss_region,
                            district,
                            gender,
                            age,
                            marital_status,
                            edu_level,
                            principal_status,
                            nic_2_digit,
                            
                            nsc,
                            multiplier
)

# checking duplicates in person_id

any(duplicated(block3$person_id))
any(duplicated(block3$hhid))

#uploading and cleaning block 4

block4 <- read_delim(file= here("01_data_raw","TUS2019","LEVEL - 03 (Block 4).txt"),
                    delim="\t",
                    col_names=F,
                    col_types=cols(.default = col_character())
                    ) 

names(block4) <- c(
  "sched_id",
  "fsu_no",
  "schedule",
  "year",
  "sector",
  "nss_region",
  "district",
  "stratum",
  "sub_stratum",
  "sub_round",
  "fod_region",
  "hhld_no",
  "level",
  
  "hh_size",
  "religion",
  "social_group",
  "land_possessed",
  "expend_purchase",
  "imputed_home_grown",
  "imputed_kind_gifts",
  "expend_durables",
  "mpce_usual",
  "energy_cooking",
  "energy_lighting",
  "washing_type",
  "sweeping_type",
  "dwelling_structure",
  "special_care_no_giver",
  
  "nsc",
  "multiplier"
  
)

dim(block4 )

#creating household unique id

block4 <- block4 %>% mutate(
  hhid = paste0(year,
                fsu_no,
                sector,
                nss_region,
                district,
                stratum,
                sub_stratum,
                sub_round,
                fod_region,
                hhld_no
  )
)

# checking uniqueness of household id (hhid)

length(unique(block4$hhid)) #it is unique; each row has different id

block4 <- block4 %>% select(
  hhid,
  sector,
  nss_region,
  district,
  hh_size,
  religion,
  social_group,
  land_possessed,
  expend_purchase,
  imputed_home_grown,
  imputed_kind_gifts,
  expend_durables,
  mpce_usual,
  energy_cooking,
  energy_lighting,
  washing_type,
  sweeping_type,
  dwelling_structure,
  special_care_no_giver,
  nsc,
  multiplier
  
)

#uploading block5 

block5 <- read_delim(file= here("01_data_raw","TUS2019","LEVEL - 04 (Block 5).txt"),
                     delim = "\t",
                     col_names = F,
                     col_types = cols(.default = col_character()))

dim(block5)

names(block5) <- c(
  "sched_id",
  "fsu_no",
  "schedule",
  "year",
  "sector",
  "nss_region",
  "district",
  "stratum",
  "sub_stratum",
  "sub_round",
  "fod_region",
  "hhld_no",
  "level",
  
  "person_no",
  "age",
  "informant_relationship",
  "day_week",
  "day_type",
  "response_code",
  
  "nsc",
  "mulltiplier"
  
)

colnames(block5)

#creating person_id

block5 <- block5 %>% mutate(
  person_id = paste0(
    year,
    fsu_no,
    sector,
    nss_region,
    district,
    stratum,
    sub_stratum,
    sub_round,
    fod_region,
    hhld_no,
    person_no
  )
)

#uniqueness of person_id

any(duplicated(block5$person_id))
length(unique(block5$person_id))
dim(block5)

#creating hhid

block5 <- block5 %>% mutate(
  hhid = paste0(
    year,
    fsu_no,
    sector,
    nss_region,
    district,
    stratum,
    sub_stratum,
    sub_round,
    fod_region,
    hhld_no
  )
)


#selecting columns

block5 <- block5 %>% select(
  person_id,
  hhid,
  sector,
  nss_region,
  district,
  age,
  day_week,
  day_type,
  nsc,
  mulltiplier
)

# uploading block6

block6 <- read_delim(file = here("01_data_raw","TUS2019","LEVEL - 05 (Block 6).txt"),
                     delim = '\t',
                     col_names = F,
                     col_types = cols(.default = col_character())
                     )

names(block6) <- c(
  "sched_id",
  "fsu_no",
  "schedule",
  "year",
  "sector",
  "nss_region",
  "district",
  "stratum",
  "sub_stratum",
  "sub_round",
  "fod_region",
  "hhld_no",
  "level",
  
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
  
  "nsc",
  "multiplier"
  
  
)

#creating unique person_id

block6 <- block6 %>% mutate(
  person_id = paste0(
    year,
    fsu_no,
    sector,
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

#uniqueness of id

length(unique(block6$person_id))
any(duplicated(block6$person_id)) #there are duplicates

#creating household id

block6 <- block6 %>% mutate(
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

#uniqueness of household id

length(unique(block6$hhid))
any(duplicated(block6$hhid))

#creating dummy variable
reading_summary <- block6 %>% group_by(person_id) %>% 
  summarise( 
    reads_any= if_else(any(activity_code_3digit ==841),1,0),
    
    reads_major= if_else(any(activity_code_3digit ==841 & is_major_activity ==1 ),1,0)
  )

names(reading_summary)

block6 <- block6 %>% select(
  person_id,
  hhid,
  nss_region,
  district,
  
  age,
  activity_serial,
  activity_code_3digit,
  payment_status,
  enterprise_type
)

# block3r <- left_join(block3, reading_summary, by= "person_id")
# block3r5 <- left_join(block3r, block5, by="person_id")

#merging 

B3_1 <-  block3 %>% select(person_id,
                           hhid,
                           gender,
                           marital_status,
                           edu_level,
                           principal_status,
                           nic_2_digit
                           )
B53 <- left_join(block5, B3_1, by="person_id")
names(B53)

#uniqueness
sort(as.numeric(unique(B53$age)))

B4_1 <- block4 %>% select(
  hhid,
  hh_size,
  religion,
  social_group,
  land_possessed,
  expend_purchase,
  imputed_home_grown,
  imputed_kind_gifts,
  expend_durables,
  mpce_usual,
  energy_cooking,
  energy_lighting,
  washing_type,
  sweeping_type,
  dwelling_structure,
  special_care_no_giver
  
)

B53 <- B53 %>% rename(hhid = hhid.x)
B534 <- left_join(B53, B4_1, by="hhid")
names(B534)

B5346 <- left_join(B534, reading_summary, by= "person_id")

final_19 <- B5346 %>% select(
  person_id,
  hhid,
  nss_region,
  district,
  sector,
  age,  reads_any, reads_major,
  day_week,
  day_type,
  gender, marital_status, edu_level, principal_status, nic_2_digit,
  hh_size, religion, social_group, land_possessed, expend_purchase, 
  expend_durables, imputed_home_grown, imputed_kind_gifts, mpce_usual,
  energy_cooking, energy_lighting, washing_type, sweeping_type, dwelling_structure, special_care_no_giver,
  nsc, mulltiplier
)

# saving the dataset
saveRDS(final_19,here("02_data_clean","final_19.rds"))
final_19 <-  readRDS(here("02_data_clean","final_19.rds"))


# removing the supplimentary datasets -------------------------------------

rm(list= c("B3_1", "B4_1","B53","B534","B5346",
              "block3","block4","block5","block6"))


