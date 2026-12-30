# Roadmap

Open items, in order. Each has a clear finish line.

1. **Refresh the current season.** Run `scripts/refresh_data.sh 2026-27`. Done when the build passes, any new club spelling is in the `team_names` seed, and the README still holds. Waiting on the source: on 30 December 2026 its file was identical to ours, with five games per club.
2. **Compare the five late runs.** For each season in the README's title race table, count the points Arsenal took from the last ten games against those of the eventual champions, or of the runners-up when Arsenal won. Done when a tested model holds the numbers and the README states what they show.

## Done

- Title race model, game by game.
- Exactly level clubs share a position in both tables.
- Test for the 2023-24 points deductions.
- Chart of the points gap, 2022-23 against 2025-26.
- SQL style checked in CI.
- Points deductions dated and applied from the right game.
