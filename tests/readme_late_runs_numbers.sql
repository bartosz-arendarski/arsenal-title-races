-- The README's last ten games table is typed by hand, so this fails if the data stops matching it.
with readme as (

    select *
    from (
        values
            ('2013-14', 20, 'Manchester City', 23, -3),
            ('2015-16', 20, 'Leicester City', 24, -4),
            ('2022-23', 15, 'Manchester City', 25, -10),
            ('2023-24', 25, 'Manchester City', 28, -3),
            ('2025-26', 24, 'Manchester City', 19, 5)
    ) as typed (season, points_last_10, rival, rival_points_last_10, points_swing)

)

select readme.season
from readme
left join {{ ref('fct_late_runs') }} as late_runs
    on readme.season = late_runs.season and late_runs.team = 'Arsenal'
where
    readme.points_last_10 is distinct from late_runs.points_last_10
    or readme.rival is distinct from late_runs.rival
    or readme.rival_points_last_10 is distinct from late_runs.rival_points_last_10
    or readme.points_swing is distinct from late_runs.points_swing
