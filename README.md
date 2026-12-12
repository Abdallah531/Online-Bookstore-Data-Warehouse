# Online Bookstore – Data Warehouse & Business Intelligence

An end-to-end Data Engineering and Business Intelligence project built around an Online Bookstore database. The project demonstrates data integration, ETL development, dimensional modeling, data warehousing, semantic modeling, and interactive reporting using both **On-Premises SQL Server** and **Microsoft Fabric**.

Both implementations use the same Azure SQL Database as their source.

## Training Context

This project was developed as part of the **Data Engineering Track at GBG Academy**, providing hands-on experience in building end-to-end data engineering and business intelligence solutions.

The implementation covers both On-Premises and Cloud architectures, applying practical concepts in ETL development, data warehousing, dimensional modeling, and data visualization.

## Project Overview

The project transforms operational bookstore data into structured, analytics-ready data to support business reporting and analysis.

It includes two implementations:

- **On-Premises:** SQL Server, SSIS, SSAS Tabular, and Power BI.
- **Cloud:** Microsoft Fabric using Data Pipelines, Lakehouses, PySpark Notebooks, Warehouse, and Power BI.

## Design Decisions

- **Fully incremental pipeline:** source tables are fully scanned on each ODS load to detect new, updated, and deleted records. Only detected changes are propagated to the staging and warehouse layers.
- **Change tracking:** the `IsNew` flag marks new (1), updated (2), and deleted (3) records across ODS and STG, and is reset to 0 after successful processing.
- **ODS as a persistent landing layer:** source data is retained between runs, with no truncation.
- **Surrogate key preservation:** existing surrogate keys are kept during incremental loads, and new keys are generated only for new dimension members.
- **Soft deletes:** deleted records stay in the warehouse and are flagged with `IsDeleted` instead of being physically removed.
- **Inferred members:** `DimBook` and `DimPromotionPackage` support inferred members for IDs found in sales but missing from master data.
- **Unknown members (-1):** used for missing or unmatched Book and Promotion keys.

## Architecture

### 1. On-Premises Architecture

The On-Premises implementation follows a Medallion Architecture:

- **ODS (Bronze):** Stores data extracted from the source database.
- **STG (Silver):** Handles data cleansing and transformation.
- **DWH (Gold):** Stores business-ready data using a dimensional model.

**SSIS** is used to implement the ETL process across the layers.

The Data Warehouse is then connected to:

- **SSAS Tabular:** Builds the semantic model and supports analytical calculations.
- **Power BI:** Provides interactive dashboards and reports.

![On-Premises Architecture](docs/On-Premises-Bookstore-Data-Pipeline.png)
### 2. Microsoft Fabric Architecture

The cloud implementation uses Microsoft Fabric services:

- **Source:** Online Bookstore database hosted on Azure SQL Database.
- **Data Pipelines:** Handle data ingestion and orchestration.
- **ODS Lakehouse:** Receives source data through Pipelines.
- **STG Lakehouse:** Uses PySpark Notebooks for data transformation and validation.
- **DWH Warehouse:** Loads dimensional and fact data through Stored Procedures.
- **Power BI:** Connects to the semantic model for reporting and visualization.

![Microsoft Fabric Architecture](docs/Microsoft-Fabric-Bookstore-Architecture-Flow.png)

## Data Modeling

### Conceptual Data Model

Provides a high-level view of the main business entities and their relationships.

![Conceptual Data Model](docs/conceptual-model.png)

### Source ERD

Represents the source database tables, attributes, and physical relationships.

![Source ERD](docs/ERD-Source-Diagram.png)

### Data Warehouse Model

The DWH follows a dimensional modeling approach with a central FactSales table and supporting dimensions.

**Fact Table:**
- FactSales

**Dimension Tables:**
- DimBook
- DimDate
- DimPaymentMethod
- DimPromotionPackage
- DimPromotionBenefit

The model includes surrogate keys, business keys, and deletion tracking.

![DWH Star Schema](docs/dwh-star-schema.png)

## ETL & Data Engineering

### On-Premises ETL – SSIS

The SSIS implementation handles the ETL workflow, including:

- Data extraction from the source database.
- Incremental data loading.
- Data cleansing and transformation.
- Loading data into the Data Warehouse.
- Handling new, updated, and deleted records.

### Microsoft Fabric – Cloud ETL

The Fabric implementation separates responsibilities across its components:

| Layer | Technology | Responsibility |
|---|---|---|
| ODS | Data Pipeline | Data ingestion |
| STG | PySpark Notebooks | Data transformation and validation |
| DWH | Stored Procedures | Dimension and fact loading |
| Orchestration | Data Pipelines | Workflow orchestration |

## Technologies Used

| Category | Technologies |
|---|---|
| Databases | SQL Server, Azure SQL Database |
| ETL | SSIS, PySpark |
| Cloud Platform | Microsoft Fabric |
| Data Storage | Lakehouse, Warehouse |
| Data Modeling | Dimensional Modeling, Star Schema |
| Semantic Modeling | SSAS Tabular |
| Data Visualization | Power BI, DAX |
| Programming & Querying | SQL, Python |

## Repository Structure

```text
Online-Bookstore-Data-Warehouse/
│
├── README.md
│
├── docs/
│   ├── On-Premises-Bookstore-Data-Pipeline.png
│   ├── Microsoft-Fabric-Bookstore-Architecture-Flow.png
│   ├── conceptual-model.png
│   ├── ERD-Source-Diagram.png
│   ├── dwh-star-schema.png
│   ├── Dashboard-Page-1.png
│   ├── Dashboard-Page-2.png
│   └── Dashboard-Page-3.png
│
├── SQL/
│   ├── ddl/
│   └── stored-procedures/
│
├── SSIS/
│
├── SSAS/
│
└── Dashboard/
```

## Project Deliverables

- Source database ERD.
- Conceptual Data Model.
- Data Warehouse dimensional model.
- On-Premises architecture.
- Microsoft Fabric architecture.
- SQL DDL and stored procedures.
- SSIS ETL solution.
- SSAS Tabular model.
- Power BI dashboard.

## Dashboard Preview

The Power BI dashboard provides interactive reporting and business insights based on the Data Warehouse.

![Power BI Dashboard](docs/Dashboard-Page-1.png)
![Power BI Dashboard](docs/Dashboard-Page-2.png)
![Power BI Dashboard](docs/Dashboard-Page-3.png)

## Author

**Abdallah Mahmoud Zakaria**

Junior Data Engineer

- [GitHub](https://github.com/Abdallah531)
- [LinkedIn](https://linkedin.com/in/abdullah-mahmoud-960a1b255)
- [Portfolio](https://abdallah531.github.io/AbdullahMahmoud.github.io)
