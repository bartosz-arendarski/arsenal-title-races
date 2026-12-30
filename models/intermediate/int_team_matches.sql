with played as (

    select * from {{ ref('stg_matches') }}
    where is_played

),

both_sides as (

    select
        match_id,
        season,
        match_date,
        matchday,
        true as is_home,
        home_team as team,
        away_team as opponent,
        home_goals as goals_for,
        away_goals as goals_against,
        home_goals_ht as goals_for_ht,
        away_goals_ht as goals_against_ht
    from played

    union all

    select
        match_id,
        season,
        match_date,
        matchday,
        false as is_home,
        away_team as team,
        home_team as opponent,
        away_goals as goals_for,
        home_goals as goals_against,
        away_goals_ht as goals_for_ht,
        home_goals_ht as goals_against_ht
    from played

)

select
    *,
    case
        when goals_for > goals_against then 3
        when goals_for = goals_against then 1
        else 0
    end as points,
    case
        when goals_for_ht > goals_against_ht then 'leading'
        when goals_for_ht = goals_against_ht then 'level'
        else 'trailing'
    end as half_time_state
from both_sides
