-- Each season, finished or not, has 380 fixtures: 20 clubs that each play 19 home and 19 away matches.
with club_fixtures as (

    select
        season,
        home_team as team,
        1 as home,
        0 as away
    from {{ ref('stg_matches') }}
    union all
    select
        season,
        away_team as team,
        0 as home,
        1 as away
    from {{ ref('stg_matches') }}

),

per_club as (

    select
        season,
        team,
        sum(home) as home_matches,
        sum(away) as away_matches
    from club_fixtures
    group by season, team

)

select season
from per_club
group by season
having
    count(*) != 20
    or min(least(home_matches, away_matches)) != 19
    or max(greatest(home_matches, away_matches)) != 19
