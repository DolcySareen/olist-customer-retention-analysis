# Data notes

Source: Olist Brazilian E-Commerce Public Dataset (Kaggle). Loaded into PostgreSQL.

| Check | Finding | Decision |
|---|---|---|
| Order statuses | 96,478 of 99,441 orders (97.0%) delivered; 1,234 canceled or unavailable; about 1,730 still in progress | Exclude canceled and unavailable from revenue. Keep in-progress orders for revenue and retention, but use only delivered orders for the delivery analysis |
| Date range | Sep 2016 to Oct 2018. 2016 has only 329 orders in total. Sep and Oct 2018 have 16 and 4 orders | Analyse Jan 2017 to Aug 2018 only. Drop 2016 and the partial last months |
| Demand spike | Nov 2017 reaches 7,544 orders, up from 4,631 in Oct (likely Black Friday) | Flag it when reading trends and the Nov 2017 cohort |
| customer_id vs customer_unique_id | 99,441 vs 96,096 | customer_id is generated per order, so identify people by customer_unique_id |
| Multiple reviews per order | 547 orders | Keep the latest review per order |
| Delivered, no delivery date | 8 orders | Exclude from the delivery analysis |
| Orders without items | 775 orders | Dropped automatically by the join to order_items |
| Multiple payment rows | 2,961 orders | Revenue is defined from item price, so payments are not joined |

## Definitions
- **Revenue:** sum of item price, excluding freight.
- **Customer:** customer_unique_id.
- **Active period:** Jan 2017 to Aug 2018.
