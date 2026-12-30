with season_files as (

    select
        regexp_extract(filename, '(\d{4}-\d{2})\.json$', 1) as season,
        unnest(matches) as fixture
    from {{ source('openfootball', 'season_files') }}

),

parsed as (

    select
        season_files.season,
        fixture.date as match_date,
        cast(regexp_extract(fixture.round, '\d+') as integer) as matchday,
        fixture.team1 as home_name,
        fixture.team2 as away_name,
        -- The source writes a score as {"ft": [h, a], "ht": [h, a]} or as a bare [h, a].
        case json_type(fixture.score)
            when 'ARRAY' then fixture.score
            else fixture.score -> '$.ft'
        end as full_time,
        case json_type(fixture.score)
            when 'OBJECT' then fixture.score -> '$.ht'
        end as half_time
    from season_files

),

typed as (

    select
        season,
        match_date,
        matchday,
        home_name,
        away_name,
        cast(full_time ->> '$[0]' as integer) as home_goals,
        cast(full_time ->> '$[1]' as integer) as away_goals,
        cast(half_time ->> '$[0]' as integer) as home_goals_ht,
        cast(half_time ->> '$[1]' as integer) as away_goals_ht
    from parsed

)

select
    typed.season || '|' || home.team || '|' || away.team as match_id,
    typed.season,
    typed.match_date,
    typed.matchday,
    home.team as home_team,
    away.team as away_team,
    typed.home_goals,
    typed.away_goals,
    -- The source leaves out half-time only when a match ended 0-0, so it must have been 0-0.
    case when typed.home_goals + typed.away_goals = 0 then 0 else typed.home_goals_ht end as home_goals_ht,
    case when typed.home_goals + typed.away_goals = 0 then 0 else typed.away_goals_ht end as away_goals_ht,
    typed.home_goals is not null as is_played
from typed
left join {{ ref('team_names') }} as home on typed.home_name = home.source_name
left join {{ ref('team_names') }} as away on typed.away_name = away.source_name
