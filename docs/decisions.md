# Decisions

What was decided, why, and what was turned down. Newest at the bottom.

## 1. Compare clubs by games played, not by date

- **Decision:** `fct_title_race` ranks clubs after the same number of games.
- **Why:** on a given date one club may have played more games than another, which can make a lead look bigger than it is.
- **Turned down:** the table on each date. It matches what was published at the time, but mixes clubs with different numbers of games played.
- **Cost:** "after game 31" can fall on different dates for different clubs.

## 2. Leave points deductions out of the title race

- **Decision:** deductions count in `fct_league_table` but not in `fct_title_race`.
- **Why:** the seed has no dates for them, so there is no known game to apply them to.
- **Turned down:** applying them from the first or last game. Either would be a guess, and would show positions that never existed.

## 3. Exactly level clubs share a position in the title race

- **Decision:** use `rank()` over points, goal difference and goals scored.
- **Why:** `row_number()` has to put level clubs in some order, and that order could change between builds. A tie is a real result, so the model should show it.
- **Turned down:** adding a tie-breaker such as club name. Builds would be stable, but the order would mean nothing. `dense_rank()` was also turned down: after two joint leaders the next club is 3rd, not 2nd.
- **Check:** `title_race_level_clubs_share_position` failed on the old logic with 171 groups of level clubs, and passes now.

## 4. "Top" means alone in first place

- **Decision:** the README counts only games where Arsenal were alone in first place, even if only on goal difference or goals scored.
- **Why:** one shared game isn't a title challenge. The rule only affects 2020-21, when Arsenal shared first place after one game.
- **Turned down:** counting joint first, which would add a 2020-21 row with one game.
- **Watch out:** `position = 1` in the model includes joint leaders.

## 5. Exactly level clubs share a position in the league table too

- **Decision:** `fct_league_table` also uses `rank()`.
- **Why:** no season has an exact tie today, but one could appear as the current season is updated. Both tables should follow the same rule.
- **Turned down:** leaving `row_number()` until a tie appears. The positions could then change between builds without any test failing.
- **Check:** because the real data has no tie, a unit test uses three made-up clubs, two of them level. It failed on the old logic and passes now.
- **Limit:** any further tie-breakers in the league's own rules are not modelled.
