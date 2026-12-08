-- Run after the original SQL script; read-only analysis.
USE NigeriaMaritimeAnalytics;
GO
-- Comparable physical shipment balance (not monetary trade balance).
SELECT YEAR(activity_date) AS [year], SUM([import]) AS total_imports,
 SUM([export]) AS total_exports, SUM([export])-SUM([import]) AS net_shipment_volume,
 1.0*SUM([import])/NULLIF(SUM([export]),0) AS import_export_ratio
FROM dbo.AnalysisPortDay WHERE MONTH(activity_date)<=10
GROUP BY YEAR(activity_date) ORDER BY [year];
-- Seasonality in complete years.
SELECT MONTH(month_start) AS month_number, DATENAME(MONTH,month_start) AS month_name,
 COUNT(*) AS observations, AVG(1.0*calls) AS avg_vessel_calls,
 AVG(1.0*import_t) AS avg_import_volume, AVG(1.0*export_t) AS avg_export_volume
FROM dbo.MonthlyActivity WHERE YEAR(month_start) BETWEEN 2020 AND 2025
GROUP BY MONTH(month_start),DATENAME(MONTH,month_start) ORDER BY month_number;
-- Port year-over-year calls, equivalent Jan-Oct coverage.
WITH p AS (
 SELECT portname, SUM(CASE WHEN YEAR(activity_date)=2025 THEN portcalls ELSE 0 END) AS calls_2025,
 SUM(CASE WHEN YEAR(activity_date)=2026 THEN portcalls ELSE 0 END) AS calls_2026
 FROM dbo.AnalysisPortDay WHERE YEAR(activity_date) IN (2025,2026) AND MONTH(activity_date)<=10 GROUP BY portname
)
SELECT *, calls_2026-calls_2025 AS absolute_change,
 ROUND(100.0*(calls_2026-calls_2025)/NULLIF(calls_2025,0),2) AS yoy_growth_pct
FROM p ORDER BY yoy_growth_pct DESC;
GO
-- Output matching the V3 Port YTD Snapshot column order.
SELECT YEAR(activity_date) AS [Year],portname AS Location,SUM(portcalls) AS Calls,
 SUM([import]) AS [Imports (t)],SUM([export]) AS [Exports (t)],
 SUM(portcalls_container) AS Container,SUM(portcalls_dry_bulk) AS [Dry bulk],
 SUM(portcalls_general_cargo) AS [General cargo],SUM(portcalls_roro) AS RoRo,SUM(portcalls_tanker) AS Tanker
FROM dbo.AnalysisPortDay WHERE MONTH(activity_date)<=10
GROUP BY YEAR(activity_date),portname ORDER BY [Year],Location;
