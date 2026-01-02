DECLARE 
    @Server   VARCHAR(200) = 'localhost\SQLEXPRESS',
    @DB       VARCHAR(200) = 'data_warehouse',

    @view_dim_customer     VARCHAR(200) = 'gold.dim_customers',
    @view_dim_product      VARCHAR(200) = 'gold.dim_products',
    @view_fact_sales       VARCHAR(200) = 'gold.fact_sales',
    @view_product_report   VARCHAR(200) = 'gold.product_report',
    @view_report_customers VARCHAR(200) = 'gold.report_customers',

    @cmd1 VARCHAR(8000),
    @cmd2 VARCHAR(8000),
    @cmd3 VARCHAR(8000),
    @cmd4 VARCHAR(8000),
    @cmd5 VARCHAR(8000);

-- dim_customers
SET @cmd1 = 
'BCP "SELECT * FROM ' + @DB + '.' + @view_dim_customer + '" ' +
'queryout "C:\e_drive\Dsa_cpp_python\python\SQL\My_project\data_analysis\resultant_csv\dataset\dim_customers.csv" ' +
'-c -t, -r\n -T -S ' + @Server;

-- dim_products
SET @cmd2 = 
'BCP "SELECT * FROM ' + @DB + '.' + @view_dim_product + '" ' +
'queryout "C:\e_drive\Dsa_cpp_python\python\SQL\My_project\data_analysis\resultant_csv\dataset\dim_products.csv" ' +
'-c -t, -r\n -T -S ' + @Server;

-- fact_sales
SET @cmd3 = 
'BCP "SELECT * FROM ' + @DB + '.' + @view_fact_sales + '" ' +
'queryout "C:\e_drive\Dsa_cpp_python\python\SQL\My_project\data_analysis\resultant_csv\dataset\fact_sales.csv" ' +
'-c -t, -r\n -T -S ' + @Server;

-- product_report
SET @cmd4 = 
'BCP "SELECT * FROM ' + @DB + '.' + @view_product_report + '" ' +
'queryout "C:\e_drive\Dsa_cpp_python\python\SQL\My_project\data_analysis\resultant_csv\dataset\product_report.csv" ' +
'-c -t, -r\n -T -S ' + @Server;

-- report_customers
SET @cmd5 = 
'BCP "SELECT * FROM ' + @DB + '.' + @view_report_customers + '" ' +
'queryout "C:\e_drive\Dsa_cpp_python\python\SQL\My_project\data_analysis\resultant_csv\dataset\report_customers.csv" ' +
'-c -t, -r\n -T -S ' + @Server;

EXEC xp_cmdshell @cmd1;
EXEC xp_cmdshell @cmd2;
EXEC xp_cmdshell @cmd3;
EXEC xp_cmdshell @cmd4;
EXEC xp_cmdshell @cmd5;
