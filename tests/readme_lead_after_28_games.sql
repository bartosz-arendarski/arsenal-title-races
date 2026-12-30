-- The README says how often the club on top after 28 games won the title. This fails if those numbers change,
-- which is expected once when a new season finishes.
with leaders as (

    select
        race.season,
        race.team,
        race.points_gap,
        league.position as final_position
    from {{ ref('fct_title_race') }} as race
    inner join {{ ref('fct_league_table') }} as league
        on race.season = league.season and race.team = league.team
    where race.game_number = 28 and race.is_outright_leader and league.is_season_complete

),

summary as (

    select
        count(*) as leaders,
        count(*) filter (where final_position = 1) as champions,
        count(*) filter (where points_gap >= 2) as clear_leaders,
        string_agg(season || ' ' || team, ', ') filter (
            where points_gap >= 2 and final_position > 1
        ) as clear_leaders_caught
    from leaders

),

fewest as (

    select
        string_agg(season || ' ' || team, ', ') as clubs,
        min(points_last_10) as points_last_10
    from {{ ref('fct_late_runs') }}
    where position <= 2
    group by points_last_10
    order by points_last_10
    limit 1

)

select summary.*
from summary
cross join fewest
where
    summary.leaders != 16
    or summary.champions != 12
    or summary.clear_leaders != 12
    or summary.clear_leaders_caught is distinct from '2022-23 Arsenal'
    or fewest.clubs is distinct from '2022-23 Arsenal'
    or fewest.points_last_10 != 15
