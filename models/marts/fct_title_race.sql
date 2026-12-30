-- Clubs are compared after the same number of games, so games in hand cannot create a false lead.
with numbered as (

    select
        season,
        team,
        match_date,
        points,
        goals_for,
        goals_against,
        row_number() over (partition by season, team order by match_date, match_id) as game_number
    from {{ ref('int_team_matches') }}

),

-- A decision counts from the first game played on or after its date.
dated_adjustments as (

    select
        numbered.season,
        numbered.team,
        numbered.game_number,
        sum(adjustments.points_adjustment) as points_adjustment
    from numbered
    inner join {{ ref('points_adjustments') }} as adjustments
        on
            numbered.season = adjustments.season
            and numbered.team = adjustments.team
            and numbered.match_date >= adjustments.decision_date
    group by numbered.season, numbered.team, numbered.game_number

),

running as (

    select
        season,
        team,
        game_number,
        match_date,
        sum(points) over so_far as points,
        sum(goals_for - goals_against) over so_far as goal_difference,
        sum(goals_for) over so_far as goals_for
    from numbered
    window so_far as (partition by season, team order by game_number)

),

adjusted as (

    select
        running.season,
        running.team,
        running.game_number,
        running.match_date,
        running.points + coalesce(dated_adjustments.points_adjustment, 0) as points,
        running.goal_difference,
        running.goals_for
    from running
    left join dated_adjustments
        on
            running.season = dated_adjustments.season
            and running.team = dated_adjustments.team
            and running.game_number = dated_adjustments.game_number

),

ranked as (

    select
        *,
        -- rank(), not row_number(): clubs level on all three measures share a position.
        rank() over same_stage as position,
        max(points) over (partition by season, game_number) as best_points,
        nth_value(points, 2) over (
            same_stage rows between unbounded preceding and unbounded following
        ) as second_points
    from adjusted
    window same_stage as (
        partition by season, game_number order by points desc, goal_difference desc, goals_for desc
    )

)

select
    season || '|' || team || '|' || game_number as team_game_id,
    season,
    team,
    cast(game_number as integer) as game_number,
    match_date,
    cast(points as integer) as points,
    cast(goal_difference as integer) as goal_difference,
    cast(goals_for as integer) as goals_for,
    cast(position as integer) as position,
    -- Positive: ahead of second place. Negative: behind first place.
    cast(case when position = 1 then points - second_points else points - best_points end as integer) as points_gap,
    position = 1 and count(*) over (partition by season, game_number, position) = 1 as is_outright_leader
from ranked
