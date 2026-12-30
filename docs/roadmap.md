# Roadmap

Open items, in order. Each has a clear finish line.

1. **Refresh the current season.** Run `scripts/refresh_data.sh 2026-27`. Done when the build passes, any new club spelling is in the `team_names` seed, and the README still holds. Waiting on the source: on 30 December 2026 its file was identical to ours, with five games per club, and had not changed since 22 September.

2. **Open the report in Power BI Desktop.** Open `power_bi/title_races.pbip`, refresh, and check the measures against the reference values in `docs/power_bi.md`. Done when they match and a screenshot is in the README. Blocked here: Power BI Desktop needs Windows.

## Done

- Title race model, game by game.
- Exactly level clubs share a position in both tables.
- Test for the 2023-24 points deductions.
- Chart of the points gap, 2022-23 against 2025-26.
- SQL style checked in CI.
- Points deductions dated and applied from the right game.
- Last ten games compared with the title rival.
- Champions and runners-up checked against published tables.
- Star schema and Parquet export for Power BI.
- Source faults caught by tests, and a weekly check of the newest source file.
- Half-time leads compared across clubs, and the README opened with the findings.
- Tests checked with 21 deliberate mistakes in the models.
- Champions compared with runners-up on half-time leads.
- Power BI project as text, checked with Microsoft's library.
- Record of leaders after 28 games.
- One rival for every club, even when clubs finish level.
