# Raw data

None of these files are in the repository. Download them and arrange them as follows:

```
01_data_raw/
├── TUS2019/
│   ├── LEVEL - 02 (Block 3).txt
│   ├── LEVEL - 03 (Block 4).txt
│   ├── LEVEL - 04 (Block 5).txt
│   └── LEVEL - 05 (Block 6).txt
├── leve5_parts_csv/            # (sic) folder name used in the code
│   ├── TUS106_L05_1.csv
│   ├── TUS106_L05_2.csv
│   └── TUS106_L05_3.csv
├── TUS2024/
│   ├── tus106HH.txt
│   └── tus106PER.txt
└── github API Covid19 dataset.xlsx
```

| Data | Source | Notes |
|---|---|---|
| **Time Use Survey 2019** (Jan–Dec 2019), Levels 02–05 | NSO, MoSPI. Download from <https://microdata.gov.in> | Tab-delimited text, no header row |
| **TUS 2019, Level 05 in CSV parts** | OpenCity (<https://opencity.in>), which provides the Level-05 diary file split into three CSVs | Used for slot start and end times (minutes spent reading) |
| **Time Use Survey 2024** (Jan–Dec 2024), household and person files | NSO, MoSPI. Download from <https://microdata.gov.in> | Tab-delimited text, no header row |
| **District-level COVID-19 data** | ⚠ To verify. The file name suggests it comes from the covid19india.org API on GitHub | Excel |

Only raw inputs belong here. Every cleaned or intermediate dataset is created by the scripts in `02_data_clean/`, and none are stored in git.

The scripts name columns by position, following the data layout published with each round. If you download a different export format, check the column order against the layout file.
