-- Negative MRR or an absent amount makes revenue totals unreliable.
-- Missing or nonpositive seat counts also make per-seat revenue invalid.
select subscription_id, reported_mrr, seat_count
from {{ ref('stg_clouddesk__subscriptions') }}
where reported_mrr is null or reported_mrr < 0 or seat_count is null or seat_count <= 0
