select
    cast(ticket_id as bigint) as ticket_id,
    cast(account_id as bigint) as account_id,
    cast(opened_at as timestamp) as opened_at,
    cast(closed_at as timestamp) as closed_at,
    lower(nullif(trim(cast(priority as varchar)), '')) as ticket_priority,
    lower(nullif(trim(cast(category as varchar)), '')) as ticket_category,
    lower(nullif(trim(cast(status as varchar)), '')) as ticket_status,
    cast(updated_at as timestamp) as source_updated_at
from {{ source('clouddesk_raw', 'tickets') }}
