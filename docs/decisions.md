# Decisions

What was decided, why, and what was turned down. Newest at the bottom.

## 1. Compare clubs by games played, not by date

- **Decision:** `fct_title_race` ranks clubs after the same number of games.
- **Why:** on a given date one club may have played more games than another, which can make a lead look bigger than it is.
- **Turned down:** the table on each date. It matches what was published at the time, but mixes clubs with different numbers of games played.
- **Cost:** "after game 31" can fall on different dates for different clubs.

## 2. Leave points deductions out of the title race

**Replaced by decision 12.**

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

## 6. Test the deductions with hand-typed totals

- **Decision:** `points_deductions_applied` expects Everton on 40 points and Nottingham Forest on 32 in 2023-24.
- **Why:** the expected values don't come from the seed, so the test catches a wrong or missing deduction. It failed in both cases when tried.
- **Turned down:** checking that `points` equals `points_won` plus the seed value. That repeats the model's own sum, so a wrong seed would still pass.

## 7. Draw the chart as an SVG with a small script

- **Decision:** `scripts/draw_title_race_chart.py` writes the SVG using only Python and DuckDB.
- **Why:** it adds no dependency, stays sharp at any size on GitHub, and gives the same file every time, so CI can check that it matches the data.
- **Turned down:** a plotting library, which is a large dependency for one chart. An interactive page was also turned down, because a README can't show one.
- **Scope:** two seasons only, because they are the ones the main finding compares.

## 8. Keep the working rules and roadmap in the repo

- **Decision:** `CLAUDE.md` holds the working rules and `docs/roadmap.md` the next steps.
- **Why:** work can continue from any computer or session without earlier conversations.
- **Turned down:** notes kept outside the repo, which can be lost or go out of date.

## 9. Leave merging to the owner

**Replaced by decision 13.**

- **Decision:** changes are proposed in pull requests and not merged automatically.
- **Why:** `main` is the public version of the project. An open pull request doesn't stop the next item, because work can be stacked on it.
- **Turned down:** merging as soon as CI passes. It is faster, but no person would have seen the change first.

## 10. Check SQL style with SQLFluff

- **Decision:** CI runs `sqlfluff lint` on `models` and `tests` before the build. The version is pinned in `requirements.txt`.
- **Why:** style problems are caught by a tool, not by a reviewer. Pinning means a new release can't break the build by surprise.
- **Turned down:** fixing style automatically in CI, because it would change code nobody has looked at. The dbt templater was also turned down: it has to compile the whole project, and the simpler Jinja one reads every file here.
- **Rules changed:** column order is off, because the key comes first in each model even when it is calculated. `position` is allowed as a column name, because it is the clearest one.
- **Check:** the first run found problems in eight files. After the fixes, all four models had exactly the same rows and columns as before.
- **Limit:** SQL written inside YAML files, such as in unit tests, is not checked.

## 11. Move the season refresh down the roadmap

- **Decision:** the refresh now comes after dating the points deductions.
- **Why:** the source file was identical to ours on 30 December 2026, so a refresh would change nothing yet.
- **Turned down:** switching to another source for newer results. Two sources would need their club names and formats kept in step.

## 12. Apply each points decision from its date

- **Decision:** the seed has one row per decision, with its date and the Premier League's statement. `fct_title_race` counts it from the club's first game on or after that date.
- **Why:** the league's statements say each sanction took effect immediately, so the date is known and no guess is needed. The table then shows what clubs knew at the time.
- **Turned down:** applying the final total from the first game. It would hide that Everton lost 10 points, got 4 back and then lost 2 more.
- **Effect:** only Everton and Nottingham Forest have different points, from game 13 and game 30 of 2023-24. Final tables, Arsenal's rows and the top of the table are unchanged.
- **Side effect:** a club can now have several rows in the seed, so `fct_league_table` adds them up before joining. Without that, Everton appeared three times and four tests failed.
- **Check:** a unit test covers the timing. It failed when decisions were made to count one game late.

## 13. Merge once CI passes

- **Decision:** pull requests written under the rules in `CLAUDE.md` are merged when their CI build passes.
- **Why:** the owner chose this so work can continue without waiting for them.
- **Turned down:** leaving each merge to the owner, as in decision 9.

## 14. Compare the last ten games with the title rival

- **Decision:** `fct_late_runs` counts each club's points from its last ten games, next to the champion's, or the runner-up's when the club won the title.
- **Why:** the README's claim about late form needed the rival's points too. Over the last five games of 2022-23 Arsenal took 9 points and Manchester City 10, so five games didn't show where the title was lost. Over ten, it was 15 against 25.
- **Turned down:** a five-game window, for that reason. Fifteen games is close to half a season, so it isn't really a late run. Comparing with the average club was also turned down, because a title is lost to one rival.
- **Limit:** the window changes the numbers, and the README says so. Points deductions are not included, because this measures results.
- **Check:** the totals match `fct_title_race` for every club without a deduction. The tests failed with a nine-game window and with the wrong rival.

## 15. Check the top two against published tables

- **Decision:** the `known_top_two` seed holds each finished season's champion, runner-up and points, copied from Wikipedia's final tables. A test compares them with `fct_league_table`.
- **Why:** until now only Arsenal's rows were checked against anything outside the project. The title race depends just as much on the club Arsenal were chasing.
- **Turned down:** copying all 20 clubs for every season. The top two are what the analysis uses, and 320 hand-copied rows would bring their own mistakes. Loading a second match results source was also turned down for now, because it needs its own club name mapping.
- **Check:** it failed with one point changed and with a season removed. It also fails when a newly finished season has not been added.

## 16. Offer the data as a star schema

- **Decision:** three dimensions (`dim_season`, `dim_team`, `dim_date`) sit around the fact tables. dbt tests every link between them.
- **Why:** Power BI works best when filters flow from small dimension tables to fact tables. A missing club or date would otherwise show up as a blank row in a report.
- **Turned down:** one wide table. Season points would repeat on every match row, so adding them up would give wrong totals. Number keys were also turned down: names are already unique here, and are easier to check.

## 17. Export Parquet files

- **Decision:** a script writes one Parquet file per table and reads each back to check it.
- **Why:** Power BI reads Parquet directly, and the files carry their column types. CSV files don't, so dates and numbers could be read differently on another computer.
- **Turned down:** connecting Power BI to DuckDB, which needs an extra driver on each computer. Keeping the files in Git was also turned down, because they can be rebuilt at any time.

## 18. Fix column names and types with contracts

- **Decision:** every mart has an enforced dbt contract.
- **Why:** DuckDB's `sum()` returns `HUGEINT`, which Parquet can't store as a whole number. Totals are now cast to integers, and the contract fails the build if one is missed.
- **Turned down:** converting types in the export script. The tables and the files would then have different types.

## 19. Put the rule for "top" in the model

- **Decision:** `fct_title_race` has an `is_outright_leader` column, and a test checks the README's table against it.
- **Why:** decision 4 existed only in the README. Anyone counting `position = 1` would have included joint leaders without knowing.
- **Turned down:** explaining the rule in the Power BI guide only. Each report would then have to repeat the logic.

## 20. Fail when the source changes shape

- **Decision:** two tests compare the source files with the staging model. Every score must be read, and every season must have 380 fixtures.
- **Why:** five source faults were simulated, and three passed unnoticed: a score written as text, a renamed score field and a missing match. An unreadable score looked the same as a match not played yet.
- **Turned down:** reading more score formats in advance. A format nobody has seen can only be guessed at, and a failed build is safer than a wrong guess.
- **Check:** all five simulated faults now fail the build.

## 21. Check the source weekly without changing the repo

- **Decision:** a GitHub Actions job builds against the newest file every Monday and on request. It has read-only access.
- **Why:** a change at the source is found within a week, not in the middle of a refresh.
- **Turned down:** committing new data automatically. The README's text would not follow the numbers, and new results should be read before they are published. A daily run was also turned down, because the source changes much less often.
- **Limit:** it checks the newest season already in `data/raw`, so a new season's file must be added by hand once. GitHub also turns off scheduled jobs in a repo with no activity for 60 days.

## 22. Act on an outside review

- **Decision:** Codex, a second AI tool, reviewed the project without seeing the reasoning behind it. Both of its findings were real and are fixed.
- **Finding 1:** the `Final Points` measure added points from the filtered dates to a whole season's deduction. It now reads final points from the league table.
- **Finding 2:** only the home side's half-time score was checked for gaps. A half-time score with one side missing passed every test. Both sides are now checked.
- **Added:** a test for scores that can't happen, such as more goals at half-time than at full time.
- **Turned down:** relying on the project's own tests alone. They only cover mistakes someone thought of.

## 23. Open the README with the findings

- **Decision:** the README starts with the chart, three findings and how the project is built. Details follow.
- **Why:** most readers decide quickly whether to go on, and the answers used to come after the method.
- **Added:** Manchester City's 2025-26 season, because it is the clearest contrast with Arsenal's 2024-25. A test checks the typed half-time table.
- **Turned down:** claiming that dropped points cost a club the title. The project can count them, but can't know how later matches would have gone.

## 24. Test the tests with deliberate mistakes

- **Decision:** `scripts/check_tests_catch_mistakes.py` puts known mistakes (21 at first, 22 now) into a copy of the models, one at a time, and checks that a test catches each one.
- **Why:** a passing build shows that the tests pass, not that they would notice a mistake. The first run caught only 13 of 21. It missed swapped home and away sides, defeats counted as wins and a broken goal difference tie-break.
- **Added:** two unit tests and three data tests. All 21 mistakes are now caught.
- **Turned down:** running it on every pull request. It takes about a minute and matters only when a model changes, so it is run by hand.
- **Limit:** it covers the mistakes listed, not every possible one.

## 25. Say when a finding is unusual

- **Decision:** the README compares champions with runners-up over all sixteen seasons, next to the 2024-25 and 2025-26 findings.
- **Why:** two striking seasons could suggest that half-time leads decide titles. Over sixteen seasons they don't: the averages are 4.6 and 4.9 points.
- **Turned down:** showing only the two striking seasons. The numbers would be right and the impression wrong.

## 26. Keep the Power BI report in the repo as text

- **Decision:** `power_bi/` is a Power BI project. The model is TMDL and the report is JSON.
- **Why:** a `.pbix` file is binary, so a pull request can't show what changed. Text can be reviewed and tested like the SQL.
- **Checked:** Microsoft's library reads the model in GitHub Actions. A script then compares it with the tables, the guide and Microsoft's report schemas. With 15 deliberate faults in the project, the checks caught 14. The last one, a listed table without a file, now has its own check.
- **Limit:** nothing here runs DAX, so the measures and the look of the page are unproven until someone opens the project in Power BI Desktop. The README says so.
- **Turned down:** installing Power BI Desktop on a GitHub machine. It means accepting Microsoft's licence terms for someone else, and it is heavy for one check.
- **Turned down:** an unofficial DAX engine. If it disagreed with Power BI, it would be hard to say which was wrong.

## 27. Explicit measures only

- **Decision:** no number column adds itself up in a report. Every total is a named measure.
- **Why:** `fct_title_race` holds running totals, so dragging in `points` would add the same points many times. The model turns that off instead of relying on people to remember.

## 28. Compare Arsenal's 2022-23 finish with every other leader

- **Decision:** the README says how often the club on top after 28 games won the title, and how often a lead of two points or more was enough.
- **Why:** "lost a five-point lead" means little without knowing how often that happens. Of twelve clubs with a lead of two or more, only Arsenal were caught.
- **Why 28 games:** it is where the last ten games start, and the project already used that split.
- **Turned down:** counting only leads of five or more. That is Arsenal's own lead, so the limit would have been picked to fit the story. Two gives the same answer with more clubs.
- **Turned down:** a model of the chance of winning. Sixteen seasons are too few to support one.

## 29. One rival for every club, even when clubs are level

- **Decision:** in `fct_late_runs` the rival is the best-placed other club. If exactly level clubs share that place, it is the one with more points in its last ten games.
- **Why:** the old rule looked for position 2 or 1. Level clubs share a position, so a champion could have had no rival, or two. A review by a second AI tool found it. No finished season has this problem, and no row changed.
- **Turned down:** leaving it, because it has never happened. The league table allows level clubs, so every table that reads it must too.

## 30. Pin the packages that the project uses directly

- **Decision:** `requirements.txt` also fixes the versions of `dbt-core`, `duckdb` and the schema checker.
- **Why:** they came in through other packages, so a new release could have changed the build without any change here.
- **Turned down:** pinning every package. The other sixty or so are not used directly, and the list would need constant updates.
