# Working on this project

Read `docs/decisions.md` for past choices and `docs/roadmap.md` for what comes next.

## How to work

- Work independently. When one option is clearly better, take it and carry on instead of asking.
- Add each decision to `docs/decisions.md`: what was decided, why, and what was turned down.
- Take the first open item in `docs/roadmap.md`. Update the file in the same pull request.
- When the roadmap has nothing left to do, work out what would make the project stronger, add it with a clear finish line, and carry on.
- If an item is blocked, write down why in the roadmap and move to the next one.
- Work on a branch and open a pull request. Merge your own pull request with a merge commit once its CI build passes. Leave it open if CI fails and you can't fix it, or if someone has asked for changes.
- Everything here is public. Keep personal details out of files, commits and pull requests.

## Checks before each commit

```bash
sqlfluff lint models tests
dbt build --profiles-dir .
python scripts/draw_title_race_chart.py
python scripts/export_for_power_bi.py
```

- If a seed's columns change, run `dbt build --full-refresh --profiles-dir .` once on an existing database.
- Every new test must be seen to fail on wrong data or old logic before it counts.
- After changing a model, run `python scripts/check_tests_catch_mistakes.py`. When you add logic to a model, add a mistake for it there.
- Check each number in the README against the built tables before changing or keeping it.
- Change `power_bi/` and `docs/power_bi.md` together with the tables. GitHub Actions compares all three in `power_bi.yml`. The first half of that check needs PowerShell and Microsoft's library, so it doesn't run on every computer.
- `sqlfluff fix models tests` repairs most style problems. Rebuild and check that the tables are unchanged afterwards.
- CI runs all four commands and also fails if `docs/title_race.svg` no longer matches the data.

## Style

- Plain, short sentences in docs and comments. Comments say why, not what.
- SQL: the rules are in `.sqlfluff`. Put the key first in each model.
