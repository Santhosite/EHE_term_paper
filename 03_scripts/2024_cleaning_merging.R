#Cleaning dataset:

#setting working directory:
getwd()


#uploading necessary packages:
library(tidyverse)
library(here)


#uploading the dataset
#uploading the household data
tus24HH <- read_delim(
  here("01_data_raw","TUS2024","tus106HH.txt"),
  delim= "\t",
  col_names=F,
  col_types=cols(.default = col_character())
)

names(tus24HH)
str(tus24HH)
head(tus24HH,1)

names(tus24HH) <- c( 
  "sch_id",
  "fsu_no",
  "schedule",
  "survey_year",
  "sector",
  "nss_region",
  "district",
  "stratum",
  "sub_stratum",
  "sub_round",
  "fod_sub_region",
  "hh_no",
  "informant_id",
  "response_code",
  "survey_code",
  "subst_reason",
  "hh_size",
  "religion",
  "social_group",
  "land_owned_code",
  "exp_purchase",
  "exp_homegrown",
  "exp_kind",
  "exp_365d_clothing",
  "exp_365d_durable",
  "total_monthly_exp",
  "energy_cooking",
  "energy_lighting",
  "washing_type",
  "sweeping_type",
  "dwelling_unit",
  "dwelling_structure",
  "special_care_needed",
  "caregiver_available",
  "canvass_time",
  "nsc",
  "multiplier"
)
dim(tus24HH)

#creating unique household id

data01 <- tus24HH %>% mutate( HHid= paste0(survey_year,
                                           fsu_no,  sector,
                  nss_region, district, stratum,
                                 sub_stratum, sub_round, 
                                 fod_sub_region, hh_no)
)

any(duplicated(data01$HHid)) #no duplicates in HHid

#calculation final weight
data01 <- data01 %>%  mutate(
  multiplier = as.numeric(multiplier),
  nsc = as.numeric(nsc),
  final_wight = multiplier/ ( nsc * 100)
           )

data01 <- data01 %>% select(
  HHid, #with out nss region which can be anyway taken from person level data
  hh_size,
  religion,
  social_group,
  land_owned_code,
  total_monthly_exp,
  energy_cooking,
  energy_lighting,
  washing_type,
  sweeping_type,
  dwelling_unit,
  dwelling_structure,
  special_care_needed,
  caregiver_available,
  final_weight = final_wight
)

rm("tus24HH")
#uploading the individual level dataset

per24 <- read_delim(here("01_data_raw","TUS2024","tus106PER.txt"),
                    delim = "\t",
                    col_names = FALSE,
                    col_types = cols(.default = col_character())
                    )
colnames(per24)  

names(per24) <- c(
  "sch_id",
  "fsu_no",
  "schedule",
  "survey_year",
  "sector",
  "nss_region",
  "district",
  "stratum",
  "sub_stratum",
  "sub_round",
  "fod_sub_region",
  "hh_no",
  "person_id",
  "rel_to_head",
  "gender",
  "age",
  "marital_status",
  "edu_level",
  "usual_activity_status",
  "nic_2digit",
  "person_id2",
  "age2",
  "informant_id",
  "informant_gender",
  "day_of_week",
  "day_type",
  "response_code",
  "person_id3",
  "age3",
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

data02 <- per24 %>% mutate(
  HHid = paste0(survey_year, #hhid
                fsu_no,  sector,
                nss_region, district, stratum,
                sub_stratum, sub_round, 
                fod_sub_region, hh_no),
#person id
   perid = paste0(survey_year,
                fsu_no,  sector,
                nss_region, district, stratum,
                sub_stratum, sub_round, 
                fod_sub_region, hh_no, person_id),

  multiplier = as.numeric(multiplier),
  nsc = as.numeric(nsc),
  final_mult = multiplier/ ( nsc * 100) #multiplier
)

#removing unnessary columns
data02 <- data02 %>% select(
  
  perid,
  HHid,
  sector,
  nss_region,
  district,
  gender,
  age,
  marital_status,
  edu_level,
  usual_activity_status,
  nic_2digit,
  day_of_week,
  day_type,
  activity_serial,
  time_start,
  time_end,
  is_multiple_activity,
  is_simultaneous,
  is_major_activity,
  activity_code_3digit,
  activity_location,
  payment_status,
  final_mult
)

rm("per24")

dim(data02)
dim(data01)

nrow(data02[data02$activity_code_3digit == 841,"activity_code_3digit"])


# filtering for reading for leisure ---------------------------------------

# data02 <- data02 %>% filter(  #collecting reading for leisure
#   activity_code_3digit == 841) 

any(duplicated(data02$perid)) #there are duplicates in perid

#creating dependent variables-----------------------------------------------

#converting hours into minutes
data02 <- data02 %>% separate(
  col=time_end, into = c("end_hr","end_min"), sep=":", remove=F
) %>% mutate( end_hr = as.numeric(end_hr),
              end_min = as.numeric(end_min),
  time_end_min = end_hr * 60 + end_min)

data02 <- data02 %>% separate(
  col= time_start, into =c("start_hr","start_min"),
  sep= ":", remove = F
) %>% mutate(
  start_hr = as.numeric(start_hr),
  start_min = as.numeric(start_min),
  time_start_min = start_hr * 60 + start_min
)

#calculating slot duration in minutes
data02 <- data02 %>% mutate( 
  slot_duration = time_end_min - time_start_min)

#dependent variable defined
reading_summary <- data02 %>% group_by(perid) %>% 
  summarise( 
    reads_any= if_else(any(activity_code_3digit ==841),1,0),
    
    reads_major= if_else(any(activity_code_3digit ==841 & is_major_activity ==1 ),1,0),
    
    reads_total = sum( slot_duration[activity_code_3digit ==841], na.rm = TRUE)
 )

dim(reading_summary)
colnames(reading_summary)
str(reading_summary)
nrow(reading_summary)
ncol(reading_summary)
head(reading_summary)

#merged the dependent variable with per wise data
data <- left_join(data02, reading_summary, by = "perid")

#selecting columns for master data creating "main" dataset

main <- data %>% group_by(perid) %>% select(
 perid, HHid, sector, nss_region, district, gender, age, marital_status, edu_level, usual_activity_status, nic_2digit, day_of_week, day_type, is_multiple_activity, is_major_activity, is_simultaneous, activity_code_3digit, payment_status, slot_duration,reads_any, reads_major, reads_total,  final_mult
)

names(main)
names(data01)

#merging the household characteristics: created master_data
master_data <- left_join(main, data01, by = "HHid")
str(master_data)
names(master_data)

#checking whether the multiplier in household data matches with person level data
sum(master_data$final_mult == master_data$final_weight)

#removing the extra multiplier column
master_data <- master_data %>% select(-final_mult)

#removing the missing values
sum(is.na(master_data))
dim(na.omit(master_data))
master_data <- master_data[]
colSums(is.na(master_data))
str(master_data[!complete.cases(master_data$caregiver_available),])

#removing the columns which has large missing values
master_data <- master_data %>% select(
  -nic_2digit, -is_simultaneous, -caregiver_available
)

#removed some surplus datasets
rm(list=c("data","data01","data02","reading_summary"))

names(master_data)

#each row is indeed a single person
master2 <- master_data[!duplicated(master_data$perid),]

# structuring master2 data and setting data type
#for fise

data_pro1 <- master2 %>% 
  mutate(
    perid=perid,
    
    #HHid=HHid,
    
    sector=factor(sector, levels =c("1","2"),
                  labels= c("Rural", "Urban")),
    
    nss_region=nss_region,
    
    district=district,
    
    gender=factor(gender, levels=c("1","2"),
                  labels=c("Male","Female")),
    
    age= as.numeric(age),
    
    marital_status=factor(marital_status, 
                          levels=c("1","2","3", "4"), 
                          labels= c("never_married" , 
                                    "currently_married" , 
                                    "widowed", "separated")),
    
    edu_level = factor(edu_level, 
                       levels=c('01','02',"03",'04','05',
                                '06','07','08','10','11','12'),
                       labels=c("not_literate", 
                                "literate_below_primary", 
                                "primary", "middle" , "secondary",
                                "higher_secondary", "diploma_secondary",
                                "diploma_higher_secondary", 
                                "diploma_graduation", "graduate", 
                                "post_graduate_and_above")
    ),
    .keep = "none"
  )


# for master variables from 10 till end
# mutate keeps the other columns from the piped dataset

data_pro2 <- master2 %>% ungroup() %>% 
  mutate(
    perid=perid,
    labor_status = fct_collapse(trimws(as.character(usual_activity_status)),
                                "Self_Employed" = c("11", "12", "21"),
                                "Regular_Wage_Salaried" = "31",
                                "Casual_Labor" = c("41", "51"),
                                "Unemployed" = "81",
                                "Student" = "91",
                                "Domestic_Duties" = c("92", "93"),
                                "Other_Inactive" = c("94", "95", "97")),
    
    
    
    is_weekend =fct_collapse(day_of_week,
                             'weekend'=c('6','7'),
                             "weekday"=c('1','2','3','4','5')),
    
    day_type = factor(day_type, levels=c('1','2'),
                      labels=c("Normal","other_day")),
    
    is_mult_activity= factor(is_multiple_activity, levels=c("1",'2'),
                             labels=c('Yes','No')) ,
    
    #slot_duration = as.numeric(slot_duration)
    
    
    reads_any= factor(reads_any, levels=c(0,1),
                      labels=c("No","Yes") ),
    
    reads_major =factor(reads_major, levels=c(0,1),
                        labels=c("No","Yes")),
    
    reads_total=as.numeric(reads_total),
    
    hh_size = as.numeric(hh_size),
    
    
    religion = fct_collapse(religion,
                            'hinduism' =c('1'),
                            'islam'=c('2'),
                            'christianity'=c('3'),
                            'buddhism'=c('6'),
                            "others"=c('4','5','9','7')),
    
    social_group=factor(social_group,levels=c('1','2','3','9'),
                        labels=c("ST","SC","OBC","Others")),
    
    land_class = fct_collapse(land_owned_code,
                              "Marginal (< 1 ha)" = c("1", "2", "3", "4"),
                              "Small (1.0 - 2.5 ha)" = "5",
                              "Semi-Medium (2.5 - 5.0 ha)" = "6",
                              "Medium (5.0 - 10.0 ha)" = c("7", "8"),
                              "Large (>= 10.0 ha)" = c("10", "11", "12")),
    
    monthly_exp = log(as.numeric(total_monthly_exp)),
    
    cooking_fuel_type = fct_collapse(energy_cooking,
          "Clean Fuel (LPG/Electric/Gas)" = c("02", "03", "08", "11"),
          "Biomass & Solid Fuel"          = c("01", "04", "06"),
          "Kerosene"                      = "05",
          "No Cooking/Others"             = c("12", "19")
    ),
    
    lighting_source = fct_collapse(energy_lighting,
                                   "Electricity"           = "1",
                                   "Kerosene & Other Oil"  = c("2", "3"),
                                   "Other/No Arrangement"  = c("4", "5", "6", "9")
    ),
    
    washing_method = fct_collapse(washing_type,
                                  "Time-Saving (Machine)" = "1",
                                  "Labor-Intensive (Manual)" = "2",
                                  "Outsourced (Paid Service)" = "3"
    ),
    
    sweeping_type=fct_collapse(sweeping_type,
                               "Time-Saving (Machine)" = "1",
                               "Labor-Intensive (Manual)" = "2",
                               "Outsourced (Paid Service)" = "3" ),
    
    dwelling_unit = factor(dwelling_unit,
                           levels=c('1','2','3','9'),
                           labels=c("owned",'hired','no_unit',"others")),
    
    dwelling_structure =factor(dwelling_structure, 
                               levels=c('1','2','3'), 
                               labels=c("kutch","semi_pucca","pucca")),
    
    special_care = factor(special_care_needed, 
                          levels=c('1','2'), 
                          labels=c("Yes","No")),
    
    final_weight = as.numeric(final_weight),
    .keep = "none" )
         

#uploadiing 17/03/2026
saveRDS(data_pro,"data_pro.rds")
saveRDS(data_pro1,"data_pro1.rds")
saveRDS(main,"main.rds")
saveRDS(master_data,"master_data.rds")
saveRDS(master2,"master2")
saveRDS(data_pro2, "data_pro2")

data_pro <- readRDS(here("01_data_raw","TUS2024","data_pro.rds"))

data_pro1 <- readRDS(here("01_data_raw","TUS2024","data_pro1.rds"))

main <- readRDS(here("01_data_raw","TUS2024","main.rds"))

master_data <- readRDS(here("01_data_raw","TUS2024","master_data.rds"))

master2 <- readRDS(here("01_data_raw","TUS2024","master2"))

data_pro2 <- readRDS(here("01_data_raw","TUS2024","data_pro2.rds"))

#merging data_pro1 and data_pro2

dim(data_pro1)
dim(data_pro2)
any(duplicated(data_pro1$perid))
any(duplicated(data_pro2$perid))

names(data_pro2)
str(data_pro2)

data_24 <- left_join(data_pro2, data_pro1, by="perid")
names(data_24)
str(data_24)


sum(is.na(data_24))
colSums(is.na(data_24))

data_24_copy <- data_24

# final TUS 2024 data -----------------------------------------------------

saveRDS(data_24,here("02_data_clean","final_24.rds"))

