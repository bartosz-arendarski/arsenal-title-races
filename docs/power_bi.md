# Using the data in Power BI

`python scripts/export_for_power_bi.py` writes seven Parquet files to `exports/`. It reads each file back and stops if a column, type or value has changed.

`power_bi/` holds the report as a Power BI project: the model, the measures and one page, all as text files (TMDL and JSON) that show up clearly in a pull request.

**It has not been opened in Power BI Desktop yet**, which needs Windows. GitHub Actions checks what it can without it:

- Microsoft's own library can read the model.
- Tables, columns, types and relationships match the data.
- Every report file follows Microsoft's published schema and uses fields that exist.
- The measures match the ones on this page.

It can't run the measures. Check them against the reference values at the end.

## Open it

1. Run `python scripts/export_for_power_bi.py`.
2. Open `power_bi/title_races.pbip` in Power BI Desktop.
3. Under **Transform data > Edit parameters**, set `ExportFolder` to the full path of your `exports` folder.
4. Refresh.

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

## How the model is set up

- Ten relationships, as in the diagram. Each is one-to-many and filters from the dimension to the fact table.
- `dim_date` is marked as the date table, and Power BI's automatic date tables are off.
- `month_name` sorts by `month_number`, `weekday_name` by `weekday_number` and `season` by `start_year`.
- `season`, `team` and `match_date` are hidden in the fact tables, so reports filter through the dimensions.
- Number columns are never added up on their own. Reports use the measures.

Don't relate fact tables to each other. They have different levels of detail, so totals would be counted more than once. The dimensions connect them: `dim_season` and `dim_team` filter all four fact tables, and `dim_date` filters only the two with match dates.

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

Points Gap =
IF ( HASONEVALUE ( fct_title_race[team_game_id] ), MAX ( fct_title_race[points_gap] ) )

Late Swing = SUM ( fct_late_runs[points_swing] )
```

`fct_title_race[points]` is a running total. Never add it up across games. `Points Gap` is blank unless one club, season and game is in view, because a gap can't be added up either. The report page always has exactly one club selected.

`Points Won`, `Points Dropped From Half-Time Leads`, `Games On Top` and `Biggest Lead` follow a date filter. `Points Deducted`, `Final Points` and `Late Swing` cover a whole season and ignore it, so show those by season and club only.

## Reference values

| Club | Season | Points Won | Points Deducted | Final Points | Points Dropped From Half-Time Leads | Games On Top | Biggest Lead | Late Swing |
|---|---|---|---|---|---|---|---|---|
| Arsenal | 2022-23 | 84 | 0 | 84 | 6 | 29 | 8 | -10 |
| Arsenal | 2023-24 | 89 | 0 | 89 | 0 | 7 | 2 | -3 |
| Arsenal | 2024-25 | 74 | 0 | 74 | 17 | blank | blank | 2 |
| Arsenal | 2025-26 | 85 | 0 | 85 | 2 | 32 | 7 | 5 |
| Everton | 2023-24 | 48 | -8 | 40 | 5 | blank | blank | -11 |
| Nottingham Forest | 2023-24 | 36 | -4 | 32 | 5 | blank | blank | -16 |

These come from the built tables, and a test fails if they change.
