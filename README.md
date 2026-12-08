# Nigerian Maritime Logistics & Port Activity Analysis | SQL Server + Excel

Independent, AI-assisted portfolio case study by Jerry Okaro. Analyzes daily vessel calls and estimated shipment volumes to support maritime resource planning and trade monitoring.

## Project at a glance
- 83,752 original records; 72,384 selected port-day records, 29 locations, January 2020–October 2026.
- SQL Server: staging, validation, relational modeling, analytical views, JOINs, CTEs, LAG, DENSE_RANK, CROSS APPLY and rolling averages.
- Excel: Power Query connection (tested locally by the author), KPI reporting, three dashboards, seasonality and forecast backtesting.

## Key findings — January–October, comparable periods
| KPI | 2025 | 2026 | YoY |
|---|---:|---:|---:|
| Vessel calls | 3,689 | 3,462 | -6.2% |
| Estimated imports (t) | 26,421,726 | 24,948,440 | -5.6% |
| Estimated exports (t) | 19,708,144 | 21,196,767 | +7.6% |

Lagos accounts for 45.3% of tracked 2026 calls. Seasonal naive and three-month trailing forecasts have similar one-step backtest errors (MAE 24.10 and 24.17 calls respectively).

## Recommendations
| Action | Monitoring KPI |
|---|---|
| Assess alternative routing and contingency arrangements | Share of calls concentrated at leading locations |
| Review handling capacity and equipment mix against changing shipments | Equipment availability; estimated tonnes per call |
| Align staffing with historical demand, adjusting for month length | Overtime and daily calls |
| Monitor forecast performance before operational use | MAE |

## Deliverables
- [Excel dashboard snapshot](Nigeria_Maritime_Dashboard_V3.xlsx)
- [SQL Server script](Nigeria_Maritime_SQL.sql)
- [Additional analytical queries](Maritime_Additional_Queries.sql)
- [Data dictionary](Maritime_Data_Dictionary.xlsx)
- [Technical learning guide (PDF)](Maritime_Technical_Learning_Guide.pdf)
- [Technical learning guide (Word)](Maritime_Technical_Learning_Guide.docx)
- [Presentation](Maritime_Project_Presentation.pptx)
- [Reproduction and refresh guide](Maritime_Reproduction_Guide.md)
- [Portfolio case study](Maritime_Case_Study.md)

## Source and limitations
[IMF PortWatch](https://portwatch.imf.org/) via [HDX CSV](https://data.humdata.org/dataset/a2e28782-fe89-4bdd-b353-84a7bbeb605c/resource/b7853fa7-2381-444e-81e1-a78adce7fd3f/download/nigeria-daily-port-activity-data-and-shipment-estimates.csv). Source link provided rather than republishing the CSV pending redistribution checks. Shipment volumes are estimates, not audited manifests or monetary trade values. Calls are not unique vessels, congestion, berth utilization or turnaround time. Results cover tracked Nigerian locations, not all African ports. November 2026 is incomplete and excluded. Forecasts are illustrative; actual business outcomes have not been measured. The public dashboard is a snapshot, not a live connection. Local SQL execution and Power Query refresh were confirmed by the author; additional queries and dashboard refresh instructions require local testing.

## Author
Jerry Okaro | [LinkedIn](https://www.linkedin.com/in/okaro-jerry-8b549a173/) | [GitHub](https://github.com/okarojerry)
