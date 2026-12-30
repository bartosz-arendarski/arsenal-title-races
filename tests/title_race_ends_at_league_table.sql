-- After the last game, the running total must equal the final table, points deductions included.
select
    final_table.season,
    final_table.team,
    final_table.points,
    race.points as race_points
from {{ ref('fct_league_table') }} as final_table
left join {{ ref('fct_title_race') }} as race
    on
        final_table.season = race.season
        and final_table.team = race.team
        and final_table.played = race.game_number
where race.points is null or race.points != final_table.points
