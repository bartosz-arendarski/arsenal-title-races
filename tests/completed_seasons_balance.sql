-- In a finished season: 20 clubs, wins equal defeats, and goals scored equal goals conceded.
select season
from {{ ref('fct_league_table') }}
where is_season_complete
group by season
having count(*) != 20 or sum(won) != sum(lost) or sum(goal_difference) != 0
