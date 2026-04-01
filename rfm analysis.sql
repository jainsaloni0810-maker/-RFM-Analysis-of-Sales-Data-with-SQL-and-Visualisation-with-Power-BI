-- rfm analysis

WITH rfm_calculation AS (
    SELECT
        CUSTOMERNAME,
        DATEDIFF(DAY, MAX(ORDERDATE), GETDATE()) AS Recency,
        COUNT(DISTINCT ORDERNUMBER) AS Frequency,
        SUM(SALES) AS Monetary
    FROM dbo.sales_data
    WHERE STATUS NOT IN ('Cancelled')
    GROUP BY CUSTOMERNAME
),
rfm_quartiles AS (
    SELECT
        CUSTOMERNAME,
        Recency,
        Frequency,
        Monetary,
        NTILE(4) OVER (ORDER BY Recency DESC) AS R_Quartile,
        NTILE(4) OVER (ORDER BY Frequency ASC) AS F_Quartile,
        NTILE(4) OVER (ORDER BY Monetary ASC) AS M_Quartile
    FROM rfm_calculation
),
rfm_score AS (
    SELECT
        CUSTOMERNAME,
        Recency,
        Frequency,
        Monetary,
        R_Quartile,
        F_Quartile,
        M_Quartile,
        CONCAT(R_Quartile, F_Quartile, M_Quartile) AS RFM_Score,
        CASE
            WHEN R_Quartile = 4 AND F_Quartile = 4 AND M_Quartile = 4 THEN 'Champions'
            WHEN R_Quartile >= 3 AND F_Quartile >= 3 AND M_Quartile >= 3 THEN 'Loyal'
            WHEN R_Quartile = 1 AND F_Quartile >= 3 THEN 'At Risk'
            WHEN R_Quartile = 1 AND F_Quartile = 1 THEN 'Lost'
            ELSE 'Others'
        END AS Customer_Segment
    FROM rfm_quartiles
)

INSERT INTO dbo.rfm_analysis (CUSTOMERNAME, Recency, Frequency, Monetary, R_Quartile, F_Quartile, M_Quartile, RFM_Score, Customer_Segment)
SELECT CUSTOMERNAME, Recency, Frequency, Monetary, R_Quartile, F_Quartile, M_Quartile, RFM_Score, Customer_Segment
FROM rfm_score;


SELECT * FROM rfm_score
ORDER BY RFM_Score DESC;

CREATE TABLE dbo.rfm_analysis (
    CUSTOMERNAME NVARCHAR(255),
    Recency INT,
    Frequency INT,
    Monetary FLOAT,
    R_Quartile INT,
    F_Quartile INT,
    M_Quartile INT,
    RFM_Score NVARCHAR(10),
    Customer_Segment NVARCHAR(20)
);

SELECT * FROM rfm_analysis
ORDER BY RFM_Score DESC;
