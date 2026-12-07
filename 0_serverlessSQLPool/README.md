# Serverless SQL Pool: Dynamically Remove Spaces

<details markdown="1">
<summary><b>Table of contents</b> (click to expand)</summary>

- [Overview](#overview)
- [Demo](#demo)
  - [Set Up a Synapse Workspace](#set-up-a-synapse-workspace)
  - [Upload Sample Data to Storage Account](#upload-sample-data-to-storage-account)
  - [Create User Database](#create-user-database)
  - [Create an External Data Source and File Format](#create-an-external-data-source-and-file-format)
  - [Create an External Table](#create-an-external-table)
  - [Create Views with Modified Tables/Column Names](#create-views-with-modified-tablescolumn-names)

</details>

## Overview

!!! important
    Serverless SQL pools do not support internal tables. They primarily support external and temporary tables. Use a dedicated SQL pool when you need internal tables with local storage.

| **Table Type**      | **Description**                                                                                                                                                                                                 | **Use Cases**                                                                                                      |
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------|
| **External Tables** | Reference supported files in Azure Storage; data is not stored in the SQL pool. | Querying supported external file formats without loading them into a dedicated pool. |
| **Temporary Tables**| Session-scoped tables with serverless-specific limitations. | Working with literals, system views, and other temporary tables. External data cannot be joined to or inserted into a temporary table. |

See [external table support](https://learn.microsoft.com/en-us/azure/synapse-analytics/sql/develop-tables-external-tables) and [serverless SQL feature limitations](https://learn.microsoft.com/en-us/azure/synapse-analytics/sql/overview-features).

## Demo

### Set Up a Synapse Workspace

1. **Sign in to the Azure Portal**: Go to the Azure Portal and sign in with your Azure account.
2. **Navigate to Your Synapse Workspace**: In the Azure Portal, search for your Synapse workspace or create a new one if you don't have one.

     <img width="550" alt="image" src="https://github.com/user-attachments/assets/92a5e451-1868-47e2-b32b-858591c306ee" />
  
     <img width="550" alt="image" src="https://github.com/user-attachments/assets/51e3b091-855d-4481-89e0-623705e3cf2a" />

     <img width="550" alt="image" src="https://github.com/user-attachments/assets/7d03bfa8-e1e3-4706-970f-a89c7b8cd904" />

3. **Launch Synapse Studio**: From the Synapse workspace overview, click on the `Open Synapse Studio` button.

     <img width="550" alt="image" src="https://github.com/user-attachments/assets/302b1fd8-49a6-427e-93dc-8e952f1667e6" />

     <img width="550" alt="image" src="https://github.com/user-attachments/assets/a368036b-c859-47fc-a1c5-d045b6910790" />

### Upload Sample Data to Storage Account

!!! important
    This demo uses the storage account created with the Synapse workspace. `CREATE EXTERNAL DATA SOURCE` is not supported in the serverless SQL pool's `master` database, so create a user database first and perform the remaining operations there.

1. Create a Container in the Storage Account:
   - Go to the Azure portal and navigate to your storage account.
   - In the left-hand menu, select `Containers`.
   - Click on `+ Container` to create a new container.
   - Enter a name for the container, such as `sample-tables-container`.
   - Keep the container private and authorize the appropriate identity to read the sample files.
   - Click `Create`.

    <img width="550" alt="Create a storage container in the Azure portal" src="https://github.com/user-attachments/assets/3060045f-a515-4a27-a4c6-80bd2ba3d9ab" />

2. Navigate to the Container:
   - In the Azure portal, go to your storage account.
   - Select `Containers` from the left-hand menu.
   - Click on the container you created (e.g., `sample-tables-container`).
3. Upload the Sample CSV File:
   - Click on the `Upload` button.
   - In the upload blade, click on `Browse` to select the sample CSV file from your local machine.
   - Choose the file, click `Upload` to upload the file to the container.

    <img width="550" alt="Upload sample data to the storage container" src="https://github.com/user-attachments/assets/4fa8d1c8-e5a0-4d65-a3b5-83bf7c7118c1" />

### Create User Database

1. First, create a new database in your Synapse workspace.

     ```sql
     CREATE DATABASE {User Database Name};
     ```

     <img width="884" alt="image" src="https://github.com/user-attachments/assets/f24a4d45-6bee-46ea-bccc-b5f893044c01" />

2. Switch to the User Database: Use the newly created database.

### Create an External Data Source and File Format

1. Establish the external data source within the user database. The example without a credential assumes a Microsoft Entra user with appropriate storage permissions and pass-through access; SQL authentication and other scenarios require a supported credential. Check [storage access control](https://learn.microsoft.com/en-us/azure/synapse-analytics/sql/develop-storage-files-storage-access-control), networking, and least-privilege permissions.

     ```sql
     USE {User Database Name};

     CREATE EXTERNAL DATA SOURCE {Data Source Name}
     WITH (
         LOCATION = 'https://<your-storage-account>.dfs.core.windows.net/<your-container>/'
     );
     ```

     <img width="550" alt="image" src="https://github.com/user-attachments/assets/13f22e3b-7c68-4ed2-8a56-2752a5033869" />

2. **Create an External File Format**: As part of the same flow, define the format of the CSV file.

     ```sql
     CREATE EXTERNAL FILE FORMAT {File Format Name}
     WITH (
         FORMAT_TYPE = DELIMITEDTEXT,
         FORMAT_OPTIONS (
             FIELD_TERMINATOR = ',',
             STRING_DELIMITER = '"',
             FIRST_ROW = 2
         )
     );
     ```

     <img width="550" alt="image" src="https://github.com/user-attachments/assets/40a4c6a2-bc51-49ba-9361-bec6eb0edb9e" />

### Create an External Table

1. Create an external table that references the sample data.

     ```sql
     CREATE EXTERNAL TABLE [dbo].[Employee Data Test Brown] (
         [Employee ID] INT,
         [Employee Name] NVARCHAR(50),
         [Hire Date] DATE
     )
     WITH (
         LOCATION = 'employee data with spaces.csv',
         DATA_SOURCE = {Data Source Name},
         FILE_FORMAT = {File Format Name}
     );
     
     CREATE EXTERNAL TABLE [dbo].[Product Data Test Brown] (
         [Product ID] INT,
         [Product Name] NVARCHAR(50),
         [Release Date] DATE
     )
     WITH (
         LOCATION = 'product data with spaces.csv',
         DATA_SOURCE = {Data Source Name},
         FILE_FORMAT = {File Format Name}
     );
     ```

     <img width="550" alt="image" src="https://github.com/user-attachments/assets/841cc8b7-4c2d-4c9a-975c-fec4bb3326d8" />

2. Confirm the existence of the tables

     ```sql
     SELECT * FROM sys.external_tables
     WHERE name IN ('Product Data Test Brown', 'Employee Data Test Brown');
     ```

     <img width="240" alt="image" src="https://github.com/user-attachments/assets/9eb9e379-30a7-42b8-966d-8f8c96b31395" />

3. **Query the External Table**:  You can now query the external table to see the sample data.

     ```sql
     SELECT * FROM {Table Name};
     ```

### Create Views with Modified Tables/Column Names

> This is a demonstration, not production-ready automation. It targets only the two `dbo` sample tables and can fail on duplicate normalized names or existing views. Run only in an isolated disposable demo database after inspecting and adapting the generated SQL. It creates views, not renamed source columns.
>
> 1. **Temporary Table Creation**: A temporary table `#CreateViewStatements` is created to store the dynamic SQL statements and their corresponding row numbers. <br/>
> 2. **Inserting SQL Statements**: The script generates SQL statements to create views for the two sample tables. It uses `INFORMATION_SCHEMA.COLUMNS` to get their column names and aliases them without spaces. These statements, along with a row number, are inserted into the temporary table. <br/>
> 3. **Variable Declaration**: Variables are declared to hold the current SQL statement, the current row number, and the maximum row number. <br/>
> 4. **Getting Maximum Row Number**: The script retrieves the maximum row number from the temporary table to determine how many statements need to be executed. <br/>
> 5. **Executing SQL Statements**: A loop iterates through each row in the temporary table, retrieves the SQL statement, executes it, and increments the row number until all statements are executed. <br/>
> 6. **Cleanup**: The temporary table is dropped to clean up after the script has finished executing. <br/>

```sql
-- Create a temporary table to store the dynamic SQL statements
CREATE TABLE #CreateViewStatements (SQLStatement NVARCHAR(MAX), RowNum INT);

-- Insert dynamic SQL statements for each table with a row number
INSERT INTO #CreateViewStatements (SQLStatement, RowNum)
SELECT 
    'CREATE VIEW ' + QUOTENAME(REPLACE(TABLE_NAME, ' ', '_')) + ' AS SELECT ' +
    STRING_AGG(QUOTENAME(COLUMN_NAME) + ' AS ' + QUOTENAME(REPLACE(COLUMN_NAME, ' ', '')), ', ') +
    ' FROM dbo.' + QUOTENAME(TABLE_NAME),
    ROW_NUMBER() OVER (ORDER BY TABLE_NAME)
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN ('Employee Data Test Brown', 'Product Data Test Brown')
GROUP BY TABLE_NAME;

-- Declare variables to hold the SQL statement and row number
DECLARE @sql NVARCHAR(MAX);
DECLARE @rowNum INT = 1;
DECLARE @maxRowNum INT;

-- Get the maximum row number
SELECT @maxRowNum = MAX(RowNum) FROM #CreateViewStatements;

-- Loop through the temporary table and execute each SQL statement
WHILE @rowNum <= @maxRowNum
BEGIN
    -- Get the next SQL statement
    SELECT @sql = SQLStatement FROM #CreateViewStatements WHERE RowNum = @rowNum;

    -- Execute the SQL statement
    EXEC sp_executesql @sql;

    -- Increment the row number
    SET @rowNum = @rowNum + 1;
END;

-- Drop the temporary table
DROP TABLE #CreateViewStatements;
```

<img width="550" alt="image" src="https://github.com/user-attachments/assets/2654dcb8-d843-4000-9b32-b36f14f2a7a8" />

<img width="550" alt="image" src="https://github.com/user-attachments/assets/6f270523-adf1-4ca3-b80c-b5decd624459" />

<img width="550" alt="image" src="https://github.com/user-attachments/assets/7a5a26ff-9a5f-4c98-a337-b64ce0cc1699" />

[Back to the Azure Synapse overview](https://cloud2br-msftlearninghub.github.io/azSynapse-Dynamic-RemoveBlanks/)

[Continue to the dedicated SQL pool walkthrough](https://cloud2br-msftlearninghub.github.io/azSynapse-Dynamic-RemoveBlanks/dedicated/)
