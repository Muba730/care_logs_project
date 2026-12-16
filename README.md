# Care Logs Data Engineering Pipeline

A weekly batch pipeline for care home logs, built on Azure Data Factory, Microsoft Fabric, Azure SQL and Power BI.

All data is synthetic. No real care records are used anywhere in this project.

- **Project write-up:** [Care Logs Data Engineering Pipeline](https://mubanalytics.notion.site/Care-Logs-Data-Engineering-Pipeline-3825ad6a7d0081c585faf31188b05e41)
- **Previous version (Azure Functions):** [care-logs-analytics-data-pipeline](https://github.com/Muba730/care-logs-analytics-data-pipeline)

## What it does

Support workers log mood, communication, medication, appointments, incidents and activities for seven residents. The care app exports these logs as one CSV per week. The pipeline loads each new week, cleans and checks it, and builds the tables behind a Power BI report for the care home manager.

| | |
|---|---|
| Dataset | 52 weekly CSV files, 41,345 logs, 7 synthetic residents |
| Ingestion | Azure Data Factory, ADLS Gen2, Azure SQL Database |
| Transformation | pandas in Microsoft Fabric notebooks (Lakehouse) |
| Reporting | Power BI, 3 pages on a star schema |

## How it works

![Architecture](docs/images/architecture.png)

1. **Land.** A weekly CSV is dropped into the `csv-files` container in ADLS Gen2.
2. **Stage.** Data Factory copies the file into a staging table in Azure SQL and records it in `staging.loaded_files`.
3. **Bronze.** Data Factory loads only the weeks newer than a saved watermark (`cdc.json`). It writes them as one Parquet file and copies them into `bronze.care_logs`. A `from_date` parameter reloads older weeks when needed.
4. **Silver.** The new Parquet file starts a Fabric pipeline. The first notebook cleans the logs, checks them against the business rules and splits them into one table per subject. Rows that fail a rule go to `silver.data_exception` with the reason.
5. **Gold.** The second notebook builds 4 dimensions and 9 fact tables from Silver.
6. **Serve.** The Fabric pipeline copies Silver and Gold into Azure SQL, where Power BI reads Gold.

![Pipeline flow](docs/images/pipeline-flow.png)

![Data model](docs/images/data-model.png)

## Repository layout

| Folder | Contents |
|---|---|
| [`notebooks/`](notebooks) | The two Fabric notebooks: [Bronze to Silver](notebooks/01_bronze_to_silver.ipynb) and [Silver to Gold](notebooks/02_silver_to_gold.ipynb) |
| [`pipeline/`](pipeline) | Data Factory pipelines: [staging load](pipeline/Pipeline_Load_Care_Logs.json) and [incremental Bronze load](pipeline/Pipeline_Incremental_Load_Bronze.json) |
| [`dataset/`](dataset), [`linkedService/`](linkedService), [`trigger/`](trigger), [`factory/`](factory) | The rest of the Data Factory setup, saved by Data Factory's Git integration |
| [`sql/`](sql) | The staging view and the Silver and Gold table scripts for Azure SQL |
| [`powerbi/`](powerbi) | The Power BI project (PBIP): semantic model and report |
| [`data/`](data) | How the synthetic data was generated |
| [`docs/`](docs) | Diagrams |

## Design choices

- **Only new data is loaded.** Bronze uses a watermark, and Silver keeps a list of the files it has processed in `silver.load_run`. Running the pipeline twice does not duplicate rows.
- **Reruns are easy.** The Silver notebook takes one parameter: leave it empty for new files only, `*.parquet` to reload everything, or one file name to reload a single week.
- **Bad rows are kept, not dropped.** Each rejected row is saved with the field that failed, its original value and the reason.
- **Gold is rebuilt in full on every run.** At this size it takes seconds, and it means the medication baseline always sees the full history.
- **Every log is traceable.** `source_log_id` and `source_file` are carried from Bronze to Gold.

## Gold tables

![Gold schema](docs/images/gold-schema.png)

## Power BI report

Three pages: **Weekly Overview** (appointments, conflicts and bookmarked logs for one week), **Wellbeing** (mood and communication by month and by day for each resident) and **Medication & incidents** (doses taken, refusals and incidents).

To open it, open `powerbi/Carelogs_dashboard.pbip` in Power BI Desktop and set the `SqlServer` and `SqlDatabase` parameters to your own database.
