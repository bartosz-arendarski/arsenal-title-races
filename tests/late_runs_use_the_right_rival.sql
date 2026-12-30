-- Champions are compared with the runners-up, and every other club with the champions.
select
    late_runs.season,
    late_runs.team,
    late_runs.rival,
    rivals.position as rival_position
from {{ ref('fct_late_runs') }} as late_runs
left join {{ ref('fct_league_table') }} as rivals
    on late_runs.season = rivals.season and late_runs.rival = rivals.team
where
    rivals.position is null
    or (late_runs.position = 1 and rivals.position != 2)
    or (late_runs.position > 1 and rivals.position != 1)
