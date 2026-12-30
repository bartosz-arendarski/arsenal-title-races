# Working on this project

Read `docs/decisions.md` for past choices and `docs/roadmap.md` for what comes next.

## How to work

- Work independently. When one option is clearly better, take it and carry on instead of asking.
- Add each decision to `docs/decisions.md`: what was decided, why, and what was turned down.
- Take the first open item in `docs/roadmap.md`. Update the file in the same pull request.
- If an item is blocked, write down why in the roadmap and move to the next one.
- Work on a branch and open a pull request. Merging to `main` is left to the owner. If a pull request is still open, start the next branch from it and say so in the new one.
- Everything here is public. Keep personal details out of files, commits and pull requests.

## Checks before each commit

```bash
sqlfluff lint models tests
dbt build --profiles-dir .
python scripts/draw_title_race_chart.py
```

- Every new test must be seen to fail on wrong data or old logic before it counts.
- Check each number in the README against the built tables before changing or keeping it.
- `sqlfluff fix models tests` repairs most style problems. Rebuild and check that the tables are unchanged afterwards.
- CI runs all three commands and also fails if `docs/title_race.svg` no longer matches the data.

## Style

- Plain, short sentences in docs and comments. Comments say why, not what.
- SQL: the rules are in `.sqlfluff`. Put the key first in each model.
