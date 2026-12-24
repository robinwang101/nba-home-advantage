# Data

The raw files come from [Basketball Reference](https://www.basketball-reference.com/leagues/)
and are not included here. To run the code, download them as CSV and save them as:

```
data/raw/Team Stats/<Team name>/CSVs/<season> <Team name> GL.csv
data/raw/Attendance/CSVs/<Month>.csv
```

- **Team Stats:** one regular-season game log per team per season, for example
  `data/raw/Team Stats/Utah Jazz/CSVs/15-16 Utah Jazz GL.csv`.
- **Attendance:** the 2020-21 schedule, one file per month (December to July).

`R/01_prepare_data.R` turns these into `data/games.csv`.
