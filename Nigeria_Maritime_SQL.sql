-- Nigeria maritime activity | Jerry Okaro | SQL Server 2017+
-- Place original CSV on SQL Server-accessible disk; edit path before running.
-- Run in a new dedicated database. No destructive operations.
CREATE TABLE dbo.PortActivityStage (
    [date] varchar(40) NOT NULL,
    [year] int NOT NULL,
    [month] int NOT NULL,
    [day] int NOT NULL,
    [portid] varchar(20) NOT NULL,
    [portname] nvarchar(150) NOT NULL,
    [country] nvarchar(60) NOT NULL,
    [ISO3] char(3) NOT NULL,
    [portcalls_container] bigint NOT NULL,
    [portcalls_dry_bulk] bigint NOT NULL,
    [portcalls_general_cargo] bigint NOT NULL,
    [portcalls_roro] bigint NOT NULL,
    [portcalls_tanker] bigint NOT NULL,
    [portcalls_cargo] bigint NOT NULL,
    [portcalls] bigint NOT NULL,
    [import_container] bigint NOT NULL,
    [import_dry_bulk] bigint NOT NULL,
    [import_general_cargo] bigint NOT NULL,
    [import_roro] bigint NOT NULL,
    [import_tanker] bigint NOT NULL,
    [import_cargo] bigint NOT NULL,
    [import] bigint NOT NULL,
    [export_container] bigint NOT NULL,
    [export_dry_bulk] bigint NOT NULL,
    [export_general_cargo] bigint NOT NULL,
    [export_roro] bigint NOT NULL,
    [export_tanker] bigint NOT NULL,
    [export_cargo] bigint NOT NULL,
    [export] bigint NOT NULL
);
BULK INSERT dbo.PortActivityStage
FROM 'C:\Data\nigeria-daily-port-activity-data-and-shipment-estimates.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDQUOTE='"', ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
GO
-- Validate before creating facts. All queries should return zero exceptions.
SELECT [date],portid,COUNT(*) AS duplicates FROM dbo.PortActivityStage GROUP BY [date],portid HAVING COUNT(*)>1;
SELECT * FROM dbo.PortActivityStage WHERE TRY_CONVERT(date,LEFT([date],10)) IS NULL OR portcalls<0 OR [import]<0 OR [export]<0;
SELECT portid FROM dbo.PortActivityStage GROUP BY portid HAVING COUNT(DISTINCT portname)>1;
GO
CREATE TABLE dbo.Port (portid varchar(20) PRIMARY KEY, portname nvarchar(150) NOT NULL, country nvarchar(60), ISO3 char(3));
INSERT dbo.Port SELECT DISTINCT portid,portname,country,ISO3 FROM dbo.PortActivityStage;
CREATE TABLE dbo.PortDay (
 activity_date date NOT NULL, portid varchar(20) NOT NULL REFERENCES dbo.Port(portid),
 [portcalls_container] bigint NOT NULL, [portcalls_dry_bulk] bigint NOT NULL, [portcalls_general_cargo] bigint NOT NULL, [portcalls_roro] bigint NOT NULL, [portcalls_tanker] bigint NOT NULL, [portcalls_cargo] bigint NOT NULL, [portcalls] bigint NOT NULL, [import_container] bigint NOT NULL, [import_dry_bulk] bigint NOT NULL, [import_general_cargo] bigint NOT NULL, [import_roro] bigint NOT NULL, [import_tanker] bigint NOT NULL, [import_cargo] bigint NOT NULL, [import] bigint NOT NULL, [export_container] bigint NOT NULL, [export_dry_bulk] bigint NOT NULL, [export_general_cargo] bigint NOT NULL, [export_roro] bigint NOT NULL, [export_tanker] bigint NOT NULL, [export_cargo] bigint NOT NULL, [export] bigint NOT NULL,
 PRIMARY KEY(activity_date,portid)
);
INSERT dbo.PortDay SELECT CONVERT(date,LEFT([date],10)),portid,[portcalls_container],[portcalls_dry_bulk],[portcalls_general_cargo],[portcalls_roro],[portcalls_tanker],[portcalls_cargo],[portcalls],[import_container],[import_dry_bulk],[import_general_cargo],[import_roro],[import_tanker],[import_cargo],[import],[export_container],[export_dry_bulk],[export_general_cargo],[export_roro],[export_tanker],[export_cargo],[export] FROM dbo.PortActivityStage;
GO
CREATE VIEW dbo.AnalysisPortDay AS
SELECT d.*,p.portname FROM dbo.PortDay d JOIN dbo.Port p ON p.portid=d.portid
WHERE activity_date >= '20200101' AND activity_date < '20261101';
GO
CREATE VIEW dbo.MonthlyActivity AS
SELECT DATEFROMPARTS(YEAR(activity_date),MONTH(activity_date),1) AS month_start,
 SUM(portcalls) AS calls,SUM([import]) AS import_t,SUM([export]) AS export_t,
 SUM(portcalls_container) AS container_calls,SUM(portcalls_dry_bulk) AS dry_bulk_calls,SUM(portcalls_general_cargo) AS general_cargo_calls,SUM(portcalls_roro) AS roro_calls,SUM(portcalls_tanker) AS tanker_calls
FROM dbo.AnalysisPortDay GROUP BY YEAR(activity_date),MONTH(activity_date);
GO
-- Export this result to Excel Monthly sheet.
SELECT * FROM dbo.MonthlyActivity ORDER BY month_start;
-- Export this result to Excel Port Year sheet.
SELECT YEAR(activity_date) AS [year],portname,SUM(portcalls) AS calls,
SUM([import]) AS import_t,SUM([export]) AS export_t,
SUM(portcalls_container) AS container_calls,SUM(portcalls_dry_bulk) AS dry_bulk_calls,SUM(portcalls_general_cargo) AS general_cargo_calls,SUM(portcalls_roro) AS roro_calls,SUM(portcalls_tanker) AS tanker_calls
FROM dbo.AnalysisPortDay GROUP BY YEAR(activity_date),portname ORDER BY [year],portname;
-- Monthly growth, seasonality and rolling averages
WITH trends AS (
 SELECT *, LAG(calls,12) OVER(ORDER BY month_start) AS prior_year,
 AVG(1.0*calls) OVER(ORDER BY month_start ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS rolling_3m
 FROM dbo.MonthlyActivity)
SELECT *, 1.0*calls/NULLIF(prior_year,0)-1 AS yoy_calls FROM trends ORDER BY month_start;
-- Comparable Jan-Oct YTD and port concentration
WITH totals AS (
 SELECT YEAR(activity_date) AS yr,portname,SUM(portcalls) AS calls,SUM([import]) AS imports,SUM([export]) AS exports
 FROM dbo.AnalysisPortDay WHERE MONTH(activity_date)<=10 AND YEAR(activity_date) IN (2025,2026)
 GROUP BY YEAR(activity_date),portname)
SELECT *, DENSE_RANK() OVER(PARTITION BY yr ORDER BY calls DESC) AS port_rank,
 1.0*calls/NULLIF(SUM(calls) OVER(PARTITION BY yr),0) AS call_share FROM totals ORDER BY yr,port_rank;
-- Five vessel categories (exclude overlapping cargo subtotal)
SELECT v.vessel_type,SUM(v.calls) AS calls,SUM(v.imports) AS imports,SUM(v.exports) AS exports
FROM dbo.AnalysisPortDay d CROSS APPLY (VALUES
('container',portcalls_container,import_container,export_container),
('dry_bulk',portcalls_dry_bulk,import_dry_bulk,export_dry_bulk),
('general_cargo',portcalls_general_cargo,import_general_cargo,export_general_cargo),
('roro',portcalls_roro,import_roro,export_roro),
('tanker',portcalls_tanker,import_tanker,export_tanker)
) v(vessel_type,calls,imports,exports) WHERE YEAR(activity_date)=2026 GROUP BY v.vessel_type;
-- Calendar coverage and reconciliation; small volume differences may reflect rounding.
SELECT COUNT(*) AS records,COUNT(DISTINCT activity_date) AS days,COUNT(DISTINCT portid) AS ports,
SUM(CASE WHEN portcalls <> portcalls_cargo+portcalls_tanker THEN 1 ELSE 0 END) AS call_mismatches
FROM dbo.AnalysisPortDay;
