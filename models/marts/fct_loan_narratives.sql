select narrative_redacted
from {{ ref('stg_financial_services__loan') }}
