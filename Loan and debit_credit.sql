SHOW VARIABLES LIKE "secure_file_priv";
-- 1. Create and select the project schema
CREATE DATABASE IF NOT EXISTS banking_project;
USE banking_project;

-- 2. Create and load Debit & Credit table (100,000 rows)
DROP TABLE IF EXISTS debit_credit_data;
CREATE TABLE debit_credit_data (
    customer_id VARCHAR(50),
    customer_name VARCHAR(100),
    account_number BIGINT,
    transaction_date DATE,
    transaction_type VARCHAR(20),
    amount DECIMAL(15, 2),
    balance DECIMAL(15, 2),
    description VARCHAR(150),
    branch VARCHAR(100),
    transaction_method VARCHAR(50),
    currency VARCHAR(10),
    bank_name VARCHAR(100)
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Debit_Credit_Data.csv'
INTO TABLE debit_credit_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 3. Create and load Loan Analytics table (65,535 rows, 51 columns)
DROP TABLE IF EXISTS loan_data;
CREATE TABLE loan_data (
    account_id VARCHAR(30),
    age VARCHAR(20),
    bh_name VARCHAR(100),
    bank_name VARCHAR(50),
    branch_name VARCHAR(100),
    caste VARCHAR(30),
    center_id INT,
    city VARCHAR(100),
    client_id INT,
    client_name VARCHAR(100),
    close_client VARCHAR(10),
    closed_date DATE,
    credit_officer_name VARCHAR(100),
    date_of_birth DATE,
    disb_by VARCHAR(100),
    disbursement_date DATE,
    disbursement_date_years VARCHAR(20),
    gender_id VARCHAR(20),
    home_ownership VARCHAR(30),
    loan_status VARCHAR(50),
    loan_transfer_date VARCHAR(20),
    next_meeting_date DATE,
    product_code VARCHAR(20),
    grade VARCHAR(20),
    sub_grade VARCHAR(20),
    product_id VARCHAR(30),
    purpose_category VARCHAR(50),
    region_name VARCHAR(100),
    religion VARCHAR(30),
    verification_status VARCHAR(30),
    state_abbr VARCHAR(10),
    state_name VARCHAR(50),
    transfer_logic VARCHAR(40),
    is_delinquent_loan VARCHAR(5),
    is_default_loan VARCHAR(5),
    age_t INT,
    delinq_2_yrs INT,
    application_type VARCHAR(30),
    loan_amount DECIMAL(15, 2),
    funded_amount DECIMAL(15, 2),
    funded_amount_inv DECIMAL(15, 2),
    term VARCHAR(20),
    int_rate DECIMAL(10, 4),
    total_pymnt DECIMAL(15, 4),
    total_pymnt_inv DECIMAL(15, 4),
    total_rec_prncp DECIMAL(15, 2),
    total_fees DECIMAL(15, 2),
    total_rec_int DECIMAL(15, 2),
    total_rec_late_fee DECIMAL(15, 2),
    recoveries DECIMAL(15, 2),
    collection_recovery_fee DECIMAL(15, 2)
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Loan_Data.csv'
INTO TABLE loan_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    account_id, age, bh_name, bank_name, branch_name, @caste, @center_id, city, client_id, client_name,
    close_client, @closed_date, @credit_officer, @dob, @disb_by, @disb_date, disbursement_date_years,
    gender_id, @home_own, loan_status, loan_transfer_date, @next_meet, product_code, @grade, @sub_grade,
    product_id, purpose_category, region_name, @religion, @ver_status, state_abbr, state_name,
    transfer_logic, is_delinquent_loan, is_default_loan, @age_t, delinq_2_yrs, application_type,
    loan_amount, funded_amount, funded_amount_inv, @term, @int_rate, total_pymnt, total_pymnt_inv,
    total_rec_prncp, total_fees, total_rec_int, total_rec_late_fee, recoveries, collection_recovery_fee
)
SET
    center_id           = NULLIF(TRIM(@center_id), ''),
    age_t               = NULLIF(TRIM(@age_t), ''),
    closed_date         = STR_TO_DATE(NULLIF(TRIM(@closed_date), ''), '%d-%m-%Y'),
    date_of_birth       = STR_TO_DATE(NULLIF(TRIM(@dob), ''), '%d-%m-%Y'),
    disbursement_date   = STR_TO_DATE(NULLIF(TRIM(@disb_date), ''), '%d-%m-%Y'),
    next_meeting_date   = STR_TO_DATE(NULLIF(TRIM(@next_meet), ''), '%d-%m-%Y'),
    term                = TRIM(@term),
    int_rate            = CAST(REPLACE(TRIM(@int_rate), '%', '') AS DECIMAL(10, 4)),
    caste               = COALESCE(NULLIF(TRIM(@caste), ''), 'Not Specified'),
    credit_officer_name = COALESCE(NULLIF(TRIM(@credit_officer), ''), 'Not Specified'),
    disb_by             = COALESCE(NULLIF(TRIM(@disb_by), ''), 'Not Specified'),
    home_ownership      = COALESCE(NULLIF(TRIM(@home_own), ''), 'Not Specified'),
    grade               = COALESCE(NULLIF(TRIM(@grade), ''), 'Not Specified'),
    sub_grade           = COALESCE(NULLIF(TRIM(@sub_grade), ''), 'Not Specified'),
    religion            = COALESCE(NULLIF(TRIM(@religion), ''), 'Not Specified'),
    verification_status = COALESCE(NULLIF(TRIM(@ver_status), ''), 'Not Specified');
    SELECT COUNT(*) AS loan_rows FROM loan_data;
SHOW WARNINGS LIMIT 10;
SELECT COUNT(*) AS debit_credit_rows FROM debit_credit_data;
SELECT COUNT(*) AS loan_rows FROM loan_data;
USE banking_project;

-- 1. Total Loan Amount Funded
SELECT ROUND(SUM(funded_amount), 2) AS total_loan_amount_funded
FROM loan_data;

-- 2. Total Loans
SELECT COUNT(account_id) AS total_loans
FROM loan_data;

-- 3. Total Collection
SELECT ROUND(SUM(total_pymnt), 2) AS total_collection
FROM loan_data;

-- 4. Total Interest
SELECT ROUND(SUM(total_rec_int), 2) AS total_interest
FROM loan_data;

-- 5. Branch-Wise Performance (Interest, Fees, Total Revenue)
SELECT 
    branch_name,
    COUNT(account_id) AS total_loans,
    ROUND(SUM(total_rec_int), 2) AS total_interest,
    ROUND(SUM(total_fees + total_rec_late_fee + collection_recovery_fee), 2) AS total_fees,
    ROUND(SUM(total_rec_int + total_fees + total_rec_late_fee + collection_recovery_fee), 2) AS total_revenue
FROM loan_data
GROUP BY branch_name
ORDER BY total_revenue DESC;

-- 6. State-Wise Loan
SELECT 
    state_name,
    COUNT(account_id) AS total_loans,
    ROUND(SUM(funded_amount), 2) AS total_funded_amount
FROM loan_data
GROUP BY state_name
ORDER BY total_funded_amount DESC;

-- 7. Religion-Wise Loan
SELECT 
    religion,
    COUNT(account_id) AS total_loans,
    ROUND(SUM(funded_amount), 2) AS total_funded_amount
FROM loan_data
GROUP BY religion
ORDER BY total_loans DESC;

-- 8. Product Group-Wise Loan
SELECT 
    purpose_category AS product_group,
    COUNT(account_id) AS total_loans,
    ROUND(SUM(funded_amount), 2) AS total_funded_amount
FROM loan_data
GROUP BY purpose_category
ORDER BY total_funded_amount DESC;

-- 9. Disbursement Trend
SELECT 
    YEAR(disbursement_date) AS disb_year,
    MONTH(disbursement_date) AS disb_month_num,
    DATE_FORMAT(disbursement_date, '%b-%Y') AS disb_month,
    COUNT(account_id) AS total_loans,
    ROUND(SUM(funded_amount), 2) AS total_funded_amount
FROM loan_data
GROUP BY disb_year, disb_month_num, disb_month
ORDER BY disb_year, disb_month_num;

-- 10. Grade-Wise Loan
SELECT 
    grade,
    COUNT(account_id) AS total_loans,
    ROUND(SUM(funded_amount), 2) AS total_funded_amount
FROM loan_data
GROUP BY grade
ORDER BY grade;

-- 11. Count of Default Loan
SELECT COUNT(*) AS default_loan_count
FROM loan_data
WHERE is_default_loan = 'Y';

-- 12. Count of Delinquent Clients
SELECT COUNT(DISTINCT client_id) AS delinquent_client_count
FROM loan_data
WHERE is_delinquent_loan = 'Y';

-- 13. Delinquent Loans Rate
SELECT 
    CONCAT(ROUND((SUM(CASE WHEN is_delinquent_loan = 'Y' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2), '%') AS delinquent_loan_rate
FROM loan_data;

-- 14. Default Loan Rate
SELECT 
    CONCAT(ROUND((SUM(CASE WHEN is_default_loan = 'Y' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2), '%') AS default_loan_rate
FROM loan_data;

-- 15. Loan Status-Wise Loan
SELECT 
    loan_status,
    COUNT(account_id) AS total_loans,
    ROUND(SUM(funded_amount), 2) AS total_funded_amount
FROM loan_data
GROUP BY loan_status
ORDER BY total_loans DESC;

-- 16. Age Group-Wise Loan
SELECT 
    age AS age_group,
    COUNT(account_id) AS total_loans,
    ROUND(SUM(funded_amount), 2) AS total_funded_amount
FROM loan_data
GROUP BY age
ORDER BY age;

-- 17. No Verified Loan
SELECT COUNT(*) AS no_verified_loan_count
FROM loan_data
WHERE verification_status = 'Not Verified';

-- 18. Loan Maturity
SELECT 
    term AS loan_maturity,
    COUNT(account_id) AS total_loans,
    ROUND(SUM(funded_amount), 2) AS total_funded_amount
FROM loan_data
GROUP BY term
ORDER BY term;


USE banking_project;

-- 1. Total Credit Amount
SELECT ROUND(SUM(amount), 2) AS total_credit_amount
FROM debit_credit_data
WHERE transaction_type = 'Credit';

-- 2. Total Debit Amount
SELECT ROUND(SUM(amount), 2) AS total_debit_amount
FROM debit_credit_data
WHERE transaction_type = 'Debit';

-- 3. Credit to Debit Ratio
SELECT 
    ROUND(
        SUM(CASE WHEN transaction_type = 'Credit' THEN amount ELSE 0 END) /
        NULLIF(SUM(CASE WHEN transaction_type = 'Debit' THEN amount ELSE 0 END), 0),
    4) AS credit_to_debit_ratio
FROM debit_credit_data;

-- 4. Net Transaction Amount
SELECT 
    ROUND(
        SUM(CASE WHEN transaction_type = 'Credit' THEN amount ELSE 0 END) -
        SUM(CASE WHEN transaction_type = 'Debit' THEN amount ELSE 0 END),
    2) AS net_transaction_amount
FROM debit_credit_data;

-- 5. Account Activity Ratio
SELECT 
    ROUND(COUNT(*) / NULLIF(SUM(balance), 0), 6) AS account_activity_ratio
FROM debit_credit_data;

-- 6A. Transactions per Month
SELECT 
    YEAR(transaction_date) AS txn_year,
    MONTH(transaction_date) AS txn_month_num,
    MONTHNAME(transaction_date) AS txn_month,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 2) AS total_amount
FROM debit_credit_data
GROUP BY txn_year, txn_month_num, txn_month
ORDER BY txn_year, txn_month_num;

-- 6B. Transactions per Day of Week
SELECT 
    DAYOFWEEK(transaction_date) AS day_num,
    DAYNAME(transaction_date) AS day_of_week,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 2) AS total_amount
FROM debit_credit_data
GROUP BY day_num, day_of_week
ORDER BY day_num;

-- 7. Total Transaction Amount by Branch
SELECT 
    branch,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 2) AS total_transaction_amount
FROM debit_credit_data
GROUP BY branch
ORDER BY total_transaction_amount DESC;