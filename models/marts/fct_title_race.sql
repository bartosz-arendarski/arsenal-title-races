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

ranked as (

    select
        *,
        -- rank(), not row_number(): clubs level on all three measures share a position.
        rank() over same_stage as position,
        max(points) over (partition by season, game_number) as best_points,
        nth_value(points, 2) over (
            same_stage rows between unbounded preceding and unbounded following
        ) as second_points
    from running
    window same_stage as (
        partition by season, game_number order by points desc, goal_difference desc, goals_for desc
    )

)

select
    season || '|' || team || '|' || game_number as team_game_id,
    season,
    team,
    game_number,
    match_date,
    points,
    goal_difference,
    goals_for,
    position,
    -- Positive: ahead of second place. Negative: behind first place.
    case when position = 1 then points - second_points else points - best_points end as points_gap
from ranked
