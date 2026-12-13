<div align="center">
  <img src="Images/readme-banner.svg" alt="IKEA Gifting customer analytics project banner" width="100%">
</div>

# IKEA Gifting Customer Analytics — Detailed Analysis Report

## <img src="Images/icons/summary.svg" width="26" valign="middle"/>&nbsp; 1. Executive Summary

This analysis answers the five business questions defined in the IKEA Gifting Business Requirements Document using the final dashboard dataset and the existing segmentation notebook.

- **Total customer base:** 5,881 customers
- **Total revenue:** $17.3748 million across 779,495 analysis-ready transaction lines
- **Distinct purchases:** 36,975 invoices
- **Churn population:** 2,991 customers, or **50.9%** of the customer base
- **Champions:** 1,291 customers generating **$11.837 million (68.1%)** of customer monetary value
- **Loyal customers:** 1,416 customers generating **$2.701 million (15.5%)**
- **At Risk customers:** 821 customers generating **$1.586 million (9.1%)**
- **Top 10 customers:** 16.0% of monetary value
- **Top 20 customers:** 21.9% of monetary value
- **Top 100 customers:** 37.6% of monetary value

The customer base is highly concentrated: 22.0% of customers, the Champions segment, generate more than two-thirds of revenue. The business must protect these customers, re-engage At Risk and Lost customers, and build repeat behaviour among New customers. The United Kingdom is the dominant market, representing 91.0% of customers and 82.8% of customer monetary value.

## <img src="Images/icons/scope.svg" width="26" valign="middle"/>&nbsp; 2. Scope and Sources Reviewed

The analysis reviewed:

- [IKEA Gifting BRD.docx](IKEA%20Gifting%20BRD.docx)
- [EcommerceDashboardData.xlsx](Data/Final/EcommerceDashboardData.xlsx)
- [IKEA Segmentation.ipynb](Notebook/IKEA%20Segmentation.ipynb)
- [Postgres QUERY.docx](Postgres%20QUERY.docx)
- [Retail_clean.csv](Data/Processed/Retail_clean.csv)
- Existing Power BI dashboard screenshots in [Images/](Images/)
- [IKEA.pbix](IKEA.pbix)

The BRD defines four core analytical concepts:

- **Recency:** days since the customer's latest purchase
- **Frequency:** distinct purchase transactions
- **Monetary:** total revenue in the analysis period
- **Churn:** no recorded purchase activity in the preceding 90 days

The segmentation workbook uses a 2011-12-10 snapshot date, five quintile RFM scores, and the following assignment logic:

1. Champions: R score >= 4, F score >= 4, M score >= 4
2. Loyal: R score >= 3 and F score >= 3
3. At Risk: R score <= 2 and F score >= 3
4. New: R score >= 4 and F score <= 2
5. Needs Attention: R score = 3 and F score <= 2
6. Lost: all remaining customers

A customer is churned when recency is greater than 90 days.

## <img src="Images/icons/quality.svg" width="26" valign="middle"/>&nbsp; 3. Data Quality and Method

### 3.1 Final data profile

The final workbook contains 779,495 rows and 19 columns. It contains the positive-quantity, customer-identifiable population used for RFM and dashboard analysis.

- Date range: 2009-12-01 through 2011-12-09
- Countries: 41
- Customers: 5,881
- Distinct invoices: 36,975
- Transaction revenue: $17.3748 million
- Customer monetary value: $17.3748 million

The BRD describes a source of 1,067,371 transaction rows. The difference reflects the documented cleaning and filtering process: exact duplicate removal, exclusion of records without a customer identifier, and exclusion of non-positive quantity records. The final workbook is therefore the appropriate source for the KPI answers.

### 3.2 Processing documented in the project

The PostgreSQL design combines both source sheets, removes exact duplicates with `ROW_NUMBER()`, and documents checks for:

- Failed date or price conversions
- Missing customer identifiers
- Negative or zero quantities
- Missing descriptions
- Exact duplicate records

The Python notebook calculates RFM metrics, uses quintile scores for R/F/M, assigns segments, adds the 90-day churn flag, and exports the customer metrics back to each transaction row. The dashboard is then based on that customer-level and transaction-level merged dataset.

### 3.3 Important interpretation caveat

Revenue is calculated as quantity multiplied by price. The final analysis row population has no negative revenue, but the notebook does not recalculate or subtract returns separately because the filter removes non-positive quantities before RFM calculation. Return and cancellation invoices should not be mixed with normal purchase revenue without a clearly defined sign convention in a later analysis. The fixed 90-day churn threshold is a defensible historical risk flag, not a predictive probability.

## <img src="Images/icons/questions.svg" width="26" valign="middle"/>&nbsp; 4. Business Questions and Answers

### 4.1 Who are our most valuable customers, and how much revenue do they contribute?

| Segment | Customers | Customer share | Monetary revenue | Revenue share | Average customer value | Churned |
|---|---:|---:|---:|---:|---:|---:|
| Champions | 1,291 | 22.0% | $11.8366m | 68.1% | $9,168.59 | 0 |
| Loyal | 1,416 | 24.1% | $2.7013m | 15.5% | $1,907.67 | 446 |
| At Risk | 821 | 14.0% | $1.5864m | 9.1% | $1,932.23 | 821 |
| Lost | 1,524 | 25.9% | $0.6539m | 3.8% | $429.06 | 1,524 |
| New | 442 | 7.5% | $0.3920m | 2.3% | $887.61 | 0 |
| Needs Attention | 387 | 6.6% | $0.2046m | 1.2% | $528.74 | 200 |

**Champions** are the clear value tier. They contribute nearly $11.84 million, or more than two-thirds of customer monetary value. Their average customer value is $9,169, which is about 3.1 times the average across the full customer base.

The customer base is concentrated beyond the segment level:

- Top 10 customers: $2.786 million, **16.0%** of total value
- Top 20 customers: $3.801 million, **21.9%** of total value
- Top 100 customers: $6.522 million, **37.6%** of total value

The highest-value individual customers are:

| Customer ID | Country | Monetary value | Frequency | Recency | Segment |
|---:|---|---:|---:|---:|---|
| 18102 | United Kingdom | $580,987 | 145 | 0 days | Champions |
| 14646 | Netherlands | $528,603 | 152 | 1 day | Champions |
| 14156 | EIRE | $313,438 | 156 | 9 days | Champions |
| 14911 | EIRE | $291,421 | 398 | 1 day | Champions |
| 17450 | United Kingdom | $244,784 | 51 | 8 days | Champions |

### 4.2 Which customers have gone quiet and are at risk of churn?

The 90-day fixed threshold identifies **2,991 of 5,881 customers (50.9%)** as churned. This population should be treated as an inactivity-risk list, not as proof of permanent defection.

Churn is concentrated in the segment logic:

- Lost: 1,524 customers, all churned
- At Risk: 821 customers, all churned
- Loyal: 446 churned customers
- Needs Attention: 200 churned customers
- Champions: no churned customers
- New: no churned customers

The highest-priority intervention population is:

1. **At Risk — 821 customers / $1.586 million:** previously repeat buyers who have become inactive and still hold meaningful historical value.
2. **Loyal — 446 churned customers:** a large but less immediate recovery tier that should be used for targeted win-back campaigns.
3. **Needs Attention — 200 churned customers:** lower historical value, but an opportunity for low-cost reactivation.
4. **Lost — 1,524 customers:** extended inactivity and low residual value; use controlled, low-cost win-back only.

### 4.3 How does customer value and retention trend over time?

#### Monthly revenue

| Month | Revenue | Active customers | Invoices |
|---|---:|---:|---:|
| 2009-12 | $0.684m | 955 | 1,512 |
| 2010-01 | $0.556m | 720 | 1,011 |
| 2010-02 | $0.505m | 774 | 1,106 |
| 2010-03 | $0.697m | 1,057 | 1,524 |
| 2010-04 | $0.592m | 942 | 1,329 |
| 2010-05 | $0.598m | 966 | 1,377 |
| 2010-06 | $0.636m | 1,041 | 1,497 |
| 2010-07 | $0.590m | 928 | 1,381 |
| 2010-08 | $0.602m | 911 | 1,293 |
| 2010-09 | $0.829m | 1,145 | 1,689 |
| 2010-10 | $1.033m | 1,497 | 2,133 |
| 2010-11 | $1.166m | 1,607 | 2,587 |
| 2010-12 | $0.570m | 885 | 1,400 |
| 2011-01 | $0.568m | 741 | 987 |
| 2011-02 | $0.446m | 758 | 998 |
| 2011-03 | $0.594m | 974 | 1,321 |
| 2011-04 | $0.468m | 856 | 1,149 |
| 2011-05 | $0.677m | 1,056 | 1,555 |
| 2011-06 | $0.660m | 991 | 1,393 |
| 2011-07 | $0.599m | 949 | 1,331 |
| 2011-08 | $0.644m | 935 | 1,281 |
| 2011-09 | $0.951m | 1,266 | 1,756 |
| 2011-10 | $1.036m | 1,364 | 1,929 |
| 2011-11 | $1.156m | 1,665 | 2,658 |
| 2011-12 | $0.517m | 615 | 778 |

Key trend observations:

- Revenue is strongly seasonal, peaking in November in both full comparable periods.
- 2010 annual revenue was $8.374 million across 4,233 active customers.
- 2011 annual revenue was $8.317 million across 4,220 active customers.
- Calendar-year revenue declined 0.7% from 2010 to 2011.
- January-November 2011 revenue was $7.7996 million versus $7.8041 million in the comparable 2010 period, essentially flat (-0.06%).
- January-November active-customer-month totals were 11,555 in 2011 versus 11,588 in 2010, also effectively flat.

Matched-month growth from 2010 to 2011 was positive in May-August and September, but weaker in February-April:

| Month | 2011 vs 2010 revenue |
|---|---:|
| February | -11.6% |
| March | -14.8% |
| April | -20.9% |
| May | +13.3% |
| September | +14.7% |

The RFM dashboard additionally shows monthly churn declining from 40.1% in January 2009/2010 data to 23.4% in December, with quarter/year churn increasing and then decreasing. These values should be interpreted from the fixed snapshot, where newer and older cohorts can affect the denominator. The strongest defensible retention signal is the 2011 year-end churn rate of 31.5%, which is lower than 2010's 56.3%, but 2011 includes no full post-period observation and December 2011 is partial.

Customer acquisition was highest in December 2009 with 955 first-observed customers. Subsequent first-observed monthly customer counts included 383 in January 2010, 443 in March 2010, 377 in October 2010, 221 in October 2011, and only 28 in December 2011. This pattern is influenced by the source period and partial end month.

### 4.4 How does value and churn risk differ by geographic market?

| Country | Customers | Customer share | Monetary revenue | Revenue share | Churned | Churn rate |
|---|---:|---:|---:|---:|---:|---:|
| United Kingdom | 5,352 | 91.0% | $14.3885m | 82.8% | 2,738 | 51.2% |
| EIRE | 5 | 0.09% | $0.6173m | 3.6% | 3 | 60.0% |
| Netherlands | 22 | 0.37% | $0.5540m | 3.2% | 16 | 72.7% |
| Germany | 107 | 1.82% | $0.4259m | 2.5% | 38 | 35.5% |
| France | 93 | 1.58% | $0.3471m | 2.0% | 33 | 35.5% |
| Australia | 14 | 0.24% | $0.1640m | 0.9% | 9 | 64.3% |
| Spain | 39 | 0.66% | $0.1077m | 0.6% | 18 | 46.2% |

The UK is strategically dominant, but it also carries the largest absolute risk population: 2,738 churned customers.

International markets with high absolute or proportionate value and risk require differentiated handling:

- Netherlands: $554k, 72.7% churn, but only 22 customers
- EIRE: $617k, 60.0% churn, only 5 customers
- Sweden: $91.5k, 73.7% churn, only 19 customers
- Channel Islands: $44.6k, 69.2% churn
- Australia: $164k, 64.3% churn
- Singapore: $25.3k, 0 churned, but only 1 customer

The EIRE and Netherlands figures show that small markets can hold exceptionally high individual customer value. These markets should not be managed using a percentage-only rule; account-level prioritization is more appropriate.

### 4.5 What concrete actions should the business take for each segment?

| Segment | Business objective | Concrete actions | Suggested priority |
|---|---|---|---|
| Champions | Retain and expand | Assign key-account or VIP coverage; create early-access offers; offer volume or loyalty benefits; request structured feedback; protect against service failures; use referrals and coordinated cross-sell | Highest — protect revenue and accounts |
| Loyal | Deepen repeat behaviour | Move repeat buyers into replenishment journeys; offer bundles and subscription-like reminders; use second/third purchase incentives; monitor declines in F or M | High |
| At Risk | Recover before loss | Create a 30-60 day win-back sequence; provide account-specific outreach for top At Risk accounts; offer a time-bound retention incentive; escalate high-value accounts to account managers | Critical |
| New | Convert to repeat buyers | Send onboarding and usage guidance; trigger a second-purchase offer 14-30 days after first purchase; measure 60/90-day repeat conversion | Medium-high |
| Needs Attention | Diagnose and activate | Target low-cost educational or category discovery campaigns; invite feedback; test a modest incentive; suppress if no response after two attempts | Medium |
| Lost | Reactivate selectively | Use a low-cost, non-serial win-back campaign; suppress low-value accounts after a small number of attempts; archive accounts that require disproportionate effort | Medium-low |

## <img src="Images/icons/campaign.svg" width="26" valign="middle"/>&nbsp; 5. Campaign and Measurement Plan

### 5.1 Immediate priorities

1. Create an At Risk account list ranked by Monetary and Frequency.
2. Create a Champion retention list with named account ownership for the top 100 accounts.
3. Build three controlled win-back cohorts: At Risk, Loyal-but-churned, and Lost.
4. Launch New-customer 30/60/90-day repeat-purchase journeys.
5. Preserve a one-third holdout or matched control group to measure campaign effect.

### 5.2 KPI framework

Track the following monthly:

- Revenue by RFM segment
- Active customers by RFM segment
- Churn count and churn rate
- Repeat-purchase rate for New customers
- Win-back conversion for At Risk and Lost customers
- Revenue retained from Champions
- Revenue and churn by country
- Incremental revenue and cost per campaign
- Customer-level recency and frequency migration between segments

### 5.3 Success targets for follow-up

The dataset is historical, so it does not contain a pre-agreed numeric uplift target. Recommended initial targets should be set before campaign launch:

- Reduce At Risk population by a measurable percentage
- Increase 60-day repeat purchase among New customers
- Reduce revenue loss from Champions
- Improve monthly win-back conversion by segment
- Keep marketing spend concentrated in segments with the strongest incremental response

## <img src="Images/icons/readiness.svg" width="26" valign="middle"/>&nbsp; 6. Project Readiness Assessment

### Strengths

- Clear BRD scope and definitions
- A repeatable RFM calculation in Python
- Customer-level metrics merged back to transaction lines
- Fixed and transparent 90-day churn logic
- Existing three-page Power BI concept and dashboard screenshots
- Drill-down dimensions for month, quarter, year, country, segment, and churn

### Risks and gaps

- The notebook filter does not exclude negative prices or cancellations beyond the positive-quantity rule.
- Wholesale and individual buyers are not separated, as allowed by the BRD but potentially distorting average value.
- RFM thresholds are quintile-based rather than business-calibrated.
- No explicit retention/cohort table is saved in the workbook.
- The 90-day rule is a point-in-time classification and cannot show transition or future probability.
- The dashboard may require a refresh of source data and formal data lineage checks before operational use.
- External seasonality and promotion effects were not included, as specified by the BRD.

## <img src="Images/icons/conclusion.svg" width="26" valign="middle"/>&nbsp; 7. Final Conclusion

The business should focus first on protecting Champions, immediately recovering At Risk accounts, retaining Loyal accounts that cross the 90-day threshold, and building repeat purchase behaviour in New accounts. Geographically, the UK should receive most operational attention because of scale, while EIRE and Netherlands should receive account-level attention because of high value and high churn rates. The concentration of 68.1% of revenue in Champions confirms that a uniform marketing strategy would be inefficient.