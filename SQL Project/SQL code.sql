CREATE DATABASE credit_risk_analysis;
USE credit_risk_analysis;
# Creating Table
CREATE TABLE credit_risk(
person_age INT,
person_income INT,
person_home_ownership VARCHAR(50),
person_emp_length DECIMAL(5,1),
loan_intent VARCHAR(50),
loan_grade VARCHAR(5),
loan_amnt INT,
loan_int_rate DECIMAL(5,2),
loan_status INT,
loan_percent_income DECIMAL(5,2),
cb_person_default_on_file CHAR(1),
cb_person_cred_hist_length INT
);

#Cleaning the dataset
SELECT COUNT(*) AS total_rows
FROM credit_risk;

SELECT *
FROM credit_risk
LIMIT 10;

DESCRIBE credit_risk;

SELECT
COUNT(*) AS total_records
FROM credit_risk;

SELECT
SUM(person_age IS NULL) AS age_nulls,
SUM(person_income IS NULL) AS income_nulls,
SUM(person_emp_length IS NULL) AS emp_length_nulls,
SUM(loan_int_rate IS NULL) AS interest_rate_nulls,
SUM(loan_percent_income IS NULL) AS loan_percent_nulls
FROM credit_risk;

SELECT COUNT(*) AS total_rows
FROM credit_risk;

#Age Analysis
SELECT
MIN(person_age) AS min_age,
MAX(person_age) AS max_age,
ROUND(AVG(person_age),2) AS avg_age
FROM credit_risk;

#Employee Length Analysis
SELECT
MIN(person_emp_length) AS min_emp_length,
MAX(person_emp_length) AS max_emp_length,
ROUND(AVG(person_emp_length),2) AS avg_emp_length
FROM credit_risk;

#Loan Status Distribution
SELECT
loan_status,
COUNT(*) AS total_customers
FROM credit_risk
GROUP BY loan_status;

#Loan Grade Distribution
SELECT
loan_grade,
COUNT(*) AS total_loans
FROM credit_risk
GROUP BY loan_grade
ORDER BY loan_grade;

# Default Rate by Loan Grade
SELECT
    loan_grade,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(100 * SUM(loan_status) / COUNT(*), 2) AS default_rate
FROM credit_risk
GROUP BY loan_grade
ORDER BY loan_grade;

#Age outliers
SELECT *
FROM credit_risk
WHERE person_age > 80
ORDER BY person_age DESC;

#Employment Length Outliers
SELECT *
FROM credit_risk
WHERE person_emp_length > 50
ORDER BY person_emp_length DESC;

#VIEW
CREATE VIEW vw_credit_risk_clean AS
SELECT *
FROM credit_risk
WHERE person_age BETWEEN 20 AND 80
AND person_emp_length BETWEEN 0 AND 50;

SELECT
    loan_grade,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(
        100 * SUM(loan_status) / COUNT(*),
        2
    ) AS default_rate
FROM vw_credit_risk_clean
GROUP BY loan_grade
ORDER BY loan_grade;

#Loan Purpose Risk
SELECT
    loan_intent,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(
        100 * SUM(loan_status) / COUNT(*),
        2
    ) AS default_rate
FROM vw_credit_risk_clean
GROUP BY loan_intent
ORDER BY default_rate DESC;

#Previous Default Impact
SELECT
    cb_person_default_on_file,
    COUNT(*) AS customers,
    SUM(loan_status) AS defaults,
    ROUND(
        100 * SUM(loan_status) / COUNT(*),
        2
    ) AS default_rate
FROM vw_credit_risk_clean
GROUP BY cb_person_default_on_file;

#Creating risk segments
CREATE VIEW vw_risk_segments AS
SELECT *,
CASE
    WHEN loan_grade IN ('A','B')
         AND cb_person_default_on_file='N'
    THEN 'Low Risk'

    WHEN loan_grade IN ('C','D')
    THEN 'Medium Risk'

    ELSE 'High Risk'
END AS risk_segment
FROM vw_credit_risk_clean;

#Analysing risk segment
SELECT
risk_segment,
COUNT(*) customers,
SUM(loan_status) defaults,
ROUND(
100 * SUM(loan_status)/COUNT(*),
2
) default_rate
FROM vw_risk_segments
GROUP BY risk_segment; 

#Creating income segment
CREATE VIEW vw_income_segments AS
SELECT *,
CASE
    WHEN person_income < 40000 THEN 'Low Income'
    WHEN person_income < 80000 THEN 'Middle Income'
    ELSE 'High Income'
END AS income_group
FROM vw_credit_risk_clean;

SELECT
income_group,
COUNT(*) customers,
SUM(loan_status) defaults,
ROUND(
100 * SUM(loan_status)/COUNT(*),
2
) default_rate
FROM vw_income_segments
GROUP BY income_group;

#views for powerbi
#loan grade analysis
CREATE VIEW vw_grade_analysis AS
SELECT
    loan_grade,
    COUNT(*) AS total_loans,
    SUM(loan_status) AS defaults,
    ROUND(AVG(loan_amnt),0) avg_loan_amount,
    ROUND(AVG(loan_int_rate),2) avg_interest_rate,
    ROUND(100*SUM(loan_status)/COUNT(*),2) default_rate
FROM vw_credit_risk_clean
GROUP BY loan_grade;

#loan intent analysis
CREATE VIEW vw_intent_analysis AS
SELECT
    loan_intent,
    COUNT(*) total_loans,
    SUM(loan_status) defaults,
    ROUND(AVG(loan_amnt),0) avg_loan_amount,
    ROUND(100*SUM(loan_status)/COUNT(*),2) default_rate
FROM vw_credit_risk_clean
GROUP BY loan_intent;

#home ownership analysis
CREATE VIEW vw_home_ownership_analysis AS
SELECT
    person_home_ownership,
    COUNT(*) customers,
    SUM(loan_status) defaults,
    ROUND(AVG(person_income),0) avg_income,
    ROUND(100*SUM(loan_status)/COUNT(*),2) default_rate
FROM vw_credit_risk_clean
GROUP BY person_home_ownership;

#credit history analysis
CREATE VIEW vw_credit_history_analysis AS
SELECT
CASE
    WHEN cb_person_cred_hist_length <= 3 THEN '0-3 Years'
    WHEN cb_person_cred_hist_length <= 6 THEN '4-6 Years'
    WHEN cb_person_cred_hist_length <= 10 THEN '7-10 Years'
    ELSE '10+ Years'
END AS credit_history_group,

COUNT(*) customers,
SUM(loan_status) defaults,

ROUND(
100*SUM(loan_status)/COUNT(*),
2
) default_rate

FROM vw_credit_risk_clean

GROUP BY credit_history_group;