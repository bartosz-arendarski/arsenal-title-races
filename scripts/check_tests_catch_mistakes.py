"""Put known mistakes into the models one at a time, and check that the tests catch each one.

Works on a temporary copy, so the real files are never changed. Takes about a minute.
"""
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DBT = shutil.which("dbt", path=str(Path(sys.executable).parent)) or "dbt"

# What goes wrong, the file, the correct code and the mistake.
MISTAKES = (
    (
        "no points for a draw",
        "models/intermediate/int_team_matches.sql",
        "when goals_for = goals_against then 1",
        "when goals_for = goals_against then 0",
    ),
    (
        "half-time lead read from the final score",
        "models/intermediate/int_team_matches.sql",
        "when goals_for_ht > goals_against_ht then 'leading'",
        "when goals_for > goals_against then 'leading'",
    ),
    (
        "home and away swapped",
        "models/intermediate/int_team_matches.sql",
        "true as is_home",
        "false as is_home",
    ),
    (
        "club listed as its own opponent",
        "models/intermediate/int_team_matches.sql",
        "away_team as opponent",
        "home_team as opponent",
    ),
    (
        "matchday one too high",
        "models/staging/stg_matches.sql",
        "as integer) as matchday",
        "as integer) + 1 as matchday",
    ),
    (
        "missing half-time score left empty",
        "models/staging/stg_matches.sql",
        "= 0 then 0 else typed.home_goals_ht",
        "= 0 then null else typed.home_goals_ht",
    ),
    (
        "goals scored tie-break ignored",
        "models/marts/fct_league_table.sql",
        "order by points desc, goal_difference desc, goals_for desc",
        "order by points desc, goal_difference desc",
    ),
    (
        "goal difference tie-break ignored",
        "models/marts/fct_league_table.sql",
        "order by points desc, goal_difference desc, goals_for desc",
        "order by points desc, goals_for desc",
    ),
    (
        "points deductions ignored",
        "models/marts/fct_league_table.sql",
        "totals.points_won + coalesce(adjustments.points_adjustment, 0) as points",
        "totals.points_won as points",
    ),
    (
        "defeats counted as wins",
        "models/marts/fct_league_table.sql",
        "where points = 3) as won",
        "where points = 0) as won",
    ),
    (
        "half-time leads miscounted",
        "models/marts/fct_league_table.sql",
        "where half_time_state = 'leading') as matches_leading_ht",
        "where half_time_state = 'level') as matches_leading_ht",
    ),
    (
        "unfinished season marked finished",
        "models/marts/fct_league_table.sql",
        "= 38 as is_season_complete",
        "= 37 as is_season_complete",
    ),
    (
        "games numbered from the end",
        "models/marts/fct_title_race.sql",
        "order by match_date, match_id",
        "order by match_date desc, match_id",
    ),
    (
        "points gap has the wrong sign",
        "models/marts/fct_title_race.sql",
        "points - best_points end",
        "best_points - points end",
    ),
    (
        "gap measured to third place",
        "models/marts/fct_title_race.sql",
        "nth_value(points, 2)",
        "nth_value(points, 3)",
    ),
    (
        "goals conceded added, not subtracted",
        "models/marts/fct_title_race.sql",
        "sum(goals_for - goals_against)",
        "sum(goals_for + goals_against)",
    ),
    (
        "level rivals chosen by name only",
        "models/marts/fct_late_runs.sql",
        "rivals.points_last_10 desc, rivals.team asc",
        "rivals.team asc",
    ),
    (
        "late swing has the wrong sign",
        "models/marts/fct_late_runs.sql",
        "clubs.points_last_10 - rivals.points_last_10",
        "rivals.points_last_10 - clubs.points_last_10",
    ),
    (
        "rival given the club's own points",
        "models/marts/fct_late_runs.sql",
        "rivals.points_last_10 as rival_points_last_10",
        "clubs.points_last_10 as rival_points_last_10",
    ),
    (
        "season finished after one match",
        "models/marts/dim_season.sql",
        "bool_and(is_played)",
        "bool_or(is_played)",
    ),
    (
        "current leaders given a title",
        "models/marts/dim_team.sql",
        "position = 1 and is_season_complete",
        "position = 1",
    ),
    (
        "Sunday numbered 0",
        "models/marts/dim_date.sql",
        "isodow(",
        "dayofweek(",
    ),
)


def build(project):
    """Return whether the build ran, and the names of the tests and models that failed."""
    result = subprocess.run(
        [DBT, "--no-use-colors", "build", "--profiles-dir", "."], cwd=project, capture_output=True, text=True
    )
    failed = re.findall(r"(?:FAIL \d+|ERROR creating sql \w+ model) ([\w.:]+)", result.stdout)
    return "Done. PASS=" in result.stdout, failed


def main():
    missed = []
    with tempfile.TemporaryDirectory() as folder:
        project = Path(folder) / "project"
        shutil.copytree(
            ROOT, project, ignore=shutil.ignore_patterns(".git", ".venv", "target", "logs", "exports", "*.duckdb*")
        )
        ran, failed = build(project)
        if not ran or failed:
            raise SystemExit("The project must pass its own tests first.")
        for name, path, correct, mistake in MISTAKES:
            file = project / path
            original = file.read_text()
            if original.count(correct) != 1:
                raise SystemExit(f"{name}: update this entry, because {path} has changed.")
            file.write_text(original.replace(correct, mistake))
            ran, failed = build(project)
            file.write_text(original)
            if not ran:
                raise SystemExit(f"{name}: the build did not run.")
            print(f"{'caught' if failed else 'MISSED'}: {name}" + (f" ({failed[0]})" if failed else ""))
            if not failed:
                missed.append(name)
    print(f"{len(MISTAKES) - len(missed)} of {len(MISTAKES)} mistakes caught")
    return bool(missed)


if __name__ == "__main__":
    raise SystemExit(main())
