# Dubai Real Estate Market Analytics (2018–2023)

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-150458?style=for-the-badge&logo=pandas&logoColor=white)
![Figma](https://img.shields.io/badge/Figma-F24E1E?style=for-the-badge&logo=figma&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)

> **End-to-end Business Intelligence pipeline analyzing 390K+ Dubai Land Department (DLD) real estate transactions (2018–2023) using Python ETL, PostgreSQL Star Schema modeling, 17 custom DAX measures, and an interactive 5-page Power BI dashboard.**

![Dubai Real Estate Analytics - Overview Dashboard](Assets/02_Overview.png)

---

## 1. Project Overview & Business Objective

Dubai's real estate market is one of the fastest-moving property ecosystems globally, spanning residential sales, off-plan developments, mortgages, and high-value master projects. Raw transaction records from the Dubai Land Department (DLD) contain over **1.04 million rows and 46 bilingual columns**, making direct reporting slow and error-prone.

This project transforms that raw dataset into an executive-ready analytical system designed to answer four core business questions:
* **Market Trajectory:** How have overall transaction values, deal volumes, and off-plan vs. existing property shares evolved between 2018 and 2023?
* **Geographic Intelligence:** Which Dubai communities drive the highest capital concentration, deal volume, and price per square meter?
* **Inventory & Property Mix:** What is the breakdown across residential vs. commercial usage, property sub-types, average unit sizes, and parking availability?
* **Developer & Project Performance:** How much of the market value is concentrated in registered development projects versus standalone properties?

---

## 2. Architecture & Tech Stack

```text
Raw DLD CSV (1.04M+ rows, 46 cols)
        │
        ▼
[1] Exploratory Data Analysis  ──► Jupyter Notebook (01_explore.ipynb)
        │
        ▼
[2] Python ETL & Normalization ──► Pandas Pipeline (02_clean_model.py)
        │
        ▼
[3] Relational Data Warehouse  ──► PostgreSQL Star Schema + Indexes + Continuous Date Backfill
        │
        ▼
[4] Semantic Layer & UI Design ──► Power BI Desktop + 17 DAX Measures + Custom Figma Canvases
```

| Layer | Tools & Technologies | Role in Pipeline |
| :--- | :--- | :--- |
| **EDA & ETL** | Python, Pandas, Jupyter | Schema profiling, null auditing, 2018+ filtering, deduplication, and Star Schema CSV generation |
| **Database** | PostgreSQL | Referential integrity (PK/FK constraints), performance indexing, SQL validation, and daily calendar backfill |
| **Analytics** | Power BI, DAX | Import-mode semantic model with 17 modular KPI and dynamic ranking measures |
| **UI / UX** | Figma | Custom dark/light F-pattern dashboard canvases (`Home_Page.png`, `Master_Page.png`) |

---

## 3. Data Pipeline & Star Schema Modeling

### Python ETL ([`Scripts/01_explore.ipynb`](./Scripts/01_explore.ipynb) & [`Scripts/02_clean_model.py`](./Scripts/02_clean_model.py))
* **Scope Refinement:** Profiled 1,047,965 raw records (1995–2023), dropped 14 redundant Arabic columns and sparse rental fields (99%+ null), and filtered to modern market activity (**2018–2023**, ~390K+ records).
* **Data Integrity:** Deduplicated on `transaction_id`, removed invalid zero/negative transaction values or areas, and imputed missing categorical attributes (`Not Specified`, `Standalone / No Project`, surrogate `-1` project ID) to prevent broken SQL joins.
* **Surrogate Key Generation:** Engineered normalized dimension keys (`property_key`, `trans_type_key`, `date_key`) directly in Python for fast PostgreSQL ingestion.

### PostgreSQL Data Warehouse (`SQL/`)
* **Star Schema DDL ([`SQL/01_schema.sql`](./SQL/01_schema.sql)):** Structured into 1 central fact table (`fact_transactions`) connected to 5 dimension tables (`dim_date`, `dim_area`, `dim_project`, `dim_property`, `dim_trans_type`) with strict foreign key constraints and B-tree indexes on `date_key`, `area_id`, and `trans_type_key`.
* **Business Validation ([`SQL/02_checks.sql`](./SQL/02_checks.sql)):** Pre-BI SQL queries to verify YoY transaction totals, top 10 areas by sales value, and Off-Plan vs. Existing property trends before building Power BI visuals.
* **Continuous Date Backfill ([`SQL/03_date.sql`](./SQL/03_date.sql)):** Used PostgreSQL `generate_series()` with `ON CONFLICT DO NOTHING` to fill missing non-transaction dates (weekends/holidays), ensuring an unbroken calendar table for reliable Power BI time intelligence.

---

## 4. Dashboard Pages & DAX Library

The Power BI report ([`PowerBI/Dubai_Real_Estate.pbix`](./PowerBI/Dubai_Real_Estate.pbix)) consists of **5 pages** powered by **17 structured DAX measures** documented in [`dax_measures.txt`](./dax_measures.txt):

* **Home:** Executive landing page with custom Figma navigation cards and project context.
* **Overview:** Macro market KPIs (`Total Market Value`, `Total Transactions`, `Avg Deal Price`, `Off-Plan Share %`), yearly trends, deal group breakdown, and top areas.
* **Areas:** Geographic intelligence featuring `193` active areas, an interactive Demand vs. Price Quadrant (scatter chart), active volume ranking, and a detailed Area Performance Leaderboard.
* **Properties:** Inventory mix tracking `Residential Share %`, `Parking Share %`, `Top Property Sub-Type`, and `Avg Property Size (Sq.m)`.
* **Projects:** Developer and project-level performance separating registered project value (`Project Market Value`, `Project-Backed Share %`) from standalone property deals.
* **Global UX Controls:** Synced cross-page slicers (`Year`, `Deal Group`, `Market Type`, `Property Type`) paired with a one-click **Reset Filters** bookmark button.

---

## 5. Key Business Insights

* **High Geographic Concentration:** Across **193 active areas**, the **Top 5 areas alone account for 30.47%** of total market value, led by **Marsa Dubai** (AED 81.75B | 8.22% share | 32,464 deals) and **Palm Jumeirah** (AED 68.17B | 6.86% share).
* **Volume vs. Luxury Divergence:** High-density corridors like **Marsa Dubai** and **Business Bay** (31,426 deals) dominate transaction volume, whereas **Palm Jumeirah** commands a significantly higher average deal size (AED 5.53M vs. AED 1.59M in Business Bay).
* **Post-2020 Market Surge:** Annual transaction activity scaled sharply from **49.7K deals in 2020** to **83.1K in 2021** and **121.5K in 2022**, reflecting strong post-pandemic investor demand.
* **Off-Plan Momentum:** Out of 390K+ transactions (2018–2023), **Sales** represent the majority segment (~286.7K deals), with **Off-Plan Properties** capturing over one-third of all registrations (~134.2K deals).

---

## 6. Visuals, Data Model & Walkthrough

To keep this README concise and fast-loading, the remaining dashboard screenshots, the Star Schema diagram, and the interactive video walkthrough are stored in the **[`Assets/`](./Assets)** folder:

* **Dashboard Pages:** [`01_Home.png`](./Assets/01_Home.png) · [`02_Overview.png`](./Assets/02_Overview.png) · [`03_Areas.png`](./Assets/03_Areas.png) · [`04_Properties.png`](./Assets/04_Properties.png) · [`05_Projects.png`](./Assets/05_Projects.png)
* **Star Schema Model View:** [`Assets/06_Data_Model.png`](./Assets/06_Data_Model.png)
* **Interactive Dashboard Walkthrough:** [`Assets/Recording.mov`](./Assets/Recording.mov) *(download to view full screen recording)*

---

## 7. Repository Structure

```text
Dubai-Real-Estate-Analytics/
├── Assets/                     # Final dashboard screenshots, Data Model view & video walkthrough
│   ├── 01_Home.png
│   ├── 02_Overview.png
│   ├── 03_Areas.png
│   ├── 04_Properties.png
│   ├── 05_Projects.png
│   ├── 06_Data_Model.png
│   └── Recording.mov
├── Design/                     # Custom Figma background canvases
│   ├── Home_Page.png
│   └── Master_Page.png
├── PowerBI/
│   └── Dubai_Real_Estate.pbix  # Complete 5-page Power BI report (Import Mode)
├── Scripts/
│   ├── 01_explore.ipynb        # Initial EDA, profiling & null audit
│   └── 02_clean_model.py       # Python ETL & Star Schema CSV generator
├── SQL/
│   ├── 01_schema.sql           # PostgreSQL DDL & performance indexes
│   ├── 02_checks.sql           # Analytical validation queries
│   └── 03_date.sql             # Continuous daily date dimension backfill
├── dax_measures.txt            # All 17 DAX measures organized by dashboard page
├── .gitignore                  # Excludes raw/processed CSVs, .venv & macOS artifacts
├── LICENSE                     # MIT License
└── README.md
```

---

## 8. How to Run Locally

> **Note:** Raw and processed CSV files are excluded via `.gitignore` due to file size limits. Download the public Dubai Land Department (DLD) `Transactions.csv` dataset from Dubai Pulse / Kaggle to run the full pipeline from scratch.

1. **Place Raw Data:** Save the raw dataset at `Data/Raw/Transactions.csv` inside the project root.
2. **Run Python ETL:** Install `pandas` and execute `python Scripts/02_clean_model.py` to generate the 6 Star Schema CSVs inside `Data/Processed/`.
3. **Load PostgreSQL Warehouse:** Execute `SQL/01_schema.sql`, import the 6 generated CSVs (dimensions first, then `fact_transactions`), run `SQL/03_date.sql` for continuous dates, and verify outputs with `SQL/02_checks.sql`.
4. **Open Power BI Report:** Open `PowerBI/Dubai_Real_Estate.pbix` in Power BI Desktop to explore the existing imported model, or update the PostgreSQL data source settings to point to your local database instance.

---

## 9. AI Transparency & Data Privacy Note

In the spirit of professional transparency, AI assistance was leveraged during this project strictly as a **productivity and structural copilot**—supporting code documentation, comment translation, syntax verification, and README structuring.

* **Human Ownership:** All core architectural decisions—including Star Schema design, ETL business rules, SQL data validation, DAX metric logic, Figma UI layout, and final KPI verification—were independently designed, executed, and audited by me.
* **Privacy-First Local Workflow:** **No raw datasets, database credentials, or proprietary transaction records were ever uploaded to external cloud AI tools.** All data cleaning, database ingestion, and visual rendering were executed 100% locally, demonstrating how AI can be integrated into analytics workflows responsibly without compromising client data privacy.

---

## 10. License & Connect

This project is licensed under the [MIT License](./LICENSE).

* **Author:** Shivam Kumar
* **GitHub:** [shakya-shivam](https://github.com/shakya-shivam)
* **LinkedIn:** [https://www.linkedin.com/in/shivam-kumar-data/]
