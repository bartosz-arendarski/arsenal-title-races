-- The README's title race table is typed by hand, so this fails if the data stops matching it.
with readme as (

    select *
    from (
        values
            ('2013-14', 18, 5, 24),
            ('2015-16', 4, 2, 22),
            ('2022-23', 29, 8, 31),
            ('2023-24', 7, 2, 31),
            ('2025-26', 32, 7, 38)
    ) as typed (season, games_on_top, biggest_lead, last_game_on_top)

),

ours as (

    select
        race.season,
        count(*) as games_on_top,
        max(race.points_gap) as biggest_lead,
        max(race.game_number) as last_game_on_top
    from {{ ref('fct_title_race') }} as race
    inner join {{ ref('dim_season') }} as seasons
        on race.season = seasons.season
    where race.team = 'Arsenal' and race.is_outright_leader and seasons.is_season_complete
    group by race.season

)

select
    coalesce(readme.season, ours.season) as season,
    readme.games_on_top as readme_games_on_top,
    ours.games_on_top
from readme
full outer join ours
    on readme.season = ours.season
where
    readme.games_on_top is distinct from ours.games_on_top
    or readme.biggest_lead is distinct from ours.biggest_lead
    or readme.last_game_on_top is distinct from ours.last_game_on_top
