-- Clubs level on points, goal difference and goals scored must share a position.
select
    season,
    game_number,
    points,
    goal_difference,
    goals_for,
    string_agg(team, ', ' order by team) as level_clubs
from {{ ref('fct_title_race') }}
group by season, game_number, points, goal_difference, goals_for
having count(distinct position) > 1
