-- Each source subscription needs exactly one current history row.
-- A missing row drops it from current-state history and extra rows inflate seat or MRR totals.
with current_versions as (
    select subscription_id, count(*) as current_version_count
    from {{ ref('subscription_history') }}
    where dbt_valid_to is null
    group by subscription_id
)

select subscriptions.subscription_id, coalesce(current_versions.current_version_count, 0) as current_version_count
from {{ ref('stg_clouddesk__subscriptions') }} as subscriptions
left join current_versions using (subscription_id)
where coalesce(current_versions.current_version_count, 0) <> 1
