<div align="center">
  <img src="Images/readme-banner.svg" alt="IKEA Gifting customer analytics project banner" width="100%">
</div>

<div align="center">

![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)
![uv](https://img.shields.io/badge/Managed%20with-uv-6F42C1)
![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Dashboard-Power%20BI-F2C811?logo=powerbi&logoColor=black)
![Project status](https://img.shields.io/badge/Status-Analysis%20complete-2E8B57)

</div>

# IKEA Gifting Customer Analytics

## <img src="Images/icons/about.svg" width="26" valign="middle"/>&nbsp; About

This project analyzes two years of e-commerce transactions to understand customer value, purchasing behaviour, and inactivity risk. It combines SQL data preparation, Python-based RFM segmentation, and an interactive Power BI dashboard.

The analysis calculates Recency, Frequency, and Monetary value for customers, assigns six actionable segments, and flags customers with no purchase in the trailing 90 days. The dashboard supports review by time period, country, customer segment, and churn status.

For detailed findings and recommendations, see [report.md](report.md). Business definitions and requirements are documented in [IKEA Gifting BRD.docx](IKEA%20Gifting%20BRD.docx).

## <img src="Images/icons/dashboard.svg" width="26" valign="middle"/>&nbsp; Dashboard

The Power BI report has three pages: a navigation/introduction page, a business overview, and an RFM analysis view — each with slicers for month, quarter, year, country, segment, and churn status.

**Introduction**
![Dashboard introduction page](Images/dashboard_introduction_page.png)

**Business Overview — by Revenue**
![Business overview dashboard by revenue](Images/dashboard_bussiness_overview_by_revenue.png)

**Business Overview — by Customer**
![Business overview dashboard by customer](Images/dashboard_bussiness_overview_by_customer.png)

**RFM Analysis — by Segment**
![RFM analysis by segment](Images/RFM%20Analysis%20by%20segment.png)

**RFM Analysis — by Country**
![RFM analysis by country](Images/RFM%20Analysis%20by%20country.png)

Open [IKEA.pbix](IKEA.pbix) in Power BI Desktop to explore the interactive report.

## <img src="Images/icons/pipeline.svg" width="26" valign="middle"/>&nbsp; Project Pipeline

```text
Raw Data (Online Retail I/II source data)
                 │
                 ▼
Manual import through pgAdmin
                 │
                 ▼
PostgreSQL data warehouse
                 │
                 ▼
SQL data checks, combining, and deduplication
                 │
                 ▼
Python RFM scoring and 90-day churn flag
                 │
                 ▼
Power BI executive dashboard
```

The SQL workflow is documented in [Postgres QUERY.docx](Postgres%20QUERY.docx) and available as a clean, standalone script in [SQL_Queries.sql](SQL_Queries.sql). Source files currently included in this repository are CSV extracts under `Data/Raw/`; the processed transaction file and final dashboard dataset are under `Data/Processed/` and `Data/Final/`.

## <img src="Images/icons/run.svg" width="26" valign="middle"/>&nbsp; How to Run

**1. Clone the repository**

```bash
git clone https://github.com/ahmadaliccodes-ship-it/IKEA-Gifting-Customer-Analytics.git
cd IKEA
```

**2. Create and activate a virtual environment**

```bash
python -m venv venv

# Windows
venv\Scripts\activate

# macOS / Linux
source venv/bin/activate
```

**3. Install the analysis dependencies**

```bash
pip install -r requirements.txt
```

**4. Run the notebook**

```bash
jupyter lab
```

Open `Notebook/IKEA Segmentation.ipynb` and run the cells in order. The notebook reads `Data/Processed/Retail_clean.csv` and writes the dashboard dataset to `Data/Final/EcommerceDashboardData.xlsx`.

The notebook and dashboard are analysis artifacts rather than a single automated end-to-end application. PostgreSQL and pgAdmin are used for the manual database import and SQL preparation, and Power BI Desktop is needed to open and interact with the `.pbix` report.

## <img src="Images/icons/structure.svg" width="26" valign="middle"/>&nbsp; Repository Structure

```text
.
├── Data/
│   ├── Raw/                     # Original Online Retail II source extracts
│   ├── Processed/               # Cleaned transaction data
│   └── Final/                   # Dashboard-ready data
├── Images/
│   ├── icons/                   # Custom section icons used in README.md / report.md
│   ├── dashboard_bussiness_overview_by_customer.png
│   ├── dashboard_bussiness_overview_by_revenue.png
│   ├── dashboard_introduction_page.png
│   ├── readme-banner.svg
│   ├── RFM Analysis by country.png
│   └── RFM Analysis by segment.png
├── Notebook/
│   └── IKEA Segmentation.ipynb  # RFM calculations and segment assignment
├── IKEA Gifting BRD.docx        # Business requirements
├── IKEA.pbix                    # Interactive Power BI dashboard
├── SQL_Queries.sql              # PostgreSQL queries, presented as a standalone script
├── report.md                    # Analysis findings and recommendations
└── README.md
```

## <img src="Images/icons/segments.svg" width="26" valign="middle"/>&nbsp; Customer Segments

| Segment | Summary |
|---|---|
| Champions | Recent, frequent, high-value customers |
| Loyal | Consistent customers with moderate-to-high value |
| At Risk | Previously engaged customers with declining recency |
| New | Recent customers with limited purchase history |
| Needs Attention | Moderately recent customers with low frequency |
| Lost | Customers with extended inactivity |

Churn is flagged using a fixed 90-day inactivity threshold. It is a historical business rule, not a predictive churn probability.

## <img src="Images/icons/notes.svg" width="26" valign="middle"/>&nbsp; Data and Notes

The analysis uses the Online Retail II transaction history covering December 2009 through December 2011. The dashboard-ready workbook contains customer and transaction measures, RFM scores, segment assignments, and the churn flag.

Wholesale and individual buyers are not separated in the available analysis. The results are historical and do not account for promotional calendars or other external drivers. See [report.md](report.md) for methodology, KPI findings, and interpretation notes.