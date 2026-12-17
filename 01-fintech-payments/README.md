# Project 1: Payments performance analysis (Excel + SQL)

**Business question:** Where is the payments business making money, where is it losing money to declines and chargebacks, and which customers and merchants matter most?

## Contents
- `data/`: four CSV tables (synthetic, 40,000 transactions in 2025)
- `generate_data.py`: reproduces the dataset from a fixed seed
- `sql/01_schema.sql`: MySQL table definitions and load commands
- `sql/02_analysis.sql`: eight analysis queries, one per business question
- `DATA_DICTIONARY.md`: field definitions and table grain

## How to reproduce
1. `python3 generate_data.py`
2. Create the database: `mysql --local-infile=1 -u USER -p < sql/01_schema.sql`, then run the `LOAD DATA` lines.
3. Run `sql/02_analysis.sql`.

## Findings
Figures below were checked with pandas on the generated CSVs. They still need to be re-run in MySQL before publishing.

- **Approval rate:** 93.0% of 40,000 attempts were approved.
- **Declines are spread almost evenly** across four reasons (about 700 each). This is a real finding to report honestly: the decline reasons do not point to one fix.
- **Chargeback risk follows merchant risk tier:** 6.7% for High-risk merchants, compared with 2.0% for Medium and 2.4% for Low.
- **Online transactions carry more chargebacks** (3.4%) than POS (2.3%) or Mobile (2.2%).
- **Electronics is the largest category by approved value** (about NGN 870m of the total), followed by Travel (about NGN 426m).
