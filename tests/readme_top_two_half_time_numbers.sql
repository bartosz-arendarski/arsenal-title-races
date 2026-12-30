-- The README compares champions with runners-up on half-time leads. This fails if those numbers change,
-- which is expected once when a new season finishes.
with top_two as (

    select
        champions.season,
        champions.points_dropped_from_ht_lead as champion_dropped,
        runners_up.points_dropped_from_ht_lead as runner_up_dropped,
        runners_up.points_behind_leader as final_gap
    from {{ ref('fct_league_table') }} as champions
    inner join {{ ref('fct_league_table') }} as runners_up
        on champions.season = runners_up.season and runners_up.position = 2
    where champions.position = 1 and champions.is_season_complete

),

summary as (

    select
        count(*) as seasons,
        round(avg(champion_dropped), 1) as champion_average,
        round(avg(runner_up_dropped), 1) as runner_up_average,
        count(*) filter (where runner_up_dropped > champion_dropped) as runner_up_dropped_more,
        string_agg(season, ', ' order by season) filter (
            where runner_up_dropped - champion_dropped > final_gap
        ) as seasons_wider_than_gap
    from top_two

)

select *
from summary
where
    seasons != 16
    or champion_average != 4.6
    or runner_up_average != 4.9
    or runner_up_dropped_more != 7
    or seasons_wider_than_gap is distinct from '2024-25, 2025-26'
