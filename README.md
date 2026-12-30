# Where Arsenal's title challenges leaked points

A small dbt + DuckDB project that rebuilds sixteen Premier League seasons (2010-11 to 2025-26, plus the current one) from raw match results, and asks how often Arsenal let a half-time lead slip.

## What it shows

| Season | Arsenal finished | Points behind the champions | Points dropped from half-time leads |
|---|---|---|---|
| 2022-23 | 2nd | 5 | 6 |
| 2023-24 | 2nd | 2 | 0 |
| 2024-25 | 2nd | 10 | **17**, the most of any club |
| 2025-26 | **1st** | 0 | 2, joint fewest of any club |

In 2024-25 Arsenal dropped more points from winning positions at half-time than the ten that separated them from Liverpool. In 2023-24 they dropped none and still finished second, so holding leads isn't the whole story. This shows what happened, not why: injuries, red cards and opponents are not in the data.

## How it works

```
JSON files -> stg_matches -> int_team_matches -> fct_league_table
```

- **`stg_matches`**: one row per fixture, with one spelling per club and one score format.
- **`int_team_matches`**: two rows per match, one from each club's side.
- **`fct_league_table`**: one row per club per season.

## Problems in the source data

- **Two score formats.** Some seasons write a score as an object, others as a bare list. A unit test covers both.
- **Missing half-time scores.** 413 matches have none, and every one of them ended 0-0. Half-time must then have been 0-0 too, so the model fills it in.
- **56 spellings for 42 clubs.** A seed maps them, and a test fails if a new spelling appears.
- **Points deductions.** Everton and Nottingham Forest lost points in 2023-24. Results alone give the wrong table, so a seed holds the deductions.

One test compares Arsenal's calculated position and points with the official table for fifteen seasons.

## Run it

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
dbt build --profiles-dir .
```

Every pull request runs the same build and tests in GitHub Actions.

## Data

Match results come from [openfootball/football.json](https://github.com/openfootball/football.json), which is in the public domain (CC0). This project was built with AI assistance.
