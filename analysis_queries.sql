/* =========================================================================
   Retail Store Performance & Inventory Optimization
   analysis_queries.sql

   Schema + queries used to diagnose the H1 2026 revenue shortfall and
   inventory inefficiencies referenced in Business_Case_Writeup.docx.

   Tables: stores, products, sales_transactions, inventory_log
   Tested against SQLite syntax; compatible with minor tweaks in
   PostgreSQL / SQL Server (e.g. swap ROUND/CAST as needed).
   ========================================================================= */

-- ---------------------------------------------------------------------
-- 1. SCHEMA
-- ---------------------------------------------------------------------

CREATE TABLE stores (
    Store_ID      TEXT PRIMARY KEY,
    Store         TEXT NOT NULL,
    Region        TEXT NOT NULL,
    Store_Format  TEXT,
    Store_Sqft    INTEGER
);

CREATE TABLE products (
    Category_ID       TEXT PRIMARY KEY,
    Category          TEXT NOT NULL,
    Avg_Unit_Price     REAL,
    Primary_Supplier  TEXT
);

CREATE TABLE sales_transactions (
    Transaction_ID   TEXT PRIMARY KEY,
    Month            TEXT NOT NULL,
    Store_ID         TEXT REFERENCES stores(Store_ID),
    Store            TEXT,
    Category_ID      TEXT REFERENCES products(Category_ID),
    Category         TEXT,
    Units_Sold       INTEGER,
    Revenue          REAL,
    Target_Revenue   REAL,
    Units_Returned   INTEGER
);

CREATE TABLE inventory_log (
    Log_ID                    TEXT PRIMARY KEY,
    Month                     TEXT NOT NULL,
    Store_ID                  TEXT REFERENCES stores(Store_ID),
    Store                     TEXT,
    Category_ID               TEXT REFERENCES products(Category_ID),
    Category                  TEXT,
    Inventory_On_Hand_Units   INTEGER,
    Inventory_Value           REAL,
    Stockout_Days             INTEGER
);

-- ---------------------------------------------------------------------
-- 2. STORE-LEVEL KPI SCORECARD
--    Revenue attainment, stockout days, inventory turnover by store
-- ---------------------------------------------------------------------

SELECT
    s.Store,
    s.Region,
    ROUND(SUM(t.Revenue), 0)                                   AS total_revenue,
    ROUND(SUM(t.Target_Revenue), 0)                            AS target_revenue,
    ROUND(SUM(t.Revenue) * 1.0 / SUM(t.Target_Revenue), 3)     AS revenue_vs_target,
    SUM(t.Units_Sold)                                          AS total_units_sold,
    ROUND(SUM(t.Units_Returned) * 1.0 / SUM(t.Units_Sold), 3)  AS return_rate
FROM sales_transactions t
JOIN stores s ON s.Store_ID = t.Store_ID
GROUP BY s.Store, s.Region
ORDER BY revenue_vs_target ASC;

-- ---------------------------------------------------------------------
-- 3. INVENTORY EFFICIENCY BY STORE
--    Flags overstocked stores (low turnover) and stockout-prone stores
-- ---------------------------------------------------------------------

SELECT
    s.Store,
    SUM(i.Inventory_Value)                                          AS total_inventory_value,
    SUM(i.Stockout_Days)                                            AS total_stockout_days,
    ROUND(rev.total_revenue * 1.0 / SUM(i.Inventory_Value), 3)      AS inventory_turnover_x,
    CASE
        WHEN SUM(i.Stockout_Days) > 60 THEN 'Stockout risk'
        WHEN rev.total_revenue * 1.0 / SUM(i.Inventory_Value) < 0.5 THEN 'Overstocked'
        ELSE 'Healthy'
    END AS flag
FROM inventory_log i
JOIN stores s ON s.Store_ID = i.Store_ID
JOIN (
    SELECT Store_ID, SUM(Revenue) AS total_revenue
    FROM sales_transactions
    GROUP BY Store_ID
) rev ON rev.Store_ID = i.Store_ID
GROUP BY s.Store, rev.total_revenue
ORDER BY inventory_turnover_x ASC;

-- ---------------------------------------------------------------------
-- 4. MONTHLY REVENUE TREND BY STORE
-- ---------------------------------------------------------------------

SELECT
    t.Month,
    s.Store,
    ROUND(SUM(t.Revenue), 0) AS monthly_revenue
FROM sales_transactions t
JOIN stores s ON s.Store_ID = t.Store_ID
GROUP BY t.Month, s.Store
ORDER BY t.Month, s.Store;

-- ---------------------------------------------------------------------
-- 5. STOCKOUT IMPACT ESTIMATE (Store D deep-dive)
--    Compares Store D's stockout days against network average and
--    estimates the associated revenue shortfall vs. target
-- ---------------------------------------------------------------------

SELECT
    s.Store,
    SUM(i.Stockout_Days)                                       AS stockout_days,
    ROUND(SUM(t.Target_Revenue) - SUM(t.Revenue), 0)           AS revenue_shortfall_vs_target,
    ROUND((SUM(t.Target_Revenue) - SUM(t.Revenue))
          / SUM(t.Target_Revenue), 3)                          AS shortfall_pct
FROM sales_transactions t
JOIN inventory_log i
     ON i.Store_ID = t.Store_ID AND i.Month = t.Month AND i.Category_ID = t.Category_ID
JOIN stores s ON s.Store_ID = t.Store_ID
GROUP BY s.Store
ORDER BY shortfall_pct DESC;

-- ---------------------------------------------------------------------
-- 6. REVENUE MIX BY CATEGORY (network-wide)
-- ---------------------------------------------------------------------

SELECT
    p.Category,
    ROUND(SUM(t.Revenue), 0)                                          AS total_revenue,
    ROUND(SUM(t.Revenue) * 100.0 / (SELECT SUM(Revenue) FROM sales_transactions), 1) AS pct_of_total
FROM sales_transactions t
JOIN products p ON p.Category_ID = t.Category_ID
GROUP BY p.Category
ORDER BY total_revenue DESC;

-- ---------------------------------------------------------------------
-- 7. TOP / BOTTOM STORE-CATEGORY COMBINATIONS BY TARGET ATTAINMENT
-- ---------------------------------------------------------------------

SELECT
    s.Store,
    p.Category,
    ROUND(SUM(t.Revenue), 0)                                     AS revenue,
    ROUND(SUM(t.Revenue) * 1.0 / SUM(t.Target_Revenue), 3)       AS attainment
FROM sales_transactions t
JOIN stores s ON s.Store_ID = t.Store_ID
JOIN products p ON p.Category_ID = t.Category_ID
GROUP BY s.Store, p.Category
ORDER BY attainment ASC
LIMIT 5;
