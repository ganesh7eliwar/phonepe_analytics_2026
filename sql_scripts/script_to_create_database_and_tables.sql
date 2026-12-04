CREATE DATABASE PhonePeUPIPaymentsAnalysis2026;
GO

USE PhonePeUPIPaymentsAnalysis2026;
GO

CREATE TABLE dbo.stg_aggregated_merchant (
    state VARCHAR(100) NULL,
    year INT NULL,
    quarter INT NULL,
    registered_count BIGINT NULL
);

CREATE TABLE dbo.stg_aggregated_transaction (
    state VARCHAR(100) NULL,
    year INT NULL,
    quarter INT NULL,
    transaction_type VARCHAR(50) NULL,
    [count] BIGINT NULL
);

CREATE TABLE dbo.stg_aggregated_user (
    state VARCHAR(100) NULL,
    year INT NULL,
    quarter INT NULL,
    registered_count BIGINT NULL
);

CREATE TABLE dbo.stg_map_merchant (
    state VARCHAR(100) NULL,
    year INT NULL,
    quarter INT NULL,
    district VARCHAR(150) NULL,
    registered_count BIGINT NULL
);

CREATE TABLE dbo.stg_map_transaction (
    state VARCHAR(100) NULL,
    year INT NULL,
    quarter INT NULL,
    district VARCHAR(150) NULL,
    [count] BIGINT NULL,
    amount DECIMAL(22, 2) NULL
);

CREATE TABLE dbo.stg_map_user (
    state VARCHAR(100) NULL,
    year INT NULL,
    quarter INT NULL,
    district VARCHAR(150) NULL,
    registered_count BIGINT NULL
);

CREATE TABLE dbo.stg_top_merchant (
    state VARCHAR(100) NULL,
    year INT NULL,
    quarter INT NULL,
    [level] VARCHAR(50) NULL,
    entity VARCHAR(150) NULL,
    registered_count BIGINT NULL
);

CREATE TABLE dbo.stg_top_transaction (
    state VARCHAR(100) NULL,
    year INT NULL,
    quarter INT NULL,
    [level] VARCHAR(50) NULL,
    entity VARCHAR(150) NULL,
    [count] BIGINT NULL
);

CREATE TABLE dbo.stg_top_user (
    state VARCHAR(100) NULL,
    year INT NULL,
    quarter INT NULL,
    [level] VARCHAR(50) NULL,
    entity VARCHAR(150) NULL,
    registered_count BIGINT NULL
);
GO