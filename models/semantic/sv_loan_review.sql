{{ config(materialized='semantic_view', static_analysis='off') }}
-- Snowflake semantic view for any agent or BI tool that reads Snowflake. Same definitions as the dbt
-- Semantic Layer metrics on fct_loan_observations, so both give the same numbers.

tables (
    loans as {{ ref('fct_loan_observations') }}
        primary key (loan_id)
        comment = 'One row per loan issued 2007 to 2011. Original amounts at issue, in USD.'
)

facts (
    loans.loan_amount_usd as loans.loan_amount
        comment = 'Original loan amount at issue, in USD. Not an outstanding balance.',
    loans.interest_rate_fraction as loans.interest_rate
        comment = 'Annual interest rate as a fraction: 0.1474 means 14.74%.'
)

dimensions (
    loans.grade as loans.grade_name
        with synonyms = ('credit grade', 'loan grade'),
    loans.loan_status as loans.loan_status,
    loans.purpose as loans.purpose
        with synonyms = ('loan purpose'),
    loans.term_months as loans.term_months,
    loans.issue_month as loans.issue_month,
    loans.requires_review as loans.requires_review
        comment = 'True when the loan amount is at or above 15,000 USD. Size review only, not a credit decision.'
)

metrics (
    loans.loans as count(loans.loan_id)
        comment = 'Number of loans issued.',
    loans.total_loan_amount as sum(loans.loan_amount_usd)
        comment = 'Sum of original loan amounts, in USD. Not exposure or balance.',
    loans.average_loan_amount as avg(loans.loan_amount_usd),
    loans.review_loans as count_if(loans.requires_review)
        comment = 'Loans at or above 15,000 USD.',
    loans.measured_loans as count(loans.loan_amount_usd),
    loans.review_share as count_if(loans.requires_review) / nullif(count(loans.loan_amount_usd), 0)
        with synonyms = ('share needing review', 'review rate')
        comment = 'Governed definition: review loans over loans with a known amount. Never over all loans.',
    loans.average_interest_rate as avg(loans.interest_rate_fraction)
)

comment = 'Loan amount review. Built and tested by dbt; fct_loan_observations has an enforced contract.'