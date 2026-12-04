USE PhonePeUPIPaymentsAnalysis2026;
GO

SELECT 'raw_aggregated_merchant' AS tbl, COUNT(*) AS cnt FROM dbo.raw_aggregated_merchant
UNION ALL SELECT 'raw_aggregated_transaction', COUNT(*) FROM dbo.raw_aggregated_transaction
UNION ALL SELECT 'raw_aggregated_user', COUNT(*) FROM dbo.raw_aggregated_user
UNION ALL SELECT 'raw_map_merchant', COUNT(*) FROM dbo.raw_map_merchant
UNION ALL SELECT 'raw_map_transaction', COUNT(*) FROM dbo.raw_map_transaction
UNION ALL SELECT 'raw_map_user', COUNT(*) FROM dbo.raw_map_user
UNION ALL SELECT 'raw_top_merchant', COUNT(*) FROM dbo.raw_top_merchant
UNION ALL SELECT 'raw_top_transaction', COUNT(*) FROM dbo.raw_top_transaction
UNION ALL SELECT 'raw_top_user', COUNT(*) FROM dbo.raw_top_user;
GO