/* ============================================================================
   IKEA GIFTING — CUSTOMER ANALYTICS
   PostgreSQL Data Preparation Script
   ----------------------------------------------------------------------------
   Purpose : Combine the two raw Online Retail II source sheets, remove exact
             duplicate transaction records, and run data-quality checks before
             the dataset is exported for RFM scoring in Python.

   Source  : online_retail_ii_page_1 (2009-2010), online_retail_ii_page_2 (2010-2011)
   Output  : retail_cleaned  — deduplicated, analysis-ready transaction table
   ========================================================================== */


/* ----------------------------------------------------------------------------
   STEP 1: COMBINE BOTH SOURCE SHEETS
   Union the 2009-2010 and 2010-2011 extracts into a single table and tag
   each row with its originating sheet for traceability.
---------------------------------------------------------------------------- */
CREATE TABLE retail_combined AS
SELECT
    "Invoice",
    "StockCode",
    "Description",
    "Quantity",
    "InvoiceDate",
    "Price",
    "Customer ID",
    "Country",
    '2009-2010' AS "SourceSheet"
FROM online_retail_ii_page_1

UNION ALL

SELECT
    "Invoice",
    "StockCode",
    "Description",
    "Quantity",
    "InvoiceDate",
    "Price",
    "Customer ID",
    "Country",
    '2010-2011' AS "SourceSheet"
FROM online_retail_ii_page_2;

-- Quick preview of the combined table
SELECT *
FROM retail_combined
LIMIT 10;


/* ----------------------------------------------------------------------------
   STEP 2: REMOVE EXACT DUPLICATE RECORDS
   Rows that match on every business column are considered exact duplicates.
   ROW_NUMBER() keeps the first occurrence (ordered by SourceSheet) and drops
   the rest.
---------------------------------------------------------------------------- */
CREATE TABLE retail_cleaned AS
WITH deduped AS (
    SELECT
        "Invoice"      AS invoice,
        "StockCode"    AS stockcode,
        "Description"  AS description,
        "Quantity"     AS quantity,
        "InvoiceDate"  AS invoicedate,
        "Price"        AS price,
        "Customer ID"  AS customer_id,
        "Country"      AS country,
        "SourceSheet"  AS sourcesheet,
        ROW_NUMBER() OVER (
            PARTITION BY
                "Invoice",
                "StockCode",
                "Description",
                "Quantity",
                "InvoiceDate",
                "Price",
                "Customer ID",
                "Country"
            ORDER BY "SourceSheet"
        ) AS rownum
    FROM retail_combined
)
SELECT
    invoice,
    stockcode,
    description,
    quantity,
    invoicedate,
    price,
    customer_id,
    country,
    sourcesheet
FROM deduped
WHERE rownum = 1;


/* ----------------------------------------------------------------------------
   STEP 3: DATA QUALITY CHECKS
   A series of validation queries run against retail_combined to confirm the
   import and conversion worked as expected, and to quantify known data
   quality issues ahead of the Python RFM step.
---------------------------------------------------------------------------- */

-- 3.1  Total row count
SELECT COUNT(*) AS total_rows
FROM retail_combined;

-- 3.2  Failed date conversions
SELECT COUNT(*) AS failed_dates
FROM retail_combined
WHERE "InvoiceDate" IS NULL;

-- 3.3  Failed price conversions
SELECT COUNT(*) AS failed_prices
FROM retail_combined
WHERE "Price" IS NULL;

-- 3.4  Missing Customer ID
SELECT COUNT(*) AS missing_customerid
FROM retail_combined
WHERE "Customer ID" IS NULL;

-- 3.5  Negative or zero quantity (returns / cancellations / data errors)
SELECT COUNT(*) AS negative_or_zero_qty
FROM retail_combined
WHERE "Quantity" <= 0;

-- 3.6  Missing product description
SELECT COUNT(*) AS missing_description
FROM retail_combined
WHERE "Description" IS NULL;

-- 3.7  Exact duplicate records (pre-deduplication check)
SELECT
    "Invoice",
    "StockCode",
    "Description",
    "Quantity",
    "InvoiceDate",
    "Price",
    "Customer ID",
    "Country",
    COUNT(*) AS exact_dupe_count
FROM retail_combined
GROUP BY
    "Invoice",
    "StockCode",
    "Description",
    "Quantity",
    "InvoiceDate",
    "Price",
    "Customer ID",
    "Country"
HAVING COUNT(*) > 1
ORDER BY exact_dupe_count DESC;


/* ----------------------------------------------------------------------------
   STEP 4: FINAL CLEANED DATASET
   The deduplicated table used downstream for the Python RFM notebook.
---------------------------------------------------------------------------- */
SELECT
    invoice,
    stockcode,
    description,
    quantity,
    invoicedate,
    price,
    customer_id,
    country,
    sourcesheet
FROM retail_cleaned
ORDER BY
    invoice,
    stockcode;

-- Final table reference used for export to the notebook
SELECT *
FROM public.retail_cleaned;
