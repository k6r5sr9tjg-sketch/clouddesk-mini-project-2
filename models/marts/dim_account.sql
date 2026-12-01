select
    account_id,
    account_name,
    coalesce(industry, 'Unknown') as industry,
    region,
    signup_date,
    user_count,
    active_subscription_count,
    active_mrr_review_count
from {{ ref('int_account_activity') }}
