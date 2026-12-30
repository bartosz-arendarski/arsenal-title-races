# Using the data in Power BI

`python scripts/export_for_power_bi.py` writes seven Parquet files to `exports/`. It reads each file back and stops if a column, type or value has changed.

The measures below have not been run in Power BI Desktop, which needs Windows. Check them against the reference values at the end.

## Star schema

```mermaid
erDiagram
    dim_season ||--o{ fct_team_matches : season
    dim_team ||--o{ fct_team_matches : team
    dim_date ||--o{ fct_team_matches : match_date
    dim_season ||--o{ fct_title_race : season
    dim_team ||--o{ fct_title_race : team
    dim_date ||--o{ fct_title_race : match_date
    dim_season ||--o{ fct_league_table : season
    dim_team ||--o{ fct_league_table : team
    dim_season ||--o{ fct_late_runs : season
    dim_team ||--o{ fct_late_runs : team
```

| Table | One row per |
|---|---|
| `dim_season` | season |
| `dim_team` | club |
| `dim_date` | day |
| `fct_team_matches` | club and match |
| `fct_title_race` | club, season and game played |
| `fct_league_table` | club and season |
| `fct_late_runs` | club and finished season |

## Set it up

1. Load the seven files with **Get data > Parquet**.
2. Create the ten relationships in the diagram. Each is one-to-many, with a single filter direction from the dimension to the fact table. `dim_date` joins on `calendar_date`.
3. Mark `dim_date` as the date table, using `calendar_date`.
4. Sort `month_name` by `month_number`, `weekday_name` by `weekday_number`, and `season` by `start_year`.
5. Hide `season`, `team` and `match_date` in the fact tables, so reports filter through the dimensions.

Don't relate fact tables to each other. They have different levels of detail, so totals would be counted more than once. The dimensions connect them.

## Measures

```dax
Points Won = SUM ( fct_team_matches[points] )

Points Deducted = SUM ( fct_league_table[points_adjustment] )

Final Points = SUM ( fct_league_table[points] )

Points Dropped From Half-Time Leads =
SUM ( fct_team_matches[points_dropped_from_ht_lead] )

Games On Top =
CALCULATE ( COUNTROWS ( fct_title_race ), fct_title_race[is_outright_leader] = TRUE () )

Biggest Lead =
CALCULATE ( MAX ( fct_title_race[points_gap] ), fct_title_race[is_outright_leader] = TRUE () )

Late Swing = SUM ( fct_late_runs[points_swing] )
```

`fct_title_race[points]` is a running total. Never add it up across games.

`Points Won`, `Points Dropped From Half-Time Leads`, `Games On Top` and `Biggest Lead` follow a date filter. `Points Deducted`, `Final Points` and `Late Swing` cover a whole season and ignore it, so show those by season and club only.

## Reference values

Arsenal, by season:

| Season | Points Won | Points Dropped From Half-Time Leads | Games On Top | Biggest Lead | Late Swing |
|---|---|---|---|---|---|
| 2022-23 | 84 | 6 | 29 | 8 | -10 |
| 2023-24 | 89 | 0 | 7 | 2 | -3 |
| 2024-25 | 74 | 17 | blank | blank | 2 |
| 2025-26 | 85 | 2 | 32 | 7 | 5 |

Points deductions in 2023-24:

| Club | Points Won | Points Deducted | Final Points |
|---|---|---|---|
| Everton | 48 | -8 | 40 |
| Nottingham Forest | 36 | -4 | 32 |
