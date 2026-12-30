-- Reports sort day and month names by these numbers, so Monday must be 1, Sunday 7 and January 1.
select calendar_date
from {{ ref('dim_date') }}
where
    (weekday_name = 'Monday') != (weekday_number = 1)
    or (weekday_name = 'Sunday') != (weekday_number = 7)
    or (month_name = 'January') != (month_number = 1)
    or (month_name = 'December') != (month_number = 12)
