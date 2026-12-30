# Roadmap

Open items, in order. Each has a clear finish line.

1. **Refresh the current season.** Run `scripts/refresh_data.sh 2026-27`. Done when the build passes, any new club spelling is in the `team_names` seed, and the README still holds.
2. **Lint the SQL in CI.** Add a pinned SQLFluff with the DuckDB dialect. Done when CI fails on badly formatted SQL and the current models pass.
3. **Date the points deductions.** Find the official date of each 2023-24 deduction, with a source link for each, and add it to the seed. Done when `fct_title_race` can apply them from the right game, and decision 2 is updated. Blocked if no reliable source gives the dates.

## Done

- Title race model, game by game.
- Exactly level clubs share a position in both tables.
- Test for the 2023-24 points deductions.
- Chart of the points gap, 2022-23 against 2025-26.
