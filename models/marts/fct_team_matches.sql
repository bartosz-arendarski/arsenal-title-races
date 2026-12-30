select
    match_id || '|' || team as team_match_id,
    match_id,
    season,
    match_date,
    matchday,
    team,
    opponent,
    is_home,
    goals_for,
    goals_against,
    goals_for_ht,
    goals_against_ht,
    half_time_state,
    points,
    case when half_time_state = 'leading' then 3 - points else 0 end as points_dropped_from_ht_lead
from {{ ref('int_team_matches') }}
