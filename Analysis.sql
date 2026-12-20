/*USE nexatel_analytics;

SHOW TABLES;

SELECT 
   TABLE_NAME,
   TABLE_ROWS 
  FROM INFORMATION_SCHEMA.TABLES 
  WHERE TABLE_SCHEMA = 'nexatel_analytics'; */

# DATABASE VERIFICATION

SELECT COUNT(*) AS total_records 
   FROM billing;

SELECT COUNT(*) AS total_records 
FROM customers;

SELECT COUNT(*) AS total_records 
FROM cities;

SELECT COUNT(*) AS total_records 
FROM complaints;

SELECT COUNT(*) AS total_records 
FROM contracts;


SELECT COUNT(*) AS total_records 
FROM customer_feedback;

SELECT COUNT(*) AS total_records 
FROM data_quality_issue_log;

SELECT COUNT(*) AS total_records 
FROM devices;

SELECT COUNT(*) AS total_records 
FROM employees;

SELECT COUNT(*) AS total_records 
FROM marketing_campaigns;

SELECT COUNT(*) AS total_records 
FROM network_quality;

SELECT COUNT(*) AS total_records 
FROM payments;

SELECT COUNT(*) AS total_records 
FROM plan_history;

SELECT COUNT(*) AS total_records 
FROM plans;

SELECT COUNT(*) AS total_records 
FROM recharges;

SELECT COUNT(*) AS total_records 
FROM regions;

SELECT COUNT(*) AS total_records 
FROM retention_campaigns;

SELECT COUNT(*) AS total_records 
FROM states;

SELECT COUNT(*) AS total_records 
FROM subscriptions;

SELECT COUNT(*) AS total_records 
FROM support_tickets;

SELECT COUNT(*) AS total_records 
FROM usage_data;

SELECT COUNT(*) AS total_records 
FROM usage_sms;

SELECT COUNT(*) AS total_records 
FROM usage_voice;

# Total Customers and churned customer and churn rate
WITH Company_detail AS(
SELECT COUNT(*) AS total_customers,
   SUM(CASE 
     WHEN customer_status = 'Churned' THEN 1
      ELSE 0
      END) AS churned_customers 
    FROM customers)
SELECT 
    total_customers,churned_customers,
    CONCAT(ROUND((churned_customers*100.0)/total_customers ,2),'%')
    AS churn_rate
  FROM Company_detail;


# HIGH Churn customer acc. to segment
SELECT 
     customer_segment,
     COUNT(*) AS total_customers,
     SUM(CASE
         WHEN customer_status = 'Churned' THEN 1 
         ELSE 0 
       END) AS churned_customers 
     FROM customers 
    GROUP BY customer_segment 
    ORDER BY churned_customers DESC;


WITH customer_segments AS(
    SELECT 
     customer_segment,
     COUNT(*) AS total_customers,
     SUM(CASE
         WHEN customer_status = 'Churned' THEN 1 
         ELSE 0 
       END) AS churned_customers 
     FROM customers
      GROUP BY customer_segment  )
SELECT 
customer_segment,
total_customers,
churned_customers,
   CONCAT(ROUND((churned_customers*100.0)/total_customers,2),'%') 
   AS churn_rate_segment 
   FROM customer_segments 
   ORDER BY (churned_customers*100.0)/ total_customers DESC;

