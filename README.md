# Online Bookstore – Data Warehouse & Business Intelligence

An end-to-end Data Engineering and Business Intelligence project built around an Online Bookstore database. The project demonstrates data integration, ETL development, dimensional modeling, data warehousing, semantic modeling, and interactive reporting using both **On-Premises SQL Server** and **Microsoft Fabric**.

## Project Overview

The project transforms operational bookstore data into structured, analytics-ready data to support business reporting and analysis.

It includes two implementations:

- **On-Premises:** SQL Server, SSIS, SSAS Tabular, and Power BI.
- **Cloud:** Microsoft Fabric using Data Pipelines, Lakehouses, PySpark Notebooks, Warehouse, and Power BI.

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

- **Source:** Online Bookstore database hosted on SQL Server.
- **Data Pipelines:** Handle data ingestion and orchestration.
- **ODS Lakehouse:** Receives source data through Pipelines.
- **STG Lakehouse:** Uses PySpark Notebooks for data transformation and validation.
- **DWH Warehouse:** Loads dimensional and fact data through Stored Procedures.
- **Power BI:** Connects to the semantic model for reporting and visualization.

![Microsoft Fabric Architecture](docs/diagrams/fabric-architecture.png)

## Data Modeling

### Conceptual Data Model

Provides a high-level view of the main business entities and their relationships.

![Conceptual Data Model](docs/diagrams/conceptual-model.png)

### Source ERD

Represents the source database tables, attributes, and physical relationships.

![Source ERD](docs/diagrams/source-erd.png)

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

![DWH Star Schema](docs/diagrams/dwh-star-schema.png)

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
| Databases | SQL Server, Azure SQL |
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
│   ├── diagrams/
│   └── dashboard/
│
├── sql/
│   ├── ddl/
│   └── stored-procedures/
│
├── ssis/
│
├── ssas/
│
├── powerbi/
│
└── fabric/
    ├── notebooks/
    └── pipelines/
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
- Fabric notebooks and pipelines.

## Dashboard Preview

The Power BI dashboard provides interactive reporting and business insights based on the Data Warehouse.

![Power BI Dashboard](docs/dashboard/Dashboard.png)

## Author

**Abdallah Mahmoud Zakaria**

Junior Data Engineer

- [GitHub](https://github.com/Abdallah531)
- [LinkedIn](https://linkedin.com/in/abdullah-mahmoud-960a1b255)
- [Portfolio](https://abdallah531.github.io/AbdullahMahmoud.github.io)
