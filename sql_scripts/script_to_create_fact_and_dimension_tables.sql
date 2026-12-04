USE PhonePeUPIPaymentsAnalysis2026;
GO

IF OBJECT_ID('dbo.fact_map_transactions', 'U') IS NOT NULL DROP TABLE dbo.fact_map_transactions;
IF OBJECT_ID('dbo.fact_agg_transactions', 'U') IS NOT NULL DROP TABLE dbo.fact_agg_transactions;
IF OBJECT_ID('dbo.fact_map_users', 'U') IS NOT NULL DROP TABLE dbo.fact_map_users;
IF OBJECT_ID('dbo.fact_map_merchants', 'U') IS NOT NULL DROP TABLE dbo.fact_map_merchants;
IF OBJECT_ID('dbo.fact_agg_users', 'U') IS NOT NULL DROP TABLE dbo.fact_agg_users;
IF OBJECT_ID('dbo.fact_agg_merchants', 'U') IS NOT NULL DROP TABLE dbo.fact_agg_merchants;

IF OBJECT_ID('dbo.dim_geography_district', 'U') IS NOT NULL DROP TABLE dbo.dim_geography_district;
IF OBJECT_ID('dbo.dim_state', 'U') IS NOT NULL DROP TABLE dbo.dim_state;
IF OBJECT_ID('dbo.dim_time_quarter', 'U') IS NOT NULL DROP TABLE dbo.dim_time_quarter;
IF OBJECT_ID('dbo.dim_transaction_type', 'U') IS NOT NULL DROP TABLE dbo.dim_transaction_type;
GO

CREATE TABLE dbo.dim_state (
    state_key INT IDENTITY(1,1) PRIMARY KEY,
    state_slug VARCHAR(100) NOT NULL UNIQUE,
    state_name VARCHAR(120) NOT NULL
);

WITH AllStates AS (
    SELECT LOWER(TRIM(CAST(state AS VARCHAR(100)))) AS state_slug FROM dbo.raw_map_transaction WHERE state IS NOT NULL
    UNION
    SELECT LOWER(TRIM(CAST(state AS VARCHAR(100)))) AS state_slug FROM dbo.raw_aggregated_transaction WHERE state IS NOT NULL
    UNION
    SELECT LOWER(TRIM(CAST(state AS VARCHAR(100)))) AS state_slug FROM dbo.raw_map_user WHERE state IS NOT NULL
    UNION
    SELECT LOWER(TRIM(CAST(state AS VARCHAR(100)))) AS state_slug FROM dbo.raw_map_merchant WHERE state IS NOT NULL
)
INSERT INTO dbo.dim_state (state_slug, state_name)
SELECT
    state_slug,
    UPPER(LEFT(REPLACE(state_slug, '-', ' '), 1)) + SUBSTRING(REPLACE(state_slug, '-', ' '), 2, 120) AS state_name
FROM AllStates
ORDER BY state_slug;
GO

CREATE TABLE dbo.dim_geography_district (
    district_key INT IDENTITY(1,1) PRIMARY KEY,
    state_key INT NOT NULL REFERENCES dbo.dim_state(state_key),
    state_slug VARCHAR(100) NOT NULL,
    district_name VARCHAR(150) NOT NULL,
    CONSTRAINT UQ_dim_geography_district UNIQUE (state_slug, district_name)
);

WITH AllDistricts AS (
    SELECT LOWER(TRIM(CAST(state AS VARCHAR(100)))) AS state_slug, LOWER(TRIM(CAST(district AS VARCHAR(150)))) AS district_slug
    FROM dbo.raw_map_transaction WHERE state IS NOT NULL AND district IS NOT NULL
    UNION
    SELECT LOWER(TRIM(CAST(state AS VARCHAR(100)))) AS state_slug, LOWER(TRIM(CAST(district AS VARCHAR(150)))) AS district_slug
    FROM dbo.raw_map_user WHERE state IS NOT NULL AND district IS NOT NULL
    UNION
    SELECT LOWER(TRIM(CAST(state AS VARCHAR(100)))) AS state_slug, LOWER(TRIM(CAST(district AS VARCHAR(150)))) AS district_slug
    FROM dbo.raw_map_merchant WHERE state IS NOT NULL AND district IS NOT NULL
)
INSERT INTO dbo.dim_geography_district (state_key, state_slug, district_name)
SELECT
    s.state_key,
    d.state_slug,
    d.district_slug AS district_name
FROM AllDistricts d
INNER JOIN dbo.dim_state s
    ON d.state_slug = s.state_slug
ORDER BY d.state_slug, d.district_slug;
GO

CREATE TABLE dbo.dim_time_quarter (
    quarter_key INT PRIMARY KEY,
    [year] INT NOT NULL,
    quarter INT NOT NULL,
    quarter_label VARCHAR(10) NOT NULL,
    year_quarter_label VARCHAR(12) NOT NULL
);

WITH AllQuarters AS (
    SELECT DISTINCT CAST([year] AS INT) AS [year], CAST(quarter AS INT) AS quarter
    FROM dbo.raw_map_transaction
    WHERE [year] IS NOT NULL AND quarter IS NOT NULL
    UNION
    SELECT DISTINCT CAST([year] AS INT) AS [year], CAST(quarter AS INT) AS quarter
    FROM dbo.raw_aggregated_transaction
    WHERE [year] IS NOT NULL AND quarter IS NOT NULL
)
INSERT INTO dbo.dim_time_quarter (quarter_key, [year], quarter, quarter_label, year_quarter_label)
SELECT
    ([year] * 10) + quarter AS quarter_key,
    [year],
    quarter,
    CONCAT('Q', quarter) AS quarter_label,
    CONCAT([year], '-Q', quarter) AS year_quarter_label
FROM AllQuarters
ORDER BY [year], quarter;
GO

CREATE TABLE dbo.dim_transaction_type (
    transaction_type_key INT IDENTITY(1,1) PRIMARY KEY,
    transaction_type VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO dbo.dim_transaction_type (transaction_type)
SELECT DISTINCT TRIM(CAST(transaction_type AS VARCHAR(50)))
FROM dbo.raw_aggregated_transaction
WHERE transaction_type IS NOT NULL
ORDER BY TRIM(CAST(transaction_type AS VARCHAR(50)));
GO

CREATE TABLE dbo.fact_map_transactions (
    map_txn_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    district_key INT NOT NULL REFERENCES dbo.dim_geography_district(district_key),
    state_key INT NOT NULL REFERENCES dbo.dim_state(state_key),
    quarter_key INT NOT NULL REFERENCES dbo.dim_time_quarter(quarter_key),
    txn_count BIGINT NOT NULL,
    txn_amount DECIMAL(22, 2) NOT NULL
);

INSERT INTO dbo.fact_map_transactions (district_key, state_key, quarter_key, txn_count, txn_amount)
SELECT
    g.district_key,
    g.state_key,
    (CAST(m.[year] AS INT) * 10) + CAST(m.quarter AS INT) AS quarter_key,
    SUM(CAST(m.[count] AS BIGINT)) AS txn_count,
    CAST(SUM(CAST(m.amount AS FLOAT)) AS DECIMAL(22, 2)) AS txn_amount
FROM dbo.raw_map_transaction m
INNER JOIN dbo.dim_geography_district g
    ON LOWER(TRIM(CAST(m.state AS VARCHAR(100)))) = g.state_slug
   AND LOWER(TRIM(CAST(m.district AS VARCHAR(150)))) = g.district_name
GROUP BY g.district_key, g.state_key, m.[year], m.quarter;
GO

CREATE TABLE dbo.fact_agg_transactions (
    agg_txn_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    state_key INT NOT NULL REFERENCES dbo.dim_state(state_key),
    quarter_key INT NOT NULL REFERENCES dbo.dim_time_quarter(quarter_key),
    transaction_type_key INT NOT NULL REFERENCES dbo.dim_transaction_type(transaction_type_key),
    txn_count BIGINT NOT NULL
);

INSERT INTO dbo.fact_agg_transactions (state_key, quarter_key, transaction_type_key, txn_count)
SELECT
    s.state_key,
    (CAST(a.[year] AS INT) * 10) + CAST(a.quarter AS INT) AS quarter_key,
    tt.transaction_type_key,
    SUM(CAST(a.[count] AS BIGINT)) AS txn_count
FROM dbo.raw_aggregated_transaction a
INNER JOIN dbo.dim_state s
    ON LOWER(TRIM(CAST(a.state AS VARCHAR(100)))) = s.state_slug
INNER JOIN dbo.dim_transaction_type tt
    ON TRIM(CAST(a.transaction_type AS VARCHAR(50))) = tt.transaction_type
GROUP BY s.state_key, a.[year], a.quarter, tt.transaction_type_key;
GO

CREATE TABLE dbo.fact_map_users (
    map_user_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    district_key INT NOT NULL REFERENCES dbo.dim_geography_district(district_key),
    state_key INT NOT NULL REFERENCES dbo.dim_state(state_key),
    quarter_key INT NOT NULL REFERENCES dbo.dim_time_quarter(quarter_key),
    registered_count BIGINT NOT NULL
);

INSERT INTO dbo.fact_map_users (district_key, state_key, quarter_key, registered_count)
SELECT
    g.district_key,
    g.state_key,
    (CAST(u.[year] AS INT) * 10) + CAST(u.quarter AS INT) AS quarter_key,
    SUM(CAST(u.registered_count AS BIGINT)) AS registered_count
FROM dbo.raw_map_user u
INNER JOIN dbo.dim_geography_district g
    ON LOWER(TRIM(CAST(u.state AS VARCHAR(100)))) = g.state_slug
   AND LOWER(TRIM(CAST(u.district AS VARCHAR(150)))) = g.district_name
GROUP BY g.district_key, g.state_key, u.[year], u.quarter;
GO

CREATE TABLE dbo.fact_map_merchants (
    map_merchant_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    district_key INT NOT NULL REFERENCES dbo.dim_geography_district(district_key),
    state_key INT NOT NULL REFERENCES dbo.dim_state(state_key),
    quarter_key INT NOT NULL REFERENCES dbo.dim_time_quarter(quarter_key),
    registered_count BIGINT NOT NULL
);

INSERT INTO dbo.fact_map_merchants (district_key, state_key, quarter_key, registered_count)
SELECT
    g.district_key,
    g.state_key,
    (CAST(mc.[year] AS INT) * 10) + CAST(mc.quarter AS INT) AS quarter_key,
    SUM(CAST(mc.registered_count AS BIGINT)) AS registered_count
FROM dbo.raw_map_merchant mc
INNER JOIN dbo.dim_geography_district g
    ON LOWER(TRIM(CAST(mc.state AS VARCHAR(100)))) = g.state_slug
   AND LOWER(TRIM(CAST(mc.district AS VARCHAR(150)))) = g.district_name
GROUP BY g.district_key, g.state_key, mc.[year], mc.quarter;
GO

CREATE TABLE dbo.fact_agg_users (
    agg_user_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    state_key INT NOT NULL REFERENCES dbo.dim_state(state_key),
    quarter_key INT NOT NULL REFERENCES dbo.dim_time_quarter(quarter_key),
    registered_count BIGINT NOT NULL
);

INSERT INTO dbo.fact_agg_users (state_key, quarter_key, registered_count)
SELECT
    s.state_key,
    (CAST(au.[year] AS INT) * 10) + CAST(au.quarter AS INT) AS quarter_key,
    SUM(CAST(au.registered_count AS BIGINT)) AS registered_count
FROM dbo.raw_aggregated_user au
INNER JOIN dbo.dim_state s
    ON LOWER(TRIM(CAST(au.state AS VARCHAR(100)))) = s.state_slug
GROUP BY s.state_key, au.[year], au.quarter;
GO

CREATE TABLE dbo.fact_agg_merchants (
    agg_merchant_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    state_key INT NOT NULL REFERENCES dbo.dim_state(state_key),
    quarter_key INT NOT NULL REFERENCES dbo.dim_time_quarter(quarter_key),
    registered_count BIGINT NOT NULL
);

INSERT INTO dbo.fact_agg_merchants (state_key, quarter_key, registered_count)
SELECT
    s.state_key,
    (CAST(am.[year] AS INT) * 10) + CAST(am.quarter AS INT) AS quarter_key,
    SUM(CAST(am.registered_count AS BIGINT)) AS registered_count
FROM dbo.raw_aggregated_merchant am
INNER JOIN dbo.dim_state s
    ON LOWER(TRIM(CAST(am.state AS VARCHAR(100)))) = s.state_slug
GROUP BY s.state_key, am.[year], am.quarter;
GO

SELECT 'dim_state' AS table_name, COUNT(*) AS row_count FROM dbo.dim_state
UNION ALL SELECT 'dim_geography_district', COUNT(*) FROM dbo.dim_geography_district
UNION ALL SELECT 'dim_time_quarter', COUNT(*) FROM dbo.dim_time_quarter
UNION ALL SELECT 'dim_transaction_type', COUNT(*) FROM dbo.dim_transaction_type
UNION ALL SELECT 'fact_map_transactions', COUNT(*) FROM dbo.fact_map_transactions
UNION ALL SELECT 'fact_agg_transactions', COUNT(*) FROM dbo.fact_agg_transactions
UNION ALL SELECT 'fact_map_users', COUNT(*) FROM dbo.fact_map_users
UNION ALL SELECT 'fact_map_merchants', COUNT(*) FROM dbo.fact_map_merchants
UNION ALL SELECT 'fact_agg_users', COUNT(*) FROM dbo.fact_agg_users
UNION ALL SELECT 'fact_agg_merchants', COUNT(*) FROM dbo.fact_agg_merchants;
GO