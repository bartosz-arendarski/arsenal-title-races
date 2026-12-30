-- Fails if a 2023-24 points deduction is missing or wrong, or if the club is missing from the table.
with expected as (

    select
        '2023-24' as season,
        'Everton' as team,
        40 as points
    union all
    select
        '2023-24' as season,
        'Nottingham Forest' as team,
        32 as points

)

select
    expected.season,
    expected.team,
    expected.points,
    ours.points as our_points
from expected
left join {{ ref('fct_league_table') }} as ours
    on expected.season = ours.season and expected.team = ours.team
where ours.points is null or expected.points != ours.points
