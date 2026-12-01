select
    cast(account_id as bigint) as account_id,
    nullif(trim(cast(company_name as varchar)), '') as account_name,
    nullif(trim(cast(industry as varchar)), '') as industry,
    upper(nullif(trim(cast(region as varchar)), '')) as region,
    cast(signup_date as date) as signup_date,
    cast(updated_at as timestamp) as source_updated_at
from {{ source('clouddesk_raw', 'accounts') }}
