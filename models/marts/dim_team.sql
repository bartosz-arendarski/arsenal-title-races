select
    team,
    min(season) as first_season,
    max(season) as last_season,
    cast(count(*) as integer) as seasons_played,
    cast(count(*) filter (where position = 1 and is_season_complete) as integer) as titles
from {{ ref('fct_league_table') }}
group by team
