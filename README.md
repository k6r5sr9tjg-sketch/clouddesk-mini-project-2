# CloudDesk support analytics

Mini Project 2 · dbt Core and DuckDB

CloudDesk is a B2B SaaS company whose customer accounts hold subscriptions, contain users, and raise support tickets. This project provides a ticket-level mart for intake, backlog, and resolution analysis, with current account attributes and a reusable calendar.

## Reproduce the build

Use Python 3.9 or later from the project root. The profile creates a local DuckDB file and requires no warehouse credentials.

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
dbt seed --profiles-dir .
dbt run --profiles-dir .
dbt snapshot --profiles-dir .
dbt test --profiles-dir .
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .
```

On Windows PowerShell, activate the environment with `.venv\Scripts\Activate.ps1`. The four original CSVs are in `seeds/`. The seed command loads them into `main_raw`, and the source declarations identify those landing relations. Seed data and source declarations refer to the same physical tables. dbt displays them as separate resource types in its graph.

## Model design

| Resource | Grain | Purpose |
|---|---|---|
| Four `stg_clouddesk__*` views | One row per raw account, subscription, user, or ticket | Standardize types and labels, trim text, and preserve source keys and meaningful nulls |
| `int_account_activity` | One row per account | Aggregate users and subscriptions independently before joining them to accounts, preventing fanout |
| `int_ticket_lifecycle` | One row per ticket | Derive opening and completion dates, current backlog state, and elapsed resolution hours |
| `dim_account` | One row per account | Group tickets by current account attributes and browse current user and subscription counts |
| `dim_date` | One row per calendar date | Support continuous daily reporting across all observed ticket opening and completion dates |
| `fct_tickets` | One row per ticket | Count ticket intake or completions, measure elapsed resolution time, and count the current backlog |
| `subscription_history` | One row per observed subscription version | Track changes in subscription attributes and retain prior versions |

Join the fact to `dim_account` on `account_id`. Use separate calendar aliases if a query needs both `opened_date` and `closed_date`. Group by opening date for intake and by closing date for completion counts. Average `resolution_hours` for completed tickets. Open tickets have no duration and are excluded by SQL's `avg()` null handling. The duration measures elapsed clock hours, including nights and weekends. Account attributes represent the current extract. The ticket extract provides current status, so the backlog flag describes current state.

## Data handling

- Status, priority, plan, category, role, and email values are normalized in staging. The accepted-values tests detect unexpected labels after normalization.
- Missing industry is preserved in staging and shown as `Unknown` in the account dimension. Missing last login remains null.
- The supplied user extract contains 301 distinct normalized emails. The uniqueness test guards the lookup key on future loads while preserving all user records in this extract.
- The supplied subscription extract contains 17 rows with reported MRR of 99,999. The default review threshold of 4,999 is the highest other observed amount in this extract. It is configurable via `mrr_review_threshold` and serves as a screening rule for the active subscription count flagged for review. Reported amounts remain intact in staging and the snapshot. Confirm flagged amounts with billing before treating them as verified revenue.

## Subscription snapshot

The Type 2 snapshot uses the check strategy on six normalized business attributes. It keys versions by `subscription_id`. Updating a tracked field ends the prior observed interval and starts a new one. Case-only source changes in normalized fields and changes to the source update timestamp alone leave the version intact. `dbt_valid_to is null` identifies the current version. The first run records the state visible in the supplied extract. Additional states can only be captured on subsequent runs. The default hard-delete behavior retains the last observed state.

## Data tests

Each built-in test in the model YAML has an annotation that explains the downstream failure it prevents. The SQL tests in `tests/` cover ticket lifecycle consistency, valid subscription amount and seat measures, and one current history row per source subscription.

## Verified results

| Check | Result |
|---|---|
| dbt seed | 4 inputs loaded |
| dbt run | 9 models built |
| dbt snapshot | 1 snapshot built with 70 initial subscription versions |
| dbt test | 26 tests passed with zero warnings and zero errors |
| Ticket mart | 600 tickets, including 170 open and 430 completed. Completed tickets averaged 117.2 elapsed hours. |
| Account mart | 60 accounts, 301 user memberships, and 58 active subscriptions. Of the active subscriptions, 13 exceed the MRR review threshold. |
| Calendar | 548 days from January 1, 2024 through July 1, 2025 |

A separate verification on a disposable database copy changed subscription 1 from 50 to 51 seats. On the next snapshot run, the prior version closed at the start of its successor and the new version remained current. The source CSVs are included byte for byte.

## Evidence

`evidence/` contains screenshots of the dbt documentation lineage graph and the actual command output for model builds and tests, plus the source text logs for reproduction and inspection. The docs graph can also be explored locally using the commands above.

## References

- [dbt Developer Hub on data tests](https://docs.getdbt.com/docs/build/data-tests)
- [dbt Developer Hub on snapshots](https://docs.getdbt.com/docs/build/snapshots)
