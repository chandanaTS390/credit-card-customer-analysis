-- Credit Card Customer Churn Analysis | SQLite | table: customers

-- Q1. Overall KPIs
SELECT COUNT(*) AS total_customers, SUM(Churn) AS churned_customers,
       ROUND(100.0 * SUM(Churn) / COUNT(*), 1) AS churn_rate_pct,
       ROUND(AVG(Credit_Limit), 0) AS avg_credit_limit,
       ROUND(AVG(Total_Trans_Amt), 0) AS avg_spend
FROM customers;

-- Q2. Churn by card category
SELECT Card_Category, COUNT(*) AS customers, SUM(Churn) AS churned,
       ROUND(100.0 * SUM(Churn) / COUNT(*), 1) AS churn_rate_pct
FROM customers
GROUP BY Card_Category
ORDER BY churn_rate_pct DESC;

-- Q3. Churn by months inactive
SELECT Months_Inactive_12_mon AS months_inactive, COUNT(*) AS customers,
       ROUND(100.0 * SUM(Churn) / COUNT(*), 1) AS churn_rate_pct
FROM customers
GROUP BY Months_Inactive_12_mon
ORDER BY months_inactive;

-- Q4. Behaviour of churned vs existing customers
SELECT Attrition_Flag, COUNT(*) AS customers,
       ROUND(AVG(Total_Trans_Ct), 1) AS avg_transactions,
       ROUND(AVG(Total_Trans_Amt), 0) AS avg_amount,
       ROUND(AVG(Total_Relationship_Count), 1) AS avg_products_held,
       ROUND(AVG(Contacts_Count_12_mon), 1) AS avg_bank_contacts
FROM customers
GROUP BY Attrition_Flag;

-- Q5. Rule-based risk tiers (CTE)
WITH flagged AS (
    SELECT *,
           CASE
               WHEN Months_Inactive_12_mon >= 3 AND Total_Trans_Ct < 50 THEN 'High'
               WHEN Months_Inactive_12_mon >= 3 OR Total_Trans_Ct < 50 THEN 'Medium'
               ELSE 'Low'
           END AS risk_tier
    FROM customers
)
SELECT risk_tier, COUNT(*) AS customers, SUM(Churn) AS churned,
       ROUND(100.0 * SUM(Churn) / COUNT(*), 1) AS churn_rate_pct,
       ROUND(100.0 * SUM(Churn) / (SELECT SUM(Churn) FROM customers), 1) AS share_of_all_churn_pct
FROM flagged
GROUP BY risk_tier
ORDER BY churn_rate_pct DESC;

-- Q6. Income categories ranked by churn rate (window function)
WITH inc AS (
    SELECT Income_Category, COUNT(*) AS customers, SUM(Churn) AS churned,
           ROUND(100.0 * SUM(Churn) / COUNT(*), 1) AS churn_rate_pct
    FROM customers
    GROUP BY Income_Category
)
SELECT Income_Category, customers, churned, churn_rate_pct,
       RANK() OVER (ORDER BY churn_rate_pct DESC) AS churn_rank
FROM inc;