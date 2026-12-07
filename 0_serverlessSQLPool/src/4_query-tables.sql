USE MyUserDatabase;
-- Confirm the existence of the sample external tables.
SELECT * FROM sys.external_tables
WHERE name IN ('Product Data Test Brown', 'Employee Data Test Brown');

SELECT * FROM [dbo].[Product Data Test Brown];
SELECT * FROM [dbo].[Employee Data Test Brown];

