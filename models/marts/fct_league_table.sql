with totals as (

    select
        season,
        team,
        count(*) as played,
        count(*) filter (where points = 3) as won,
        count(*) filter (where points = 1) as drawn,
        count(*) filter (where points = 0) as lost,
        sum(goals_for) as goals_for,
        sum(goals_against) as goals_against,
        sum(goals_for) - sum(goals_against) as goal_difference,
        sum(points) as points_won,
        sum(points) filter (where half_time_state = 'leading') as points_when_leading_ht,
        count(*) filter (where half_time_state = 'leading') as matches_leading_ht
    from {{ ref('int_team_matches') }}
    group by season, team

),

-- One club can have several decisions in a season, so add them up before joining.
adjustments as (

    select
        season,
        team,
        sum(points_adjustment) as points_adjustment
    from {{ ref('points_adjustments') }}
    group by season, team

),

adjusted as (

    select
        totals.*,
        coalesce(adjustments.points_adjustment, 0) as points_adjustment,
        totals.points_won + coalesce(adjustments.points_adjustment, 0) as points
    from totals
    left join adjustments
        on totals.season = adjustments.season and totals.team = adjustments.team

)

-- Whole numbers are cast because sum() returns HUGEINT, which Parquet cannot store as an integer.
select
    season || '|' || team as team_season_id,
    season,
    team,
    -- rank(), not row_number(): clubs level on all three measures share a position.
    cast(rank() over (
        partition by season order by points desc, goal_difference desc, goals_for desc
    ) as integer) as position,
    cast(played as integer) as played,
    cast(won as integer) as won,
    cast(drawn as integer) as drawn,
    cast(lost as integer) as lost,
    cast(goals_for as integer) as goals_for,
    cast(goals_against as integer) as goals_against,
    cast(goal_difference as integer) as goal_difference,
    cast(points_won as integer) as points_won,
    cast(points_adjustment as integer) as points_adjustment,
    cast(points as integer) as points,
    cast(max(points) over (partition by season) - points as integer) as points_behind_leader,
    cast(matches_leading_ht as integer) as matches_leading_ht,
    cast(3 * matches_leading_ht - coalesce(points_when_leading_ht, 0) as integer) as points_dropped_from_ht_lead,
    min(played) over (partition by season) = 38 as is_season_complete
from adjusted
