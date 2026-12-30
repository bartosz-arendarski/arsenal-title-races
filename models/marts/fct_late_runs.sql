-- Points won in the last ten games, next to those of the club's title rival.
with numbered as (

    select
        season,
        team,
        points,
        row_number() over (partition by season, team order by match_date desc, match_id desc) as games_from_end
    from {{ ref('int_team_matches') }}

),

late_points as (

    select
        season,
        team,
        cast(sum(points) as integer) as points_last_10
    from numbered
    where games_from_end <= 10
    group by season, team

),

final_table as (

    select
        league.team_season_id,
        league.season,
        league.team,
        league.position,
        late_points.points_last_10
    from {{ ref('fct_league_table') }} as league
    inner join late_points
        on league.season = late_points.season and league.team = late_points.team
    where league.is_season_complete

)

-- The rival is the best-placed other club: the champion, or the runner-up when the club won the title itself.
-- If exactly level clubs share that place, it is the one with more points in its last ten games.
select
    clubs.team_season_id,
    clubs.season,
    clubs.team,
    clubs.position,
    clubs.points_last_10,
    rivals.team as rival,
    rivals.points_last_10 as rival_points_last_10,
    clubs.points_last_10 - rivals.points_last_10 as points_swing
from final_table as clubs
inner join final_table as rivals
    on clubs.season = rivals.season and clubs.team != rivals.team
qualify
    row_number() over (
        partition by clubs.team_season_id
        order by rivals.position asc, rivals.points_last_10 desc, rivals.team asc
    ) = 1
