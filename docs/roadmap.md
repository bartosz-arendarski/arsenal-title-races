# Roadmap

Open items, in order. Each has a clear finish line.

1. **Weekly source check.** Build the project against the newest source file on a schedule, without changing the repo. Done when a manual run on GitHub passes and a format change would make it fail.
2. **Refresh the current season.** Run `scripts/refresh_data.sh 2026-27`. Done when the build passes, any new club spelling is in the `team_names` seed, and the README still holds. Waiting on the source: on 30 December 2026 its file was identical to ours, with five games per club.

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
