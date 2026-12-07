USE MyUserDatabase;

CREATE EXTERNAL DATA SOURCE MyDataSourceNameTest
WITH (
    LOCATION = 'https://<your-storage-account>.dfs.core.windows.net/<your-container>/'
);
