-- Fails if a finished season has a different champion, runner-up or points total from the published table,
-- or if a finished season is missing from the known_top_two seed.
with expected as (

    select
        season,
        1 as position,
        champion as team,
        champion_points as points
    from {{ ref('known_top_two') }}
    union all
    select
        season,
        2 as position,
        runner_up as team,
        runner_up_points as points
    from {{ ref('known_top_two') }}

),

ours as (

    select
        season,
        position,
        team,
        points
    from {{ ref('fct_league_table') }}
    where is_season_complete and position <= 2

)

select
    coalesce(expected.season, ours.season) as season,
    coalesce(expected.position, ours.position) as position,
    expected.team as published_team,
    expected.points as published_points,
    ours.team as our_team,
    ours.points as our_points
from expected
full outer join ours
    on expected.season = ours.season and expected.position = ours.position
where
    expected.team is distinct from ours.team
    or expected.points is distinct from ours.points
