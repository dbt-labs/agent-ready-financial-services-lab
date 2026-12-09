# Civica x Fivetran+dbt Lab: Financial Services dbt project

Your copy of the project for the **Civica x Fivetran+dbt Lab: from source to the agent in one day** lab.
It is a dbt project with ready-made **seeds**, a **staging layer** and an **intermediate layer**
over the Financial Services data. You build the marts and the semantic models, govern them,
add context and hand them to an agent.

The lab guide is at https://hicham-bab.github.io/agent-ready-hol/

## How the project runs

| Layer | What it is | Built as |
|---|---|---|
| `seeds/` | The raw tables, standing in for what Fivetran lands: `loan` (39,717 real loans, personal-data columns hashed) and 5 synthetic risk-assessment tables | `dbt seed` loads them into `<your schema>_raw` |
| `models/staging/` | One cleaned model per seed | Snowflake tables in `<your schema>_staging` |
| `models/intermediate/` | Clean, joined building blocks: `int_loans__normalized`, `int_customers__latest_assessment`, `int_risk_profiles__with_performance` | Snowflake tables in `<your schema>_intermediate` |
| `models/marts/` | Your lab work | Snowflake tables in `<your schema>` |

## Layout

| Path | What it is |
|---|---|
| `seeds/` | The CSVs and their column types |
| `models/staging/` | Six staging models, their key tests and the `contains_pii` tags on personal-data columns |
| `models/intermediate/` | Three intermediate models with tests; build your marts on them |
| `models/marts/`, `models/semantic/` | Empty: your lab work goes here |
| `handouts/` | Files you copy in Modules 6 and 7: the semantic view, the Agents Schema skills and the two Snowflake agent SQL files |
| `AGENTS.md` | Project rules dbt Wizard and other agents follow |

## Rules

Never put a token, key or password in this repository.
