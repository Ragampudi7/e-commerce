# E-commerce Sales Analytics (SQL)

A relational database for an online store, with SQL queries that answer business questions
about revenue, products, customers and order failures.

**Tech:** SQL (SQLite), Python (data generation only)

**Data:** synthetic, generated with a fixed seed (200 customers, 12 products, 1,500 orders).
It is not real business data, so the results show query technique rather than real trends.

## Schema
    customers 1---* orders 1---* order_items *---1 products

Includes primary and foreign keys, CHECK constraints, indexes and a view (`v_order_totals`).

## Run (Python 3 with SQLite 3.25 or newer)
    python build_db.py
    python run_queries.py

## Questions answered
| # | Question | Concepts |
|---|----------|----------|
| 1 | How does revenue change month to month? | CTE, LAG |
| 2 | What are the top products per category? | DENSE_RANK, PARTITION BY |
| 3 | Who are the highest-spending customers? | JOIN, GROUP BY |
| 4 | Who signed up but never ordered? | LEFT JOIN anti-join |
| 5 | Which cities cancel or return most? | Conditional aggregation |
| 6 | How can customers be segmented? | RFM, NTILE, CASE |
| 7 | What is the cumulative revenue? | Window frame |
| 8 | Which products are bought together? | Self-join |
