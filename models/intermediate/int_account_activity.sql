with users_by_account as (
    select
        account_id,
        count(*) as user_count
    from {{ ref('stg_clouddesk__users') }}
    group by account_id
),

subscriptions_by_account as (
    select
        account_id,
        count(*) filter (where subscription_status = 'active') as active_subscription_count,
        count(*) filter (
            where subscription_status = 'active' and reported_mrr > {{ var('mrr_review_threshold') }}
        ) as active_mrr_review_count
    from {{ ref('stg_clouddesk__subscriptions') }}
    group by account_id
)

select
    accounts.account_id,
    accounts.account_name,
    accounts.industry,
    accounts.region,
    accounts.signup_date,
    coalesce(users_by_account.user_count, 0) as user_count,
    coalesce(subscriptions_by_account.active_subscription_count, 0) as active_subscription_count,
    coalesce(subscriptions_by_account.active_mrr_review_count, 0) as active_mrr_review_count
from {{ ref('stg_clouddesk__accounts') }} as accounts
left join users_by_account using (account_id)
left join subscriptions_by_account using (account_id)
