getwd()
setwd("D:/SEM 4/Health/Term Paper related/Time Use Survey 2024/TUS2024/TUS2024")

library(tidyverse)

#uploading the dataset
tus_24 <- read_delim(
  file = "tus106HH.txt",
  delim= "\t",
  col_names=F
)

names(tus_24) <- c(
  "Schedule ID"
,  "FSU Serial No."
 , "Schedule"
,  "survey year"
 , "Sector"
,"NSS-Region"
,  "District"
,  "Stratum"
,  "Sub-Stratum"
,  "Sub-Round"
,  "FOD Sub-Region"
,  "Sample hhld. No."
,  "Informant Sl.No."
,  "Response Code"
,  "Survey Code"
,  "Reason for substitution of original household"
, "Household size"
,  "religion"
,  "Social group" 
,  "Land possessed as on date of survey(code)"
,  "usual consumer expenditure in a month for household purposes out of purchase (A)"
,  "imputed value of usual consumption in a month from home grown stock (B)"
,  "imputed value of usual consumption in a month from wages in kind, free collection, gifts, etc (C)"
, "expenditure on purchase of items like clothing, footwear etc. during last 365 days (D)"
,  "expenditure on purchase of household durable during last 365 days (E)"
,  "usual monthly consumer expenditure E: [A+B+C+(D+E)/12]"
,  "Primary source of energey for cooking"
,  "Primary source of energey for lighting"
,  "Type of washing of clothes"
,  "Type of sweeping of floor"
,  "Dwelling unit"
,  "Type of structure of the dwelling unit"
,  "Is there any member in the household aged 5 years and above who needs special care"
,  "Is there any care giver available among the household members for caring the person(s)"
, "Time to canvass(minutes)"
,  "NSC"
,  'MULT'
  
)
str(tus_24)
head(tus_24,1)
tus_24[1,]
names(tus_24)
