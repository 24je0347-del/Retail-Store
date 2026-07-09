# Retail Store Performance & Inventory Optimization Analysis

A self-directed analytics case study built to practice the kind of diagnostic,
data-driven problem solving used in retail/operations consulting engagements.

## Business Context

A 6-store regional retail chain (3 regions, 4 product categories) wants to understand why
network revenue is tracking below plan and where working capital is being tied up in
inventory. This project analyzes 6 months of store-level sales and inventory data to
identify root causes and size the opportunity.

## Objective

1. Diagnose which stores are underperforming vs. target, and why.
2. Identify inventory inefficiencies (stockouts vs. overstocking) affecting revenue and
   working capital.
3. Translate findings into specific, prioritized recommendations.

## Repo Structure

| File | Description |
|---|---|
| `Business_Case_Writeup.docx` | 2-page executive write-up: context, method, findings, recommendations |
| `Retail_Performance_Dashboard.xlsx` | Formula-driven KPI scorecard, monthly trend chart, category mix chart |
| `analysis_queries.sql` | Schema + SQL queries used for the store/inventory diagnostics |
| `dashboard.png` | Static snapshot of the dashboard views |
| `stores.csv` | Store master data (region, format, size) |
| `products.csv` | Product category master data (price, supplier) |
| `sales_transactions.csv` | Monthly store x category sales, revenue, target, returns |
| `inventory_log.csv` | Monthly store x category inventory levels and stockout days |
| `README.md` | This overview |

*(Data is synthetically generated for this exercise, built with realistic seasonality
and store-level variation.)*

## Method

- Structured 144 monthly store x category records into a small relational schema
  (`stores`, `products`, `sales_transactions`, `inventory_log`) rather than one flat file,
  to mirror how this data would actually live in a retail analytics environment.
- Wrote SQL queries (`analysis_queries.sql`) to roll the data up into a store scorecard,
  an inventory-efficiency view, a monthly trend, and a stockout-impact estimate.
- Rebuilt the same logic as a formula-driven Excel model (`SUMIF`/`SUMIFS`, no hardcoded
  outputs) with conditional formatting to flag stores breaching target thresholds
  (revenue attainment < 90%, inventory turnover < 0.5x, stockout days > 60 in H1).
- Cross-checked each flagged store's revenue shortfall/excess inventory against its
  underlying drivers (stockouts, demand, returns) before drawing conclusions, and
  summarized the findings and recommendations in a two-page business case document.

## Key Findings

1. **Store D (Eastgate) missed its H1 target by ~14%** and logged 137 stockout-days
   vs. 19–26 at peer stores — a ~5x gap. Demand (units sold when in stock) was in line
   with the network, pointing to a **replenishment/supply issue, not a demand issue**.
2. **Store F (Lakeside) is carrying ~2x the inventory value of comparable stores**
   for similar sales volume. Inventory turnover is 0.34x vs. a 0.70x network average —
   roughly **$400K+ of excess inventory value** tied up relative to peer stocking levels.
3. **Store A (Downtown) is the only store beating target (+10%)**, with stockout days
   and inventory turnover both in the healthy range — a candidate best-practice site
   for replenishment cadence.

## Recommendations

| Priority | Recommendation | Rationale |
|---|---|---|
| High | Increase safety stock / replenishment frequency for Store D's top categories | Recover an estimated ~$38K in lost H1 revenue from stockouts |
| High | Rebalance or mark down slow-moving inventory at Store F | Free up tied-up working capital, improve turnover toward network avg |
| Medium | Document and pilot Store A's replenishment approach at 1–2 underperforming stores | Test transferability of a working process before a network-wide rollout |

## Skills demonstrated

Relational data modeling · SQL (joins, aggregation, CASE-based flagging) · Excel formula
modeling (SUMIF/SUMIFS) · KPI design · root-cause analysis · dashboarding/data
visualization · business writing — the core toolkit used in early-career
consulting/analytics work.
