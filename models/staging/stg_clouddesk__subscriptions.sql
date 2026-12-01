select
    cast(subscription_id as bigint) as subscription_id,
    cast(account_id as bigint) as account_id,
    lower(nullif(trim(cast(plan as varchar)), '')) as plan_name,
    cast(seats as integer) as seat_count,
    cast(mrr as decimal(18, 2)) as reported_mrr,
    lower(nullif(trim(cast(status as varchar)), '')) as subscription_status,
    cast(started_at as date) as subscription_start_date,
    cast(updated_at as timestamp) as source_updated_at
from {{ source('clouddesk_raw', 'subscriptions') }}
