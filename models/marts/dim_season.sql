select
    season,
    cast(left(season, 4) as integer) as start_year,
    min(match_date) as first_match_date,
    max(match_date) as last_match_date,
    cast(count(*) filter (where is_played) as integer) as matches_played,
    bool_and(is_played) as is_season_complete
from {{ ref('stg_matches') }}
group by season
