select
    ticket_id,
    account_id,
    cast(opened_at as date) as opened_date,
    cast(closed_at as date) as closed_date,
    opened_at,
    closed_at,
    ticket_priority,
    ticket_category,
    ticket_status,
    ticket_status = 'open' as is_open,
    epoch(closed_at - opened_at) / 3600.0 as resolution_hours,
    source_updated_at
from {{ ref('stg_clouddesk__tickets') }}
