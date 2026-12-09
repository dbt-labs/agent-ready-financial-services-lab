---
description: Use when a question is about why borrowers wanted a loan, what they said, or themes in loan descriptions.
uses:
  tables:
    - DBT_PROD.FCT_LOAN_NARRATIVES
---

# Borrower narratives

- `fct_loan_narratives` holds the description each borrower wrote when applying, for about two
  loans in three. Search it through the `LOAN_NARRATIVE_SEARCH` Cortex Search service.
- A narrative is the borrower's own claim, not a verified fact. Say "borrowers wrote" or "borrowers
  say", never "borrowers have" or "borrowers are".
- Email addresses and phone numbers were replaced with `[redacted]`. Never try to recover them, and
  never answer with personal details (names, social security numbers, driver's licenses, employers,
  zip codes). They are not in the governed layer.
- When you summarise themes, combine them with governed numbers (count of loans, review share) from
  the loan amount review metrics, and say how many narratives you read.
- Narratives exist for about two loans in three, so they describe borrowers who wrote one, not all
  borrowers.
