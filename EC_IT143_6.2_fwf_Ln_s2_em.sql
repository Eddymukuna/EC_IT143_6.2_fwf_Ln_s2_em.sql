USE EC_IT143_DA;
GO

/*****************************************************************************************************************
NAME:    EC_IT143_6.2_fwf_ln_em
PURPOSE: Part 2 of 2 - Walks through Steps 1-8 to extract the last name from ContactName and create
         dbo.udf_parse_last_name on dbo.t_w3_schools_customers.
MODIFICATION LOG:
Ver      Date        Author        Description
-----   ----------   -----------   -------------------------------------------------------------------------------
1.0     12/03/2026   EM            1. Last Name scalar UDF workflow (Steps 1-8) for Fun with Functions
RUNTIME: 
~1s
NOTES: 
Uses CHARINDEX, LEN, and RIGHT to extract characters after the first space.
******************************************************************************************************************/

-- Step 1: Start with a question (EC_IT143_6.2_fwf_ln_s1_em.sql)
-- Q: How do I extract the last name from the ContactName column in dbo.t_w3_schools_customers?

-- Step 2: Begin creating an answer (EC_IT143_6.2_fwf_ln_s2_em.sql)
-- A: Last names appear after the space in ContactName (or the full string if no space exists).
-- Next step: Query ContactName and use CHARINDEX with LEN and RIGHT to extract the trailing name.

-- Step 3: Create an ad hoc SQL query (EC_IT143_6.2_fwf_ln_s3_em.sql)
SELECT ContactName
FROM dbo.t_w3_schools_customers;
GO

-- Step 4: Research and test a solution (EC_IT143_6.2_fwf_ln_s4_em.sql)
-- Research source: https://stackoverflow.com/questions/5145791/extracting-first-name-and-last-name
SELECT ContactName,
       CASE
           WHEN CHARINDEX(' ', LTRIM(RTRIM(ContactName))) > 0
               THEN RIGHT(LTRIM(RTRIM(ContactName)), LEN(LTRIM(RTRIM(ContactName))) - CHARINDEX(' ', LTRIM(RTRIM(ContactName))))
           ELSE LTRIM(RTRIM(ContactName))
       END AS last_name
FROM dbo.t_w3_schools_customers;
GO

-- Step 5: Create user-defined scalar function (EC_IT143_6.2_fwf_ln_s5_em.sql)
CREATE OR ALTER FUNCTION dbo.udf_parse_last_name (@v_combined_name AS VARCHAR(500))
RETURNS VARCHAR(100)
AS
BEGIN
    DECLARE @v_cleaned_name AS VARCHAR(500);
    DECLARE @v_last_name    AS VARCHAR(100);

    SET @v_cleaned_name = LTRIM(RTRIM(@v_combined_name));

    IF CHARINDEX(' ', @v_cleaned_name) > 0
        SET @v_last_name = RIGHT(@v_cleaned_name, LEN(@v_cleaned_name) - CHARINDEX(' ', @v_cleaned_name));
    ELSE
        SET @v_last_name = @v_cleaned_name;

    RETURN @v_last_name;
END;
GO

-- Step 6: Compare UDF results to ad hoc query results (EC_IT143_6.2_fwf_ln_s6_em.sql)
SELECT ContactName,
       CASE
           WHEN CHARINDEX(' ', LTRIM(RTRIM(ContactName))) > 0
               THEN RIGHT(LTRIM(RTRIM(ContactName)), LEN(LTRIM(RTRIM(ContactName))) - CHARINDEX(' ', LTRIM(RTRIM(ContactName))))
           ELSE LTRIM(RTRIM(ContactName))
       END AS ad_hoc_last_name,
       dbo.udf_parse_last_name(ContactName) AS udf_last_name
FROM dbo.t_w3_schools_customers;
GO

-- Step 7: Perform a "0 results expected" test (EC_IT143_6.2_fwf_ln_s7_em.sql)
WITH s1 AS (
    SELECT ContactName,
           CASE
               WHEN CHARINDEX(' ', LTRIM(RTRIM(ContactName))) > 0
                   THEN RIGHT(LTRIM(RTRIM(ContactName)), LEN(LTRIM(RTRIM(ContactName))) - CHARINDEX(' ', LTRIM(RTRIM(ContactName))))
               ELSE LTRIM(RTRIM(ContactName))
           END AS ad_hoc_last_name,
           dbo.udf_parse_last_name(ContactName) AS udf_last_name
    FROM dbo.t_w3_schools_customers
)
SELECT s1.*
FROM s1
WHERE s1.ad_hoc_last_name <> s1.udf_last_name; -- Expected: 0 rows
GO

-- Step 8: Ask the next question (EC_IT143_6.2_fwf_ln_s8_em.sql)
-- Q: How do I keep track of when a record was last modified in dbo.t_w3_schools_customers?
GO