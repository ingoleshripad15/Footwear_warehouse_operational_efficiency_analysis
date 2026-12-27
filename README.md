# Footwear Warehouse – Enterprise Operational Efficiency & Process Intelligence Analysis

## Project Overview

An end-to-end business analytics project focused on analyzing warehouse picking operations, product demand, operator workload distribution, storage strategies, and assumption-based labour cost scenarios.

The project uses MySQL for database development and advanced SQL analysis, and Power BI for interactive business reporting.

## Business Problem

Warehouse management needs visibility into:
- Which products generate the highest picking workload?
- Which warehouse locations account for the largest picking volumes?
- How is picking workload distributed across operators and waves?
- How do alternative storage configurations differ?
- What could labour costs look like under different assumed picking-rate improvement scenarios?

## Technology Stack

- **Database:** MySQL 8.0 : Database development and data storage
- **SQL:** Data validation, transformation and business analysis
- **Business Intelligence:** Power BI : Interactive dashboards and reporting
- **Querying:** SQL, CTEs, joins, aggregations, window functions
- **Reporting:** Power BI dashboards and business documentation

## Project Components

1. Data ingestion and staging
2. Data quality validation
3. Data preparation and standardization
4. Dimension and fact table development
5. Advanced SQL business analysis
6. Picking workload and storage strategy analysis
7. Assumption-based operational cost modelling
8. Business recommendations and decision support
9. Four-page Power BI dashboard

## Project Workflow
- Phase 1 – Dataset Exploration
- Phase 2 – Database Development
- Phase 3 – Data Quality and Preparation
- Phase 4 – Business Analysis
- Phase 5 – Operational Workload Analysis
- Phase 6 – Operational Cost Modelling
- Phase 7 – Business Recommendations
- Phase 8 – Power BI Reporting

## Power BI Dashboard

The report contains four pages:

- Page 1- Executive Overview
- Page 2- Picking & Demand Analysis
- Page 3- Storage Strategy Analysis
- Page 4- Cost & Improvement Analysis

## Important Data Limitations

The source dataset does not contain actual picking start/end timestamps, measured labour hours, actual wage records, or delivery performance data.

Therefore, labour hours and labour costs are estimates based on explicitly documented assumptions. Storage scenario comparisons describe structural characteristics and do not independently prove picking-time or cost improvements.

## Dataset Source

Original dataset: *Order Picking Dataset from a Warehouse of a Footwear Manufacturing Company*.

Dataset source: https://data.mendeley.com/datasets/pf2w725pw3/1

## Repository Structure

- `database/` – MySQL schema and analysis scripts
- `powerbi/` – Power BI report, DAX measures and screenshots
- `python/` – Data ingestion scripts
- `documentation/` – Technical and business documentation
- `reports/` – Executive summary

## Project Status

Completed – Database development, SQL analysis, cost modelling, business recommendations and Power BI dashboard.

