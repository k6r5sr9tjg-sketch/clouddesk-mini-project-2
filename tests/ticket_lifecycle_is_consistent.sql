-- Open tickets belong in backlog and have no resolution time.
-- Closed and resolved tickets need a valid completion time for SLA reporting.
select ticket_id, ticket_status, opened_at, closed_at, resolution_hours
from {{ ref('fct_tickets') }}
where opened_at is null
   or ticket_status is null
   or (ticket_status = 'open' and (closed_at is not null or resolution_hours is not null))
   or (
       ticket_status in ('closed', 'resolved')
       and (closed_at is null or closed_at < opened_at or resolution_hours is null or resolution_hours < 0)
   )
