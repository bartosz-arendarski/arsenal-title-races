-- Whole calendar years without gaps, because Power BI's date functions need them.
with bounds as (

    select
        date_trunc('year', min(match_date)) as first_date,
        date_trunc('year', max(match_date)) + interval 1 year - interval 1 day as last_date
    from {{ ref('stg_matches') }}

),

days as (

    select cast(unnest(generate_series(first_date, last_date, interval 1 day)) as date) as calendar_date
    from bounds

)

select
    calendar_date,
    cast(year(calendar_date) as integer) as calendar_year,
    cast(month(calendar_date) as integer) as month_number,
    monthname(calendar_date) as month_name,
    cast(isodow(calendar_date) as integer) as weekday_number,
    dayname(calendar_date) as weekday_name
from days
