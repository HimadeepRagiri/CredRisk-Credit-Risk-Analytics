<div align="center">

# CredRisk — Credit Risk Analytics

### An end-to-end credit portfolio analytics project built with Microsoft Fabric, Power BI, Excel and SQL

**Medallion data engineering · Lakehouse & Warehouse · Financial risk
analysis · Interactive BI · Illustrative ECL scenarios**

</div>

------------------------------------------------------------------------

## Table of contents

- [Project overview](#project-overview)
- [Business objectives](#business-objectives)
- [Project highlights](#project-highlights)
- [Architecture](#architecture)
- [Technology stack](#technology-stack)
- [Dataset](#dataset)
- [Microsoft Fabric implementation](#microsoft-fabric-implementation)
  - [Fabric workspace and resources](#fabric-workspace-and-resources)
  - [Bronze layer](#1-bronze-layer--source-ingestion)
  - [Silver layer](#2-silver-layer--cleaning-enrichment-and-applicant-level-aggregation)
  - [Gold layer](#3-gold-layer--analytical-tables-and-reporting-outputs)
  - [Lakehouse-to-Warehouse pipeline](#4-lakehouse-to-warehouse-data-pipeline)
  - [Fabric Warehouse](#5-fabric-warehouse)
  - [Warehouse SQL analytics](#6-warehouse-sql-analytics)
- [Power BI report](#power-bi-report)
- [Excel analysis workbook](#excel-analysis-workbook)
- [Key analytical definitions](#key-analytical-definitions)
- [Illustrative ECL methodology](#illustrative-ecl-methodology)
- [Repository structure](#repository-structure)
- [Reproducing the project](#reproducing-the-project)
- [Validation and automated checks](#validation-and-automated-checks)
- [Results snapshot](#results-snapshot)
- [Limitations and responsible
  interpretation](#limitations-and-responsible-interpretation)

------------------------------------------------------------------------

## Project overview

CredRisk is an end-to-end credit risk analytics project built around the
**Home Credit Default Risk** dataset. It demonstrates how raw borrower
and credit-history data can be ingested, transformed into an
analytics-ready data model, stored in a cloud data warehouse, and
consumed through financial analysis and business intelligence reports.

The central implementation is **Microsoft Fabric**. Fabric is used for
the Lakehouse-based data engineering workflow, the Bronze–Silver–Gold
Medallion Architecture, and the analytical Warehouse. The resulting Gold
data is used by a three-page Power BI report and an Excel analysis
workbook.

The project focuses on portfolio monitoring and descriptive risk
analysis: applicant outcomes, credit-burden segmentation, borrower
characteristics, bureau exposure, previous application behaviour, and
illustrative expected credit loss (ECL) scenarios.

> **Analytical scope:** this project analyses observed
> payment-difficulty labels and portfolio characteristics. It does not
> build or validate a production credit-scoring model, and its ECL
> scenarios are illustrative rather than regulatory calculations.

## Business objectives

The project is designed to answer questions such as:

- How large is the applicant portfolio, and how are observed
  payment-difficulty outcomes distributed?
- How do applicant counts and observed outcomes vary across
  credit-burden tiers?
- How do income, requested credit, annuity, age and employment
  characteristics vary across borrower groups?
- What does the available bureau history indicate about reported credit,
  debt and overdue balances?
- What does previous application history show about approval and refusal
  behaviour?
- How would portfolio-level exposure estimates change under a set of
  explicitly hypothetical PD, LGD and EAD assumptions?

The analysis is intended to demonstrate a practical workflow for a data
analyst or financial data analyst: data preparation, data modelling, SQL
analysis, KPI development, dashboard design and clear communication of
methodology.

## Project highlights

| Area                 | Implementation                                                    |
|:---------------------|:------------------------------------------------------------------|
| Data source          | Home Credit Default Risk dataset                                  |
| Data platform        | Microsoft Fabric                                                  |
| Data architecture    | Bronze–Silver–Gold Medallion Architecture                         |
| Processing           | Fabric notebooks with PySpark                                     |
| Storage              | Fabric Lakehouse using Delta tables                               |
| Data warehouse       | Fabric Warehouse                                                  |
| SQL analytics        | Warehouse views, validation queries and business analysis queries |
| BI reporting         | Three-page Power BI report                                        |
| Spreadsheet analysis | Excel portfolio dashboard, segment analysis and ECL scenarios     |
| Local code quality   | Python validation utilities and pytest unit tests                 |
| CI                   | GitHub Actions for automated tests and Python compilation         |

## Architecture

The high-level flow is:

```mermaid
flowchart TD
    A["Home Credit Default Risk<br/>CSV source files"] --> B["Microsoft Fabric workspace"]
    B --> C["CredRisk Lakehouse<br/>Bronze Delta tables"]
    C --> D["Silver transformation stage<br/>Cleaning, type conversion,<br/>feature engineering and aggregation"]
    D --> E["Gold Lakehouse tables<br/>Dimensions, fact summaries,<br/>portfolio mart and aggregates"]
    E --> P["Data Factory pipeline<br/>8 Copy Data activities"]
    P --> F["CredRisk Warehouse<br/>Gold tables and SQL views"]
    F --> G["Power BI<br/>Three-page interactive report"]
    E --> H["Gold aggregate CSV exports"]
    H --> I["Excel<br/>Portfolio dashboard and ECL analysis"]
```

### Data transformation flow

``` mermaid
flowchart LR
    subgraph Source["Source data"]
        A["application_train.csv"]
        B["bureau.csv"]
        C["previous_application.csv"]
    end

    subgraph Bronze["Bronze — raw ingestion"]
        D["bronze_application_train"]
        E["bronze_bureau"]
        F["bronze_previous_application"]
    end

    subgraph Silver["Silver — cleaned and aggregated"]
        G["Applicant attributes and ratios"]
        H["Bureau history by applicant"]
        I["Previous applications by applicant"]
        J["Applicant-level joined dataset"]
    end

    subgraph Gold["Gold — consumption layer"]
        K["gold_dim_applicant"]
        L["gold_fact_application"]
        M["gold_fact_bureau_summary"]
        N["gold_fact_previous_summary"]
        O["gold_credit_risk_mart"]
        P["gold_portfolio_kpis"]
        Q["gold_risk_segment_summary"]
        R["gold_data_quality_report"]
    end

    A --> D
    B --> E
    C --> F
    D --> G
    E --> H
    F --> I
    G --> J
    H --> J
    I --> J
    J --> K
    J --> L
    J --> M
    J --> N
    J --> O
    O --> P
    O --> Q
    J --> R
```

## Technology stack

- **Microsoft Fabric** — cloud analytics platform hosting the Lakehouse,
  Warehouse, notebooks and data pipeline.
- **PySpark** — distributed data processing and transformations in
  Fabric notebooks.
- **Delta Lake** — table storage for the Lakehouse layers.
- **SQL** — analytical views and portfolio/risk queries in the
  Warehouse.
- **Power BI Desktop** — interactive reporting and DAX-based measures.
- **Microsoft Excel** — KPI presentation, segment analysis, charts and
  scenario calculations.
- **Python** — local input validation and automated tests.
- **Pandas** — local CSV inspection and validation.
- **pytest** — unit testing.
- **GitHub Actions** — continuous integration for tests and compilation.

## Dataset

The project uses the **Home Credit Default Risk** dataset from the
Kaggle competition.

**Source:** [Home Credit Default Risk —
Kaggle](https://www.kaggle.com/competitions/home-credit-default-risk/data)

The Fabric ingestion workflow uses three source files:

| File                       | Role in the project                                            |
|:---------------------------|:---------------------------------------------------------------|
| `application_train.csv`    | Main applicant/application attributes and the `TARGET` outcome |
| `bureau.csv`               | Applicants’ reported external credit history                   |
| `previous_application.csv` | Applicants’ previous Home Credit application history           |

The main application file provides the applicant-level population.
Bureau and previous-application records are first aggregated to
applicant level and then joined to the main application data. This
avoids multiplying applicant rows when joining one-to-many history
tables.

### Obtaining the data

The raw dataset is not committed to this repository. Download the
required files from the Kaggle competition data page and place them in:

``` text
data/
└── source/
    └── home_credit/
        ├── application_train.csv
        ├── bureau.csv
        └── previous_application.csv
```

The `/data/source/home_credit/` directory is excluded by `.gitignore` so
that large source files and downloaded data are not accidentally
committed.

## Microsoft Fabric implementation

Microsoft Fabric is the central data engineering platform in CredRisk. It hosts the source-data Lakehouse, the PySpark notebooks used to prepare the analytical data, the data pipeline that moves Gold outputs into the Warehouse, and the SQL layer used for portfolio analysis.

The Fabric implementation is organised around four connected capabilities:

1. **Lakehouse ingestion and storage** for the original source data and Delta tables.
2. **Notebook-based transformation** to clean applicant data, aggregate credit history and build the Gold analytical outputs.
3. **Data Factory orchestration and movement** to copy the Gold tables from the Lakehouse into the Warehouse.
4. **Warehouse SQL analytics** to expose reusable views and support portfolio-level analysis.

### Fabric workspace and resources

The project is organised in a Fabric workspace named `CredRisk_Workspace`. The workspace contains the Lakehouse, Warehouse, two notebooks and the Lakehouse-to-Warehouse pipeline.

| Fabric item | Role |
|---|---|
| `CredRiskLakehouse` | Stores the uploaded source files and the Bronze and Gold Delta tables. |
| `01_bronze_ingestion` | Reads the three source CSVs and creates the Bronze Delta tables. |
| `02_silver_gold_build` | Cleans and enriches the Bronze data, builds applicant-level summaries and writes the Gold outputs. |
| `pl_copy_gold_to_warehouse` | Copies the eight Gold tables from the Lakehouse into the Warehouse. |
| `CredRiskWarehouse` | Stores the Gold tables in the `dbo` schema and provides the SQL analytics layer. |

![Microsoft Fabric workspace showing the CredRisk project resources](screenshots/fabric/01_fabric_workspace.png)

*The workspace view shows the Fabric resources used by the implementation, including the Lakehouse, Warehouse, notebooks and data pipeline.*

### 1. Bronze layer — source ingestion

**Notebook:** `fabric/notebooks/01_bronze_ingestion.ipynb`  
**Source location in the Lakehouse:** `Files/source/home_credit/`

The first notebook ingests the three source files:

- `application_train.csv`
- `bureau.csv`
- `previous_application.csv`

The notebook uses Spark's CSV reader with the header enabled and schema inference disabled. Source values are initially retained as strings so that type conversion and interpretation happen explicitly during the transformation stage, rather than relying on automatic inference at ingestion time.

Each source is written as a Delta table using overwrite mode:

| Source file | Bronze Delta table |
|---|---|
| `application_train.csv` | `bronze_application_train` |
| `bureau.csv` | `bronze_bureau` |
| `previous_application.csv` | `bronze_previous_application` |

The notebook records the source file name, generated table name, row count and column count. It then queries each Bronze table to confirm that the data has been written and is accessible through Spark.

### 2. Silver layer — cleaning, enrichment and applicant-level aggregation

**Notebook:** `fabric/notebooks/02_silver_gold_build.ipynb`

The second notebook reads the Bronze tables and performs the transformation work required to produce the Gold model. The Silver stage is implemented as the cleaning and transformation process inside this notebook; the current implementation does not persist a separate collection of tables named `silver_*`. The transformed applicant-level data and its analytical outputs are persisted as Gold Delta tables.

#### Application data preparation

The notebook validates required application columns and checks that `SK_ID_CURR` is unique in the source application table. It then selects the fields needed for the reporting mart and converts selected fields to numeric types.

The applicant-level derived fields include:

- `AGE_YEARS`, calculated from `DAYS_BIRTH`.
- `EMPLOYMENT_YEARS`, calculated from `DAYS_EMPLOYED` after handling the dataset's special sentinel value `365243` as missing employment duration.
- `CREDIT_TO_INCOME_RATIO`, calculated where annual income is positive.
- `ANNUITY_TO_INCOME_RATIO`, calculated where annual income is positive.

#### Bureau history aggregation

The source `bureau` table contains multiple external credit records for an applicant. The notebook aggregates these records by `SK_ID_CURR` before joining them to the application population.

The applicant-level bureau summary includes:

- Total distinct bureau accounts.
- Active and closed account counts.
- Total bureau overdue amount.
- Total reported bureau debt.
- Total reported bureau credit.
- Debt-to-credit ratio where reported credit is positive.
- Most recent bureau-credit timing indicator.
- Maximum recorded days overdue.

#### Previous application aggregation

The source `previous_application` table can also contain multiple records per current applicant. It is aggregated separately by `SK_ID_CURR` to produce:

- Total previous application count.
- Approved, refused and cancelled application counts.
- Previous approval rate.
- Average previous application amount.
- Average approved credit amount.
- Average previous annuity.

#### Join strategy and grain control

The bureau and previous-application summaries are each reduced to one row per applicant before they are joined to the main application dataset. This is a key modelling decision: directly joining both one-to-many history tables to the application table before aggregation could multiply applicant rows and inflate amounts and counts.

After the joins, missing history counts are set to zero when no matching history record exists. Numeric history measures remain subject to their underlying availability and are not treated as universally interchangeable with missing values.

#### Credit-burden segmentation

The notebook derives `CREDIT_BURDEN_TIER` using the credit-to-income ratio:

| Tier | Credit-to-income ratio |
|---|---:|
| Low | ≤ 2.0 |
| Moderate | > 2.0 and ≤ 4.0 |
| High | > 4.0 |
| Unknown | Ratio cannot be calculated |

These thresholds are project-defined descriptive segments, not externally validated lending grades or regulatory risk categories.

### 3. Gold layer — analytical tables and reporting outputs

The notebook persists the applicant dimension, application and history fact summaries, the flattened reporting mart, portfolio aggregates and a data-quality report as Delta tables in `CredRiskLakehouse`.

| Gold table | Grain / purpose |
|---|---|
| `gold_dim_applicant` | One row per applicant with demographic, education, income-type, housing, vehicle, age and employment attributes. |
| `gold_fact_application` | One row per applicant with the current application outcome, income, credit, annuity and derived ratios. |
| `gold_fact_bureau_summary` | One row per applicant summarising external bureau accounts, debt, credit and overdue amounts. |
| `gold_fact_previous_summary` | One row per applicant summarising previous application counts, outcomes and amounts. |
| `gold_credit_risk_mart` | Flattened applicant-level analytical mart for Power BI and Warehouse reporting. |
| `gold_risk_segment_summary` | Aggregate metrics grouped by `CREDIT_BURDEN_TIER`. |
| `gold_portfolio_kpis` | Portfolio-wide applicant, outcome and financial KPIs. |
| `gold_data_quality_report` | Data-quality observations and check statuses generated during the Gold build. |

The flattened `gold_credit_risk_mart` contains the main applicant attributes, `TARGET`, application financial measures, borrower ratios, bureau summaries, previous-application summaries, history indicators and the credit-burden tier. Its intended grain is one row per current applicant/application.

The Gold build also creates two compact aggregate CSV exports for the Excel workbook:

- `Files/exports/portfolio_kpis/` — portfolio-level KPI export.
- `Files/exports/risk_segment_summary/` — credit-burden segment summary export.

The corresponding CSV snapshots included in this repository are `data/exports/gold_portfolio_kpis.csv` and `data/exports/gold_risk_segment_summary.csv`.

#### Data-quality checks

The notebook creates `gold_data_quality_report` with checks and observations covering:

- Application row count and distinct applicant count.
- Duplicate applicant keys in the source application table.
- Null or invalid `TARGET` values outside the expected binary domain.
- Negative requested-credit and income values for review.
- Bureau and previous-application applicant keys not present in the application population.
- Gold mart row count and applicant-key uniqueness.

Critical failures, including duplicate application keys and invalid target labels, stop the Gold build. Review-level conditions are recorded in the quality report for interpretation.

![CredRisk Lakehouse tables showing Bronze and Gold outputs](screenshots/fabric/02_fabric_lakehouse_layers.png)

*The Lakehouse explorer shows the persisted Bronze source tables and Gold analytical outputs. The cleaning and aggregation steps that prepare these outputs are performed by the Silver transformation stage in Notebook 02.*

### 4. Lakehouse-to-Warehouse data pipeline

**Pipeline:** `pl_copy_gold_to_warehouse`

After the Gold tables are created in the Lakehouse, a Fabric Data Factory pipeline moves them into `CredRiskWarehouse`. The pipeline contains eight Copy Data activities, one for each Gold table:

1. `gold_dim_applicant`
2. `gold_fact_application`
3. `gold_fact_bureau_summary`
4. `gold_fact_previous_summary`
5. `gold_credit_risk_mart`
6. `gold_risk_segment_summary`
7. `gold_portfolio_kpis`
8. `gold_data_quality_report`

Each activity uses the Lakehouse table as its source and a corresponding Warehouse table in the `dbo` schema as its destination. The pipeline run shown below records successful completion of the copy activities.

![Fabric Data Factory pipeline showing successful Copy Data activities](screenshots/fabric/03_fabric_pipeline_execution.png)

*The pipeline execution view shows the eight table-copy activities and their successful run statuses.*

### 5. Fabric Warehouse

**Warehouse:** `CredRiskWarehouse`

The Warehouse provides a relational SQL layer over the Gold data. The eight Gold tables are copied into the Warehouse under the `dbo` schema, allowing the reporting and analysis layer to query the prepared data using T-SQL.

The Warehouse contains the same principal Gold entities and aggregate tables created by the Lakehouse transformation notebook. It also contains the SQL views used for reusable portfolio and risk reporting.

![CredRisk Warehouse showing Gold tables and analytical views](screenshots/fabric/04_fabric_warehouse_tables.png)

*The Warehouse Explorer shows the Gold tables under `dbo` and the analytical views created for reporting.*

### 6. Warehouse SQL analytics

The SQL source files are stored in `sql/warehouse/` and are intended to be executed in the Fabric Warehouse SQL query editor after the Gold tables have been copied.

| SQL file | Analytical purpose |
|---|---|
| `01_create_analytics_views.sql` | Creates reusable views for portfolio overview, credit-burden performance and bureau risk indicators. |
| `02_validation_queries.sql` | Queries applicant-key uniqueness, target distribution, segment outcomes, bureau overdue exposure and missing-value patterns. |
| `03_business_analysis_queries.sql` | Performs segmented analysis by credit burden and education, credit-to-income quartiles, overdue-balance ranking, previous-application analysis and reconciliation. |

The first script creates these reporting views:

- `dbo.vw_portfolio_overview`
- `dbo.vw_credit_burden_performance`
- `dbo.vw_bureau_risk_indicators`

The analysis scripts demonstrate SQL techniques including `GROUP BY`, conditional aggregation with `CASE`, common table expressions (CTEs), window functions such as `NTILE`, ranking with `ROW_NUMBER`, safe division with `NULLIF`, explicit type conversion and reconciliation between Gold tables.

![Fabric Warehouse SQL query and results](screenshots/fabric/05_fabric_sql_analysis.png)

*The SQL editor screenshot shows an executed analytical query alongside its result grid, demonstrating query execution against the Fabric Warehouse.*

## Power BI report

**Report:** `powerbi/CredRisk_Credit_Risk_Analytics.pbix`  
**PDF export:** `powerbi/CredRisk_Credit_Risk_Analytics_Report.pdf`

The Power BI report contains three pages. It connects to the Fabric
Warehouse Gold reporting data and uses DAX measures for portfolio KPIs
and scenario calculations.

### Page 1 — Portfolio Overview

<figure>
<img src="screenshots/powerbi/06_powerbi_portfolio_overview.png"
alt="Power BI — Portfolio Overview" />
<figcaption aria-hidden="true">Power BI — Portfolio
Overview</figcaption>
</figure>

This page provides a high-level view of the applicant portfolio,
including:

- Total applicants.
- Applicants with payment difficulties.
- Observed payment-difficulty rate.
- Total requested credit.
- Average annual income.
- Applicant outcome distribution.
- Observed outcome rate by credit-burden tier.
- Applicant distribution by income type.
- Annual income versus requested credit.
- Slicers for gender, education, income type and credit-burden tier.

The outcome rate is a descriptive rate based on the dataset’s `TARGET`
label. It is not a calibrated probability of default.

### Page 2 — Borrower & Credit Profile

<figure>
<img src="screenshots/powerbi/07_powerbi_borrower_profile.png"
alt="Power BI — Borrower and Credit Profile" />
<figcaption aria-hidden="true">Power BI — Borrower and Credit
Profile</figcaption>
</figure>

This page explores borrower characteristics and available credit-history
information:

- Bureau overdue amount by credit-burden tier.
- Average bureau account count by income type.
- Reported bureau debt versus reported bureau credit.
- Previous application approval rate by income type.
- Applicant age distribution.
- Annuity-to-income ratio by education.

Bureau and previous-application indicators are based on the history
available in the source files. The approval-rate visual summarises
borrower-level previous-application approval rates.

### Page 3 — Illustrative ECL Scenario Analysis

<figure>
<img src="screenshots/powerbi/08_powerbi_ecl_analysis.png"
alt="Power BI — Illustrative ECL Scenario Analysis" />
<figcaption aria-hidden="true">Power BI — Illustrative ECL Scenario
Analysis</figcaption>
</figure>

This page compares hypothetical ECL scenarios using the portfolio’s
requested-credit amount as an exposure proxy.

It includes:

- Weighted illustrative ECL.
- Optimistic, base and stress scenario ECL cards.
- ECL comparison by scenario.
- Weighted illustrative ECL by income type.
- Scenario assumption and calculated-ECL table.
- A visible methodology limitation notice.

The scenario inputs are assumptions, not estimates trained or calibrated
from the observed `TARGET` outcome.

## Excel analysis workbook

**Workbook:** `excel/CredRisk_Portfolio_Analysis.xlsx`

The Excel workbook provides a spreadsheet-based view of portfolio KPIs,
credit-burden segments and illustrative ECL calculations. It uses the
curated Gold aggregate exports included in the repository.

### Portfolio dashboard

<figure>
<img src="screenshots/excel/09_excel_portfolio_dashboard.png"
alt="Excel — Portfolio Dashboard" />
<figcaption aria-hidden="true">Excel — Portfolio Dashboard</figcaption>
</figure>

The dashboard presents the main portfolio KPIs and charts for:

- Applicant counts by credit-burden tier.
- Observed payment-difficulty rate by credit-burden tier.
- Illustrative ECL by scenario.

### ECL scenario analysis

<figure>
<img src="screenshots/excel/10_excel_ecl_scenario_analysis.png"
alt="Excel — ECL Scenario Analysis" />
<figcaption aria-hidden="true">Excel — ECL Scenario
Analysis</figcaption>
</figure>

The scenario worksheet shows the assumptions and calculations for each
scenario, including:

- Scenario weight.
- Assumed 12-month PD.
- Assumed LGD.
- Requested credit used as an EAD proxy.
- EAD proxy factor.
- Scenario ECL.
- Weighted ECL.
- Scenario ECL rate.

### Workbook worksheets

| Worksheet          | Purpose                                                          |
|:-------------------|:-----------------------------------------------------------------|
| `Read_Me`          | Workbook purpose, data source, definitions and scope limitations |
| `Portfolio_Inputs` | Portfolio-level metrics linked to the KPI export                 |
| `ECL_Assumptions`  | Editable scenario weights, PD, LGD and EAD proxy factors         |
| `ECL_Scenarios`    | Scenario-level and weighted ECL calculations                     |
| `KPI_Export`       | Portfolio KPI aggregate imported from the Gold export            |
| `Risk_Segments`    | Credit-burden segment aggregate imported from the Gold export    |
| `Segment_Pivot`    | Formula-driven segment comparison summary and charts             |
| `Dashboard`        | Portfolio KPI cards and analytical charts                        |

`Segment_Pivot` is a formula-driven summary worksheet; it is not a
native Excel PivotTable.

## Key analytical definitions

| Metric / field                     | Definition                                                                                                              |
|:-----------------------------------|:------------------------------------------------------------------------------------------------------------------------|
| `SK_ID_CURR`                       | Applicant identifier                                                                                                    |
| `TARGET`                           | Binary outcome label in the application training data                                                                   |
| `TARGET = 1`                       | Applicant recorded with a payment-difficulty outcome                                                                    |
| `TARGET = 0`                       | Applicant recorded without the payment-difficulty outcome                                                               |
| Observed payment-difficulty rate   | Share of applicants with `TARGET = 1` in the analysed population                                                        |
| Credit-to-income ratio             | Requested credit divided by annual income, where income is positive                                                     |
| Annuity-to-income ratio            | Annuity divided by annual income, where income is positive                                                              |
| Bureau overdue amount              | Aggregated overdue amount reported in the available bureau records                                                      |
| Previous application approval rate | Approved previous applications divided by all previous applications for an applicant, where the denominator is positive |

The Home Credit competition describes `TARGET` as a repayment outcome
label associated with payment difficulties over the observation period.
In this project it is presented as an **observed two-year
payment-difficulty outcome**, not as a 12-month PD estimate.

## Illustrative ECL methodology

The project includes an educational scenario calculation to demonstrate
how PD, LGD and an exposure amount can be combined in an
expected-loss-style calculation.

### Scenario assumptions

| Scenario   | Weight | Assumed 12M PD | Assumed LGD | EAD proxy factor |
|:-----------|-------:|---------------:|------------:|-----------------:|
| Optimistic |    20% |           1.0% |         40% |              95% |
| Base       |    60% |           2.0% |         45% |             100% |
| Stress     |    20% |           4.0% |         55% |             105% |

The scenario weights sum to 100%.

### Calculation

For each scenario:

``` text
Scenario ECL = Requested Credit × EAD Proxy Factor × Assumed PD × Assumed LGD

Weighted Scenario ECL = Scenario ECL × Scenario Weight

Weighted Illustrative ECL = Sum of Weighted Scenario ECL across scenarios
```

The calculation is applied to portfolio requested credit as a proxy
exposure amount. It is intended to demonstrate scenario mechanics and
sensitivity to assumptions.

**This is not an IFRS 9-compliant ECL calculation.** The scenario PD,
LGD, weights and EAD conversion factors are hypothetical. Requested
credit is not the same as outstanding exposure at a reporting date. The
project does not implement the complete requirements for staging,
lifetime expected credit losses, forward-looking probability-weighted
macroeconomic scenarios, discounting or a validated regulatory model.

## Repository structure

``` text
CredRisk/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── data/
│   ├── exports/
│   │   ├── gold_portfolio_kpis.csv
│   │   └── gold_risk_segment_summary.csv
│   └── source/
│       └── home_credit/                 # Downloaded source CSVs (not committed)
│
├── excel/
│   └── CredRisk_Portfolio_Analysis.xlsx
│
├── fabric/
│   └── notebooks/
│       ├── 01_bronze_ingestion.ipynb
│       └── 02_silver_gold_build.ipynb
│
├── powerbi/
│   ├── CredRisk_Credit_Risk_Analytics.pbix
│   └── CredRisk_Credit_Risk_Analytics_Report.pdf
│
├── screenshots/
│   ├── excel/
│   │   ├── 09_excel_portfolio_dashboard.png
│   │   └── 10_excel_ecl_scenario_analysis.png
│   ├── fabric/
│   │   ├── 01_fabric_workspace.png
│   │   ├── 02_fabric_lakehouse_layers.png
│   │   ├── 03_fabric_pipeline_execution.png
│   │   ├── 04_fabric_warehouse_tables.png
│   │   └── 05_fabric_sql_analysis.png
│   └── powerbi/
│       ├── 06_powerbi_portfolio_overview.png
│       ├── 07_powerbi_borrower_profile.png
│       └── 08_powerbi_ecl_analysis.png
│
├── scripts/
│   └── validate_local_data.py
│
├── sql/
│   └── warehouse/
│       ├── 01_create_analytics_views.sql
│       ├── 02_validation_queries.sql
│       └── 03_business_analysis_queries.sql
│
├── src/
│   └── credrisk/
│       ├── __init__.py
│       ├── data_contract.py
│       └── validation.py
│
├── tests/
│   └── test_validation.py
│
├── .gitignore
├── README.md
└── requirements.txt
```

## Reproducing the project

### 1. Clone the repository

``` bash
git clone <your-repository-url>
cd CredRisk
```

### 2. Download and place the source data

Download the three required CSV files from the [Kaggle competition data
page](https://www.kaggle.com/competitions/home-credit-default-risk/data)
and place them in:

``` text
data/source/home_credit/
```

The required filenames are:

``` text
application_train.csv
bureau.csv
previous_application.csv
```

### 3. Set up the local Python environment

Python 3.13 is used by the GitHub Actions workflow.

``` bash
python -m venv .venv
```

Activate the environment:

**Windows PowerShell**

``` powershell
.venv\Scripts\Activate.ps1
```

**macOS / Linux**

``` bash
source .venv/bin/activate
```

Install the project dependencies:

``` bash
python -m pip install --upgrade pip
pip install -r requirements.txt
```

### 4. Validate the local source files

Run:

``` bash
python scripts/validate_local_data.py
```

The script checks whether the three expected CSV files exist and whether
their headers contain the required columns. It also reads a sample of up
to 100,000 rows to inspect key fields and the target values.

This is a lightweight structural check, not a full profiling or
data-quality audit.

### 5. Run the automated tests

``` bash
PYTHONPATH=src pytest -q
```

On Windows PowerShell:

``` powershell
$env:PYTHONPATH = "src"
pytest -q
```

### 6. Run the Fabric workflow

The Fabric notebooks are provided in `fabric/notebooks/`. In the Fabric
workspace, configure the Lakehouse source files under
`Files/source/home_credit/`, then run the notebooks in order:

1.  `01_bronze_ingestion.ipynb`
2.  `02_silver_gold_build.ipynb`

The ingestion notebook creates the Bronze tables. The transformation
notebook builds the Silver-derived applicant-level data and Gold
outputs.

The project workspace also contains the Fabric Lakehouse, Warehouse and
data pipeline used for the demonstrated implementation. Those cloud
workspace items are managed in Microsoft Fabric; the repository contains
the notebook source and Warehouse SQL scripts rather than a complete
export of every Fabric workspace item’s deployment definition.

### 7. Create / refresh the Warehouse analytical layer

Use the Fabric Warehouse and run the SQL in
`sql/warehouse/01_create_analytics_views.sql` to create the analytical
views after the required Gold tables are available.

The other SQL files contain validation and business-analysis query
examples.

### 8. Open the BI deliverables

- Open `powerbi/CredRisk_Credit_Risk_Analytics.pbix` in Power BI
  Desktop. The report is configured for the project’s Fabric Warehouse
  environment; access requires the relevant Fabric permissions and a
  valid connection.
- Open `excel/CredRisk_Portfolio_Analysis.xlsx` in Microsoft Excel. The
  workbook contains the portfolio and segment aggregate data used in the
  analysis.

The included Power BI PDF is a static report export. The PBIX is the
interactive Power BI Desktop deliverable.

## Validation and automated checks

The repository includes several levels of validation:

### Local data validation

`src/credrisk/validation.py` contains reusable checks for:

- Required source files and columns.
- Sample applicant-key null counts.
- Sample target values and observed target rate.
- Applicant-key nulls and duplicates in an application DataFrame.
- Valid binary target values.
- Negative values in selected monetary columns.

Run the local input check with:

``` bash
python scripts/validate_local_data.py
```

### Unit tests

`tests/test_validation.py` covers the application-frame validation
logic, including:

- A valid sample application frame.
- Duplicate applicant identifiers.
- Invalid target labels.

Run:

``` bash
PYTHONPATH=src pytest -q
```

### Continuous integration

The GitHub Actions workflow at `.github/workflows/ci.yml` runs on pushes
to `main` or `master`, pull requests and manual workflow dispatch.

It:

1.  Checks out the repository.
2.  Sets up Python 3.13.
3.  Installs `requirements.txt`.
4.  Runs pytest.
5.  Compiles the Python source and scripts.

The workflow validates the local Python code. It does not deploy Fabric
resources, refresh the Warehouse, or publish Power BI and Excel reports.

## Results snapshot

The included Gold aggregate exports represent a portfolio of **307,511
applicants**.

| Portfolio metric                 |             Included output |
|:---------------------------------|----------------------------:|
| Total applicants                 |                     307,511 |
| Applicants with `TARGET = 1`     |                      24,825 |
| Observed payment-difficulty rate |                       8.07% |
| Total requested credit           | 184.21 billion source units |
| Average requested credit         |        599,026 source units |
| Average annual income            |        168,798 source units |
| Total bureau overdue amount      |  58.77 million source units |

The observed outcome rate is calculated as:

``` text
Applicants with TARGET = 1 / Total applicants
```

The monetary denomination is not established in the supplied workbook
and exports, so monetary values are described as **source units** rather
than being labelled as a specific currency.

## Limitations and responsible interpretation

- **Observed outcome is not a modelled PD.** `TARGET` is a historical
  binary outcome label. The observed rate should not be interpreted as a
  calibrated 12-month probability of default.
- **The source population is the training extract.** Results describe
  the supplied Home Credit training data and should not be treated as a
  current live lending portfolio.
- **History availability is limited by the supplied files.** Bureau and
  previous-application indicators reflect the records present in the
  source dataset.
- **Credit-burden tiers are analytical segments.** The thresholds are
  project-defined and are not a validated credit policy.
- **ECL scenarios are hypothetical.** PD, LGD, scenario weights and EAD
  proxy factors are illustrative assumptions.
- **Requested credit is an exposure proxy.** It is not reporting-date
  outstanding EAD.
- **No currency is inferred.** Monetary figures retain the source
  dataset’s units.
- **No production credit decisioning is performed.** The project is an
  analytics and portfolio-monitoring demonstration, not a lending
  decision system or regulatory risk model.

------------------------------------------------------------------------

<div align="center">

**CredRisk — Credit Risk Analytics**  
*Microsoft Fabric · PySpark · SQL · Power BI · Excel*

</div>
