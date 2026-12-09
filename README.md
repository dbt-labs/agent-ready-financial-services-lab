# Financial Services: Agent Ready lab project (Snowflake edition)

Your copy of the project for the **Agent Ready: from Source to the Agent in One Day** lab.
It is a dbt project with a ready-made **staging layer** over the Financial Services `loan`
table. You build the marts, govern them, add context and hand them to an agent.

The lab guide is at https://hicham-bab.github.io/agent-ready-hol/

## How the project runs

| Layer | What it is | Built as |
|---|---|---|
| `seeds/loan.csv` | The raw loan table, standing in for what Fivetran lands (personal-data columns already hashed) | `dbt seed` loads it into `<your schema>_raw` |
| `models/staging/` | One cleaned model over the seed | Snowflake tables in `<your schema>_staging` |
| `models/marts/` | Your lab work | Snowflake tables in `<your schema>` |

## Layout

| Path | What it is |
|---|---|
| `seeds/` | The `loan` CSV and its column types |
| `models/staging/` | The staging model, its key tests and the `contains_pii` tags on personal-data columns |
| `models/marts/`, `models/semantic/` | Empty: your lab work goes here |
| `handouts/` | Files you copy in Modules 6 and 7: the semantic view, the Agents Schema skills and the two Snowflake agent SQL files |
| `AGENTS.md` | Project rules dbt Wizard and other agents follow |

## Rules

Never put a token, key or password in this repository.
