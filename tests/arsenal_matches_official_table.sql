-- Fails if our calculated finish differs from the official one.
select
    official.season,
    official.position,
    official.points,
    ours.position as our_position,
    ours.points as our_points
from {{ ref('known_arsenal_finishes') }} as official
left join {{ ref('fct_league_table') }} as ours
    on official.season = ours.season and ours.team = 'Arsenal'
where ours.season is null or official.position != ours.position or official.points != ours.points
