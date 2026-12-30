-- Goals can't be negative, and a club can't have more goals at half-time than at full time.
select
    match_id,
    home_goals,
    away_goals,
    home_goals_ht,
    away_goals_ht
from {{ ref('stg_matches') }}
where
    is_played
    and (
        least(home_goals, away_goals, home_goals_ht, away_goals_ht) < 0
        or home_goals_ht > home_goals
        or away_goals_ht > away_goals
    )
