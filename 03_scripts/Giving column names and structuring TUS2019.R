
# setup-------------------------------------------------------------------------

library(tidyverse)
library(here)


# loading dataset ---------------------------------------------------------

final_19 <- readRDS(here("02_data_clean","final_19.rds"))
final_24 <- readRDS(here("02_data_clean","final_24.rds"))

names(final_19)
names(final_24)

colSums(is.na(final_19))


# TUS 2024 some modifications ---------------------------------------------

final_24 <- final_24 %>% rename( person_id= perid)
names(final_24)

final_24 <- final_24 %>% mutate(
  district_id = paste0(nss_region, district)
)

final_24 <- final_24 %>% select(
  # Identifiers & Outcomes
  person_id, reads_any, reads_major, reads_total,
  # Demographics
  gender, age, marital_status, edu_level, labor_status,
  # Socio-Economic
  hh_size, religion, social_group, monthly_exp, land_class,
  # Housing/Infrastructure
  cooking_fuel_type, lighting_source, washing_method, 
  dwelling_unit, -dwelling_structure, sweeping_type, special_care,
  # Survey Info
  day_type, is_weekend, -is_mult_activity, 
  sector, district_id, nss_region, district, final_weight
  )


# TUS 2019 some modifications ---------------------------------------------

dum <- final_19 %>% mutate(
  person_id = person_id,
  
  nss_region = nss_region,
  
  district = district,
  
  district_id = paste0(nss_region, district),
  
  sector=factor(sector, levels =c("1","2"),
                labels= c("Rural", "Urban")),
  
  age= as.numeric(age),
  
  reads_any = reads_any,
  
  reads_major = reads_major,
  
  reads_total = as.numeric(reads_total),
  
  is_weekend = fct_collapse(day_week,
                           'weekend'=c('6','7'),
                           "weekday"=c('1','2','3','4','5')),
  
  day_type = factor(day_type, levels=c('1','2'),
                    labels=c("Normal","other_day")),
  
  gender = factor(gender, levels=c("1","2"),
                labels=c("Male","Female")),
  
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
                              "post_graduate_and_above")),
  
  labor_status = fct_collapse(trimws(as.character(principal_status)),
                              "Self_Employed" = c("11", "12", "21"),
                              "Regular_Wage_Salaried" = "31",
                              "Casual_Labor" = c("41", "51"),
                              "Unemployed" = "81",
                              "Student" = "91",
                              "Domestic_Duties" = c("92", "93"),
                              "Other_Inactive" = c("94", "95", "97")),
  
  hh_size = as.numeric(hh_size),
  
  religion = fct_collapse(religion,
                          'hinduism' =c('1'),
                          'islam'=c('2'),
                          'christianity'=c('3'),
                          'buddhism'=c('6'),
                          "others"=c('4','5','9','7')),
  
  social_group=factor(social_group,levels=c('1','2','3','9'),
                      labels=c("ST","SC","OBC","Others")),
  
  land_class = fct_collapse(land_possessed,
                            "No land" = "99",
                            "Marginal (< 1 ha)" = c("01", "02", "03", "04"),
                            "Small (1.0 - 2.5 ha)" = "05",
                            "Semi-Medium (2.5 - 5.0 ha)" = "06",
                            "Medium (5.0 - 10.0 ha)" = c("07", "08"),
                            "Large (>= 10.0 ha)" = c("10", "11", "12")), 
  
  monthly_exp = log(as.numeric(mpce_usual)),
  
  cooking_fuel_type = fct_collapse(energy_cooking,
          "Clean Fuel (LPG/Electric/Gas)" = c("02", "03", "08", "11"),
          "Biomass & Solid Fuel"          = c("01", "04", "06"),
           "Kerosene"                      = "05",
           "No Cooking/Others"             = c("12", "19")),
  
  lighting_source = fct_collapse(energy_lighting,
              "Electricity"           = "1",
              "Kerosene & Other Oil"  = c("2", "3"),
               "Other/No Arrangement"  = c("4", "5", "6", "9")),
  
  washing_method = fct_collapse(washing_type,
                                "Time-Saving (Machine)" = "1",
                                "Labor-Intensive (Manual)" = "2",
                                "Outsourced (Paid Service)" = "3" ),
  
  sweeping_type=fct_collapse(sweeping_type,
                             "Time-Saving (Machine)" = "1",
                             "Labor-Intensive (Manual)" = "2",
                             "Outsourced (Paid Service)" = "3" ),
  
  dwelling_unit = factor(dwelling_structure,levels=c('1','2','3','9'),
                         labels=c("owned",'hired','no_unit',"others")),
  
  special_care = factor(special_care_no_giver, 
                        levels=c('1','2'), 
                        labels=c("Yes","No")),
  
  nsc = as.numeric(nsc),
  
  multiplier = as.numeric(mulltiplier),
  
  final_weight = multiplier/ ( nsc * 100), #multiplier
  
  .keep = "none" )


# checking the mutation tus19 ---------------------------------------------

names(dum)
names(final_24)

setdiff(names(dum), names(final_24))
setdiff(names(final_24), names(dum))

# reordering columns tus19 ------------------------------------------------

dum <- dum %>%
  select(
    # Identifiers & Geography
    person_id, district_id, district, nss_region, sector,
    # Outcomes
    reads_any, reads_major, reads_total,
    # Demographics
    gender, age, marital_status, edu_level, labor_status,
    # Socio-Economic
    hh_size, religion, social_group, monthly_exp, land_class,
    # Household Environment
    cooking_fuel_type, lighting_source, washing_method, 
    dwelling_unit, sweeping_type, special_care,
    # Technical Survey Info
    day_type, is_weekend, -nsc, final_weight, -multiplier
  )

final_19 <- dum
saveRDS(final_19, here("02_data_clean","final_19.rds"))

colSums(is.na(final_19))
dim(na.omit(dum))

