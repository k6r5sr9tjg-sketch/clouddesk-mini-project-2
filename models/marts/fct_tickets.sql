select
    ticket_id,
    account_id,
    opened_date,
    closed_date,
    opened_at,
    closed_at,
    ticket_priority,
    ticket_category,
    ticket_status,
    is_open,
    resolution_hours,
    1 as ticket_count,
    source_updated_at
from {{ ref('int_ticket_lifecycle') }}
