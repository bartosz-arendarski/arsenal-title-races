-- A score in a format we can't read becomes null, which looks like a match not played yet.
-- So the number of scores in each source file must equal the number of played matches.
with fixtures as (

    select
        regexp_extract(filename, '(\d{4}-\d{2})\.json$', 1) as season,
        unnest(matches) as fixture
    from {{ source('openfootball', 'season_files') }}

),

source_counts as (

    select
        fixtures.season,
        count(*) filter (where coalesce(json_type(fixture.score), 'NULL') != 'NULL') as source_scores
    from fixtures
    group by fixtures.season

),

our_counts as (

    select
        season,
        count(*) filter (where home_goals is not null and away_goals is not null) as read_scores
    from {{ ref('stg_matches') }}
    group by season

)

select
    source_counts.season,
    source_counts.source_scores,
    our_counts.read_scores
from source_counts
left join our_counts
    on source_counts.season = our_counts.season
where our_counts.read_scores is distinct from source_counts.source_scores
