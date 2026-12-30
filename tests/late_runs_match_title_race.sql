-- The last ten games must equal the title race total after game 38 minus the total after game 28.
-- Clubs with points deductions are left out, because the title race includes them and this model does not.
with race as (

    select
        season,
        team,
        max(points) filter (where game_number = 38) - max(points) filter (where game_number = 28) as points_last_10
    from {{ ref('fct_title_race') }}
    group by season, team

)

select
    league.season,
    league.team,
    race.points_last_10 as expected_points,
    late_runs.points_last_10
from {{ ref('fct_league_table') }} as league
inner join race
    on league.season = race.season and league.team = race.team
left join {{ ref('fct_late_runs') }} as late_runs
    on league.season = late_runs.season and league.team = late_runs.team
where
    league.is_season_complete
    and league.points_adjustment = 0
    and (late_runs.points_last_10 is null or late_runs.points_last_10 != race.points_last_10)
