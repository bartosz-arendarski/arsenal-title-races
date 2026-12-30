-- The README's half-time table is typed by hand, so this fails if the data stops matching it.
with readme as (

    select *
    from (
        values
            ('2022-23', 'Arsenal', 2, 5, 6),
            ('2023-24', 'Arsenal', 2, 2, 0),
            ('2024-25', 'Arsenal', 2, 10, 17),
            ('2025-26', 'Arsenal', 1, 0, 2),
            ('2025-26', 'Manchester City', 2, 7, 18)
    ) as typed (season, team, position, points_behind_leader, points_dropped_from_ht_lead)

)

select
    readme.season,
    readme.team
from readme
left join {{ ref('fct_league_table') }} as league
    on readme.season = league.season and readme.team = league.team
where
    readme.position is distinct from league.position
    or readme.points_behind_leader is distinct from league.points_behind_leader
    or readme.points_dropped_from_ht_lead is distinct from league.points_dropped_from_ht_lead
