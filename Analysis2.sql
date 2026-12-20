# churn rate

WITH churned_customer AS(
SELECT 
   customer_segment,
   COUNT(*) AS total_customers,
   SUM(CASE
     WHEN customer_status = 'Churned'
     THEN 1
    ELSE 0
   END )AS churned_customer
   FROM customers 
   GROUP BY customer_segment
)
SELECT 
    customer_segment,
    total_customers,
    churned_customer,
    CONCAT(ROUND((churned_customer*100.0)/ total_customers,2),'%') AS churn_rate
    FROM churned_customer;


# CUSTOMER TENURE AFFECT CHURN
SELECT 
   CASE 
     WHEN tenure_months <= 12 THEN 'New'
     WHEN tenure_months <= 24 THEN 'Medium'
   ELSE 'Long-Term'
  END AS tenure_group ,
  COUNT(*) AS total_customer ,
 SUM(CASE 
     WHEN customer_status = 'Churned' THEN 1 
     ELSE 0
     END)AS churned_customers ,
   
   CONCAT(ROUND(
    SUM(CASE WHEN customer_status = 'Churned' THEN 1 
    ELSE 0 END)
    *100.0/ COUNT(*),2),'%'
    ) AS churn_rate
   
    FROM customers 
    GROUP BY tenure_group 
    ORDER BY churned_customers DESC;

#City - wise customer churn rate
SELECT
    city_name,
    COUNT(*) AS total_customer,
    SUM(CASE 
      WHEN customer_status = 'Churned' THEN 1 
      ELSE 0 
     END  ) AS churned_customer,
    (ROUND(SUM(CASE WHEN
     customer_status = 'Churned' THEN 1 
     ELSE 0 END)*100.0/ COUNT(*),2))
     AS churn_rate 
     FROM customers 
     GROUP BY city_name 
     ORDER BY churn_rate DESC LIMIT 10;



#Highest churn acuisition channel
SELECT 
   acquisition_channel,
   COUNT(*) AS total_customers,
   SUM(CASE 
       WHEN customer_status = 'Churned' THEN 1
       ELSE 0 
      END)AS customer_churned ,
     ROUND(SUM(CASE
        WHEN customer_status = 'Churned' THEN 1 
        ELSE 0 
       END)*100.0/ COUNT(*),2
       )AS churn_rate 
     FROM customers 
     GROUP BY acquisition_channel 
     ORDER BY churn_rate DESC;


#Gender-wise churn analysis
SELECT 
   gender,
   COUNT(*) AS total_customer,
   SUM(CASE WHEN 
       customer_status = 'Churned' THEN 1
       ELSE 0 
      END)AS churned_customer,
    CONCAT(ROUND(SUM(CASE
                        WHEN customer_status = 'Churned' THEN 1 
                        ELSE 0
                       END)*100.0/ COUNT(*),2),'%')AS churn_rate 
            FROM  customers 
             GROUP BY gender;
    


    #Highest churn acc to age

SELECT 
  CASE 
     WHEN age <= 25 THEN 'Younger age'
     WHEN age BETWEEN 26 AND 40 THEN 'Middle age'
    ELSE 'Older Age'
   END AS age_group,
  COUNT(*) AS total_customer ,
  SUM(CASE
     WHEN customer_status = 'Churned' THEN 1
     ELSE 0
    END)AS costomer_churn ,
 CONCAT(ROUND(SUM(CASE
           WHEN customer_status = 'Churned' THEN 1 
           ELSE 0 END)*100.0/ COUNT(*),2),'%') AS churn_rate 
    FROM customers 
    GROUP BY age_group ;
  
  

#subscription wise churn
SELECT 
  s.plan_id,
  COUNT(DISTINCT c.customer_id) AS total_customers,
  COUNT(DISTINCT CASE 
     WHEN c.customer_status = 'Churned' THEN c.customer_id
     END)AS customer_churn,
   ROUND(COUNT(DISTINCT CASE 
        WHEN c.customer_status ='Churned' THEN c.customer_id
        END
   )*100.0/ COUNT(DISTINCT c.customer_id),2)AS churn_rate
  FROM customers c JOIN 
  subscriptions s  
  ON c.customer_id = s.customer_id 
  GROUP BY s.plan_id
  ORDER BY churn_rate DESC;

  #Month wise customer churn
SELECT 
  MONTH(STR_TO_DATE(churn_date,'%d-%m-%Y')) AS churn_month,
  MONTHNAME(STR_TO_DATE(churn_date,'%d-%m-%Y')) AS month_name,
  COUNT(*) AS total_customers,
  ROUND(COUNT(*)*100.0/ (SELECT COUNT(*)
  FROM customers WHERE customer_status = 'Churned'),2)
  AS churn_share_pct
      FROM customers 
      WHERE churn_date IS NOT NULL 
      AND churn_date != ''
      GROUP BY churn_month,month_name
      ORDER BY churn_share_pct DESC;



#Revenue Nexatel generate from billing month-wise
SELECT 
   billing_period_month,
   SUM(total_amount_inr )
   AS monthly_revenue
   FROM billing
   GROUP BY billing_period_month 
   ORDER BY monthly_revenue DESC;


#Payment status analysis
SELECT 
  payment_status,
  COUNT(*) AS total_invoices,
  SUM(total_amount_inr)AS total_amount 
 FROM billing 
 GROUP BY payment_status 
 ORDER BY total_amount; 

#customer segments genrate the highest revenue
SELECT 
   c.customer_segment ,
   COUNT(DISTINCT c.customer_id) 
   AS total_customers,
   ROUND(SUM(total_amount_inr),2)AS total_revenue 
   FROM customers c 
   JOIN billing b 
   ON c.customer_id = b.customer_id
   GROUP BY c.customer_segment 
   ORDER BY total_revenue DESC;


#revenue from active and churned of customer status
SELECT 
  c.customer_status,
  COUNT(DISTINCT c.customer_id)AS total_customers,
  ROUND(SUM(b.total_amount_inr),2) AS total_revenue
  FROM customers c JOIN 
  billing b ON c.customer_id = b.customer_id 
  WHERE c.customer_status IN('Active','Churned')
  GROUP BY c.customer_status 
  ORDER BY total_revenue;


#payment method mostly used
SELECT 
  payment_method,
  COUNT(*) AS total_paymnets
  FROM payments 
  GROUP BY payment_method 
  ORDER BY COUNT(*) DESC;


SELECT 
  customer_id,
  SUM(total_amount_inr) AS 
  outstanding_amount 
  FROM billing 
  WHERE payment_status <> 'Paid'
  GROUP BY customer_id 
  ORDER BY outstanding_amount DESC LIMIT 10;



#HIGHEST COLLECTD REVENUE BY PAYMENT METHOD
SELECT 
  payment_method,
  COUNT(*) AS total_payments,
  ROUND(SUM(amount_inr),2) AS 
collected_amount 
FROM payments 
GROUP BY payment_method 
ORDER BY collected_amount DESC;



# distribution of payment_status 
SELECT 
   payment_status,
   COUNT(*) AS total_payment
   FROM payments
   GROUP BY payment_status ;


# Complaints types that have highest unresolved complaints 
SELECT 
  complaint_type,
  COUNT(*) AS total_complaint ,
  SUM(CASE
      WHEN status = 'Unresolved' THEN 1 
      ELSE 0
    END)AS unresolved_complaints
  FROM complaints 
  GROUP BY complaint_type 
  ORDER BY unresolved_complaints DESC;



#complaints severity that have most unresolved complaints
SELECT 
  severity,
  COUNT(*) AS total_complaints,
  SUM(CASE
     WHEN status = 'Unresolved' THEN 1 
     ELSE 0
    END)AS unresolved_complaints 
  FROM complaints 
  GROUP BY severity 
  ORDER BY unresolved_complaints DESC;



#customer feedback satisfaction
SELECT
   feedback_category,
   COUNT(*) AS total_customer,
   ROUND(AVG(csat_score),2) AS average_csat
   FROM customer_feedback 
   GROUP BY feedback_category 
   ORDER BY average_csat ASC;


#nps score acc. to feedback category
SELECT 
  feedback_category,
  COUNT(*) AS total_feedback,

  SUM(CASE
      WHEN nps_score >= 9 THEN 1 
      ELSE 0
     END)AS promoters,

  SUM(CASE 
     WHEN nps_score <= 6 THEN 1
     ELSE 0
     END)AS detractors,

 ROUND(SUM(CASE
     WHEN nps_score >= 9 THEN 1 
     ELSE 0
     END)
     -
     SUM(CASE 
       WHEN nps_score <= 6 THEN 1
       ELSE 0
       END)*100.0/ COUNT(*),2
       )AS nps_score 

    FROM customer_feedback 
    GROUP BY feedback_category 
    ORDER BY nps_score ASC;


#contract type that has highest customers
SELECT 
   contract_type,
   COUNT(*) AS total_contracts 
   FROM contracts 
   GROUP BY contract_type 
   ORDER BY total_contracts DESC;



#Renewal contracts distribution
SELECT 
   renewal_status,
   COUNT(*)AS total_contracts 
   FROM contracts
   GROUP BY renewal_status
   ORDER BY total_contracts DESC;


#renewal rate customers
SELECT 
 contract_type,
 COUNT(*) AS total_contract,
 SUM(CASE 
   WHEN renewal_status IN ('Renewed','Auto renewed')
   THEN 1
   ELSE 0
  END)AS renewed_contracts,
 ROUND(SUM(CASE
    WHEN renewal_status IN ('Renewed','Auto renewed')
    THEN 1 ELSE 0
    END)*100.0 / COUNT(*),2)AS renewal_rate 
  FROM contracts 
  GROUP BY contract_type 
  ORDER BY renewal_rate DESC;
 


# Overall Customer retention rate
SELECT 
   COUNT(*) AS total_customers,
   SUM(CASE 
      WHEN customer_status = 'Active' THEN 1
      ELSE 0
      END) AS active_customers,
    ROUND(SUM(CASE
      WHEN customer_status = 'Active' THEN 1
      ELSE 0
      END)*100.0/ COUNT(*),2)AS retention_rate 
      FROM customers;









  
#CUSTOMER KPI SUMMARY
SELECT 
  COUNT(*) AS total_customers,

  SUM(CASE
     WHEN customer_status = 'Active' THEN 1
     ELSE 0
     END)AS active_customers,

   SUM(CASE 
      WHEN customer_status = 'Churned' THEN 1
      ELSE 0
      END)AS churned_customers,

    ROUND(
      SUM(CASE WHEN customer_status =
      'Active' THEN 1 ELSE 0 END)*100.0/ COUNT(*),2
    )AS retention_rate,

   ROUND(
    SUM(CASE 
    WHEN customer_status = 'Churned' THEN 1 
    ELSE 0 END)*100.0/ COUNT(*),2
   )AS churn_rate 

  FROM customers;


  #Revenue KPI Summary

  SELECT  
     COUNT(*) AS total_invoices,
     ROUND(SUM(total_amount_inr),2)
     AS total_billed_revenue,
     ROUND(AVG(total_amount_inr),2)AS
     average_invoice_value
     FROM billing;


  
  #Cusomer Experience KPI Summary 

  SELECT 
    COUNT(*) AS total_complaints,

    SUM(CASE 
      WHEN status = 'Resolved' THEN 1
      ELSE 0
      END )AS resolved_complaints,

    SUM(CASE 
    WHEN status = 'Unresolved' THEN 1
    ELSE 0
    END)AS unresolved_complaints
     
     FROM complaints;


     # Final NPS Summary

   SELECT 
      COUNT(*) AS total_feedback,

      SUM(CASE WHEN nps_score >= 9
      THEN 1 ELSE 0 END)AS promoters,

      SUM(CASE WHEN nps_score BETWEEN 7 AND 8
      THEN 1 ELSE 0 END)AS passives,

      SUM(CASE WHEN nps_score <= 6
      THEN 1 ELSE 0 END)AS detractors,

      ROUND(
        (SUM(CASE 
           WHEN nps_score >= 9
           THEN 1 ELSE 0 END)
           -
           SUM(CASE WHEN nps_score <= 6
           THEN 1 ELSE 0 END))
           *100.0/ COUNT(*),2)
      AS overall_nps

      FROM customer_feedback;












