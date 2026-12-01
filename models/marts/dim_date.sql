with ticket_bounds as (
    select
        min(opened_date) as first_date,
        greatest(max(opened_date), max(closed_date)) as last_date
    from {{ ref('int_ticket_lifecycle') }}
),

calendar as (
    select cast(series.calendar_day as date) as date_day
    from ticket_bounds
    cross join lateral generate_series(first_date, last_date, interval 1 day)
        as series(calendar_day)
)

select
    date_day,
    cast(date_trunc('month', date_day) as date) as month_start,
    cast(extract(year from date_day) as integer) as calendar_year,
    cast(extract(quarter from date_day) as integer) as calendar_quarter,
    cast(extract(month from date_day) as integer) as month_number,
    cast(extract(isodow from date_day) as integer) as iso_day_of_week,
    extract(isodow from date_day) in (6, 7) as is_weekend
from calendar
