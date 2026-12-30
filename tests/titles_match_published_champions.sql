-- A club's titles must equal the number of seasons it is the champion in the known_top_two seed.
with published as (

    select
        champion as team,
        count(*) as titles
    from {{ ref('known_top_two') }}
    group by champion

)

select
    teams.team,
    teams.titles,
    published.titles as published_titles
from {{ ref('dim_team') }} as teams
left join published
    on teams.team = published.team
where teams.titles != coalesce(published.titles, 0)
