-- Adding up the match facts must give the league table, or a report would show two different answers.
with totals as (

    select
        season,
        team,
        count(*) as played,
        sum(points) as points_won,
        sum(goals_for - goals_against) as goal_difference,
        sum(points_dropped_from_ht_lead) as points_dropped_from_ht_lead
    from {{ ref('fct_team_matches') }}
    group by season, team

)

select
    league.season,
    league.team
from {{ ref('fct_league_table') }} as league
full outer join totals
    on league.season = totals.season and league.team = totals.team
where
    league.played is distinct from totals.played
    or league.points_won is distinct from totals.points_won
    or league.goal_difference is distinct from totals.goal_difference
    or league.points_dropped_from_ht_lead is distinct from totals.points_dropped_from_ht_lead
