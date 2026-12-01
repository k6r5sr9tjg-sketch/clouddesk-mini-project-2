select
    cast(user_id as bigint) as user_id,
    cast(account_id as bigint) as account_id,
    lower(nullif(trim(cast(email as varchar)), '')) as email_address,
    lower(nullif(trim(cast(role as varchar)), '')) as user_role,
    cast(created_at as date) as user_created_date,
    cast(last_login as date) as last_login_date,
    cast(updated_at as timestamp) as source_updated_at
from {{ source('clouddesk_raw', 'users') }}
