# Effects of COVID-19 on Reading for Leisure in India: Time Use Survey 2019 and 2024

**Type:** Term paper, Economics of Health and Education (EHE), M.A. Economics, Delhi School of Economics
**Author:** Santhosh
**Language:** R
**Status:** Data preparation. The cleaned 2019 and 2024 datasets are built, but the analysis has not been written yet.

## Overview

This project asks whether reading for leisure in India changed between before and after COVID-19. It compares the two rounds of the national **Time Use Survey (TUS)**, January–December 2019 and January–December 2024. In each round, every respondent aged 6 and above reports a 24-hour activity diary in 30-minute slots. Reading for leisure is activity code **841**.

For each respondent, the code builds three outcomes:

| Outcome | Definition |
|---|---|
| `reads_any` | 1 if any diary slot includes reading for leisure |
| `reads_major` | 1 if reading for leisure was the *major* activity in at least one slot |
| `reads_total` | Total minutes in slots that include reading for leisure |

It then attaches demographic, socio-economic and household variables, coded the same way in both years so the two rounds can be pooled. A separate script starts preparing district-level COVID-19 data, so that COVID exposure can later be linked to TUS districts.

## Data availability

The raw data **is not in this repository**. See [`01_data_raw/README.md`](01_data_raw/README.md) for the sources (MoSPI microdata portal and OpenCity) and the folder layout the scripts expect.

## Pipeline

| Order | Script | Input | Output (`02_data_clean/`) |
|---|---|---|---|
| 1 | `01_tus2019_import_merge.R` | TUS 2019 Levels 02–05 | `tus19_merged.rds` |
| 2 | `02_tus2019_add_reading_time.R` | OpenCity Level-05 CSVs + step 1 | `tus19_with_reading_time.rds` |
| 3 | `04_tus2024_clean_merge.R` | TUS 2024 HH and PER files | **`final_24.rds`** |
| 4 | `03_tus2019_structure.R` | step 2 + `final_24.rds` | **`final_19.rds`** |
| 5 | `05_covid_district_reference.R` | COVID-19 Excel file | `state_district_reference.csv` |

`03_tus2019_structure.R` runs *after* the 2024 script because it compares the 2019 column names with `final_24.rds`. `00_master.R` runs everything in the right order.

### Variables in `final_19.rds` and `final_24.rds`

| Group | Variables |
|---|---|
| IDs and geography | `person_id` (called `perid` in `final_24.rds`), `district_id`, `district`, `nss_region`, `sector` (Rural/Urban) |
| Outcomes | `reads_any`, `reads_major`, `reads_total` |
| Demographics | `gender`, `age`, `marital_status`, `edu_level`, `labor_status` (usual principal activity, grouped) |
| Socio-economic | `hh_size`, `religion`, `social_group`, `monthly_exp` (**log** monthly consumer expenditure), `land_class` |
| Household environment | `cooking_fuel_type`, `lighting_source`, `washing_method`, `sweeping_type`, `dwelling_unit`, `special_care` |
| Diary day | `day_type` (normal / other), `is_weekend` |
| Weight | `final_weight` = multiplier / (nsc × 100) |

## Computational requirements

- **R** 4.x
- **Packages:** here, tidyverse, readxl, rmarkdown. Run `00_install_packages.R` to install them.
- **Memory:** the diary files have one row per person × activity slot and are large. 8 GB of RAM or more is recommended.

## Folder structure

```
.
├── 00_master.R
├── 00_install_packages.R
├── EHE_term_paper.Rproj
├── 01_data_raw/          # raw data (not in git), see README inside
├── 02_data_clean/        # cleaned datasets are written here (not in git)
├── 03_scripts/
│   ├── 01_tus2019_import_merge.R
│   ├── 02_tus2019_add_reading_time.R
│   ├── 03_tus2019_structure.R
│   ├── 04_tus2024_clean_merge.R
│   ├── 05_covid_district_reference.R
│   └── exploratory/      # first look at the 2024 household file (Rmd + HTML)
└── 04_output/            # for tables and figures once the analysis is added
```

## Instructions to replicators

1. Put the raw data in `01_data_raw/` as described in its README.
2. Open `EHE_term_paper.Rproj` in RStudio.
3. Run `source("00_master.R")`.

## Changes made for reproducibility

- Scripts were renamed and numbered in run order. Their original names were `2019_cleaning_merging.R`, `l5_opencity_data.R`, `Giving column names and structuring TUS2019.R`, `2024_cleaning_merging.R` and `Covid19_data_cleaning.R`.
- Previously, three scripts each read and overwrote `final_19.rds`, so running any of them twice broke the pipeline. Each step now writes its own file.
- In the 2024 script, a save-and-reload step was removed. It saved an object that did not exist (`data_pro`) to the project root and reloaded files from `01_data_raw/TUS2024/`.
- `02_tus2019_add_reading_time.R` now joins only `reads_total`. It previously also needed an object (`reading_summary`) that existed only in memory from another script.
- `library(readxl)` was added to the COVID script, and all paths now use `here()`.
- **Data files removed from the repository.** Earlier versions committed about 140 MB of intermediate TUS 2024 files to the project root: `main.rds`, `master_data.rds`, `master2`, `data_pro1.rds` and `data_pro2`. They were derived from MoSPI microdata and are no longer used. Running `04_tus2024_clean_merge.R` rebuilds the equivalent objects in memory, and the cleaned result is saved as `02_data_clean/final_24.rds`. The old files are still in the git history.

## Points to verify (marked ⚠ in the code)

1. **reads_total for 2019 (likely a real problem):** the person ID built from the OpenCity file includes `state`, while the ID from the MoSPI files does not. In a test with dummy data laid out like the real files, every `reads_total` value came out missing. Check the share of NAs that the script prints. If it is close to 1, build both IDs the same way.
2. **2019 `dwelling_unit`** is built from the dwelling-structure question. Check it against the 2019 layout.
3. **Education codes:** the same 11 labels are applied to codes 01–08 and 10–12 in both years. Check them against each round's code list.
4. **Source of the COVID-19 file.**

