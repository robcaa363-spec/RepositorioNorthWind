-- Se ejecuta tras cada Publish: registra las tablas de origen en PackageConfig (sin duplicar).
INSERT INTO [dbo].[PackageConfig] ([TableName], [LastRowVersion])
SELECT v.[TableName], 0
FROM (VALUES
     ('Customers')
    ,('Products')
    ,('Employees')
    ,('Suppliers')
    ,('Orders')
    ,('OrderDetails')
) AS v([TableName])
WHERE NOT EXISTS (
    SELECT 1 FROM [dbo].[PackageConfig] pc WHERE pc.[TableName] = v.[TableName]
);
GO
