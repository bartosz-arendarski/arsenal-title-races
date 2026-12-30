-- docs/power_bi.md lists the values that the Power BI measures must show. This works each one out in SQL.
with matches as (

    select
        season,
        team,
        sum(points) as points_won,
        sum(points_dropped_from_ht_lead) as points_dropped
    from {{ ref('fct_team_matches') }}
    group by season, team

),

on_top as (

    select
        season,
        team,
        count(*) as games_on_top,
        max(points_gap) as biggest_lead
    from {{ ref('fct_title_race') }}
    where is_outright_leader
    group by season, team

),

actual as (

    select
        matches.season,
        matches.team,
        matches.points_won,
        league.points_adjustment as points_deducted,
        league.points as final_points,
        matches.points_dropped,
        on_top.games_on_top,
        on_top.biggest_lead,
        late_runs.points_swing as late_swing
    from matches
    inner join {{ ref('fct_league_table') }} as league
        on matches.season = league.season and matches.team = league.team
    left join on_top
        on matches.season = on_top.season and matches.team = on_top.team
    left join {{ ref('fct_late_runs') }} as late_runs
        on matches.season = late_runs.season and matches.team = late_runs.team

),

guide as (

    select *
    from (
        values
            ('2022-23', 'Arsenal', 84, 0, 84, 6, 29, 8, -10),
            ('2023-24', 'Arsenal', 89, 0, 89, 0, 7, 2, -3),
            ('2024-25', 'Arsenal', 74, 0, 74, 17, null, null, 2),
            ('2025-26', 'Arsenal', 85, 0, 85, 2, 32, 7, 5),
            ('2023-24', 'Everton', 48, -8, 40, 5, null, null, -11),
            ('2023-24', 'Nottingham Forest', 36, -4, 32, 5, null, null, -16)
    ) as typed (
        season, team, points_won, points_deducted, final_points,
        points_dropped, games_on_top, biggest_lead, late_swing
    )

)

select
    guide.season,
    guide.team
from guide
left join actual
    on guide.season = actual.season and guide.team = actual.team
where
    guide.points_won is distinct from actual.points_won
    or guide.points_deducted is distinct from actual.points_deducted
    or guide.final_points is distinct from actual.final_points
    or guide.points_dropped is distinct from actual.points_dropped
    or guide.games_on_top is distinct from actual.games_on_top
    or guide.biggest_lead is distinct from actual.biggest_lead
    or guide.late_swing is distinct from actual.late_swing
