# Where Arsenal's title challenges leaked points

Where were Arsenal's Premier League title races won and lost? This dbt and DuckDB project rebuilds the sixteen finished seasons from 2010-11 to 2025-26, plus the current 2026-27 season, from raw match results to find out.

![Line chart of Arsenal's points gap after each game. In 2022-23 the lead peaks at 8 points and ends 5 behind. In 2025-26 it falls to 0 after game 33 and ends 7 ahead.](docs/title_race.svg)

**What it found**

- **2022-23 was lost in the last ten games.** Arsenal led by five points after 28 games. Manchester City then took 25 points to Arsenal's 15. In sixteen seasons, twelve clubs have led by two points or more at that stage. Arsenal are the only one that didn't win the title.
- **2024-25 leaked away after half-time.** Arsenal dropped 17 points from half-time leads, the most of any club that season, and finished 10 behind Liverpool.
- **2025-26 was the mirror image.** Arsenal dropped only 2 and won the title. City dropped 18 and finished 7 behind.
- **The last two seasons are exceptions.** Over sixteen seasons, champions and runners-up dropped almost the same from half-time leads: 4.6 and 4.9 points a season.

**How it's built**

- Seven tested tables with fixed column names and types, in a star schema.
- A [Power BI project](docs/power_bi.md) stored as text (TMDL), with its model, measures and a report page. Microsoft's own library reads the model on every change. It hasn't been opened in Power BI Desktop yet.
- Checked against published final tables, and against simulated faults in the source data. The tests also caught all 21 mistakes put into the code on purpose.
- Every pull request is built and tested in GitHub Actions. [Each main choice is explained](docs/decisions.md), with what was turned down.

## The findings in detail

### Points dropped from half-time leads

| Season | Club | Finished | Points behind the champions | Points dropped from half-time leads |
|---|---|---|---|---|
| 2022-23 | Arsenal | 2nd | 5 | 6 |
| 2023-24 | Arsenal | 2nd | 2 | 0 |
| 2024-25 | Arsenal | 2nd | 10 | **17** |
| 2025-26 | Arsenal | **1st** | 0 | 2 |
| 2025-26 | Manchester City | 2nd | 7 | **18** |

Of the 320 club seasons finished so far, only Aston Villa's 2012-13 had more dropped points than City's 18. No champion has dropped more than 9.

Half-time leads don't usually separate the top two. The runners-up dropped more than the champions in only 7 of the 16 seasons. In 2024-25 and 2025-26 they dropped 12 and 16 points more, and those are the only two seasons where that difference was bigger than the final gap.

Holding leads isn't the whole story: in 2023-24 Arsenal dropped none and still finished second. These numbers show what happened, not why. Injuries, red cards and opponents are not in the data. They also don't prove that a club would have won the title by holding on, because later matches could have gone differently.

### The title race, game by game

Here every club is compared after the same number of games. "Top" means alone in first place, even if only on goal difference or goals scored. Sharing first place doesn't count.

| Season | Games Arsenal were top (of 38) | Biggest lead | Last game on top | Finished |
|---|---|---|---|---|
| 2013-14 | 18 | 5 points | 24 | 4th |
| 2015-16 | 4 | 2 points | 22 | 2nd |
| 2022-23 | **29** | 8 points | 31 | 2nd |
| 2023-24 | 7 | 2 points | 31 | 2nd |
| 2025-26 | 32 | 7 points | 38 | **1st** |

In the other completed seasons Arsenal were never top. The closest was 2020-21, when they shared first place with Leicester City after one game.

**Arsenal lost top spot to Manchester City late in both 2022-23 and 2025-26. The difference was the last ten games.** In 2022-23 they were top for 29 of the 38 games, more than any other club here that didn't win the title. They were five points ahead after 28 games and finished five behind. In 2025-26 City went top after game 33, level on points and goal difference but with more goals scored. Arsenal then won all five remaining games.

### How safe is a lead after 28 games?

The club on top after 28 games won the title in 12 of the 16 seasons. Leads of two points or more were safer still: 11 of those 12 clubs won it. The exception is Arsenal in 2022-23, who were five points ahead. The other three clubs that were caught led by one point or less.

Arsenal's 15 points from the last ten games of 2022-23 are also the fewest by any club that finished first or second.

Sixteen seasons is a small sample. This says how rare that finish was, not what the odds are for the next leader.

### The last ten games

This compares points won in the last ten games with those of the title rival: the champions, or the runners-up when Arsenal won.

| Season | Arsenal | Rival | Swing |
|---|---|---|---|
| 2013-14 | 20 | Manchester City, 23 | -3 |
| 2015-16 | 20 | Leicester City, 24 | -4 |
| 2022-23 | 15 | Manchester City, 25 | **-10** |
| 2023-24 | 25 | Manchester City, 28 | -3 |
| 2025-26 | 24 | Manchester City, 19 | **+5** |

In all four of these races that Arsenal lost, the champions took more points over the last ten games. In 2023-24 Arsenal took 25 of a possible 30 and it still wasn't enough. Ten games is a choice, and the numbers depend on it: over the last five games of 2015-16, Arsenal took more points than Leicester.

## How it works

```
JSON files -> stg_matches -> int_team_matches -> fct_league_table
                                              -> fct_title_race

fct_league_table, int_team_matches -> fct_late_runs

All of these -> star schema -> Parquet files for Power BI
```

- **`stg_matches`**: one row per fixture, with one spelling per club and one score format.
- **`int_team_matches`**: two rows per match, one from each club's side.
- **`fct_league_table`**: one row per club per season.
- **`fct_title_race`**: one row per club, season and game played, with running points, position and the gap to first place (or to second, for the leader).
- **`fct_late_runs`**: one row per club and finished season, with points from the last ten games next to the title rival's.
- **`fct_team_matches`**: one row per club per match, for reports.
- **`dim_season`, `dim_team`, `dim_date`**: the tables that reports filter by.

[docs/power_bi.md](docs/power_bi.md) explains the Power BI project in `power_bi/`: the star schema, the relationships and the measures. Column names and types are fixed by dbt contracts, so a change that would break a report fails the build.

`fct_title_race` lines clubs up by games played, not by date. On a given date one club may have played more games than another, which can make a lead look bigger than it is. The cost is that "after game 31" can fall on different dates for different clubs, so this is not the table as published on any one day.

In `fct_league_table` and `fct_title_race`, clubs level on points, goal difference and goals scored share a position.

## Problems in the source data

- **Two score formats.** Some seasons write a score as an object, others as a bare list. A unit test covers both.
- **Missing half-time scores.** 413 matches have none, and every one of them ended 0-0. Half-time must then have been 0-0 too, so the model fills it in.
- **56 spellings for 42 clubs.** A seed maps them, and a test fails if a new spelling appears.
- **Points deductions.** Everton and Nottingham Forest lost points in 2023-24. Results alone give the wrong table, so a seed holds each decision with its date and a link to the Premier League's statement. In `fct_title_race` a decision counts from the club's first game on or after that date: Everton lost 10 points, got 4 back on appeal, then lost 2 more.

One test compares Arsenal's calculated position and points with the official table for fifteen seasons. A second compares the champions and runners-up of all sixteen finished seasons, with their points, with published tables. Another checks that each club's running total in `fct_title_race` ends on its points in `fct_league_table`. Two more fail if exactly level clubs are given different positions, one for each table. The points deductions are checked against the final totals of both clubs, and a unit test checks that they start at the right game. The last ten games are checked against `fct_title_race`, and the three tables of results above, the comparison of champions with runners-up, and the record of leaders after 28 games, are checked against the data.

More tests guard against changes in the source: every score in the files must be read and possible, and every season must have all 380 fixtures. Each Monday, GitHub Actions also builds the project against the newest source file, without changing the repo.

## Run it

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
dbt build --profiles-dir .
python scripts/draw_title_race_chart.py  # redraws the chart
python scripts/export_for_power_bi.py    # writes Parquet files to exports/
sqlfluff lint models tests               # checks SQL style
python scripts/check_tests_catch_mistakes.py  # breaks a copy of the models on purpose, about a minute
```

Every pull request runs the same build and tests in GitHub Actions, and checks the SQL style and that the chart still matches the data.

## Data

Match results come from [openfootball/football.json](https://github.com/openfootball/football.json), which is in the public domain (CC0). This project was built with AI assistance.
