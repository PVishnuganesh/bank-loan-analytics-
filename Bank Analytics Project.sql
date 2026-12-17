Use finance_dataset;
-- Combine finance_1 and finance_2 as loan_data

CREATE OR REPLACE VIEW loan_data AS
SELECT
    f1.*,
    f2.delinq_2yrs,
    f2.earliest_cr_line,
    f2.inq_last_6mths,
    f2.mths_since_last_delinq,
    f2.mths_since_last_record,
    f2.open_acc,
    f2.pub_rec,
    f2.revol_bal,
    f2.revol_util,
    f2.total_acc,
    f2.initial_list_status,
    f2.out_prncp,
    f2.out_prncp_inv,
    f2.total_pymnt,
    f2.total_pymnt_inv,
    f2.total_rec_prncp,
    f2.total_rec_int,
    f2.total_rec_late_fee,
    f2.recoveries,
    f2.collection_recovery_fee,
    f2.last_pymnt_d,
    f2.last_pymnt_amnt,
    f2.next_pymnt_d,
    f2.last_credit_pull_d
FROM finance_1 f1
LEFT JOIN finance_2 f2
ON f1.id = f2.id;
SELECT COUNT(*) FROM loan_data;
select count(*) from finance_1;
select count(*) from finance_2;

-- KPI Cards

SELECT
    COUNT(DISTINCT id) AS total_loan_applications,
    SUM(loan_amnt) AS total_loan_amount,
    SUM(funded_amnt) AS total_funded_amount,
    SUM(total_pymnt) AS total_amount_received,
    AVG(
        CAST(REPLACE(int_rate, '%', '') AS DECIMAL(10,2))
    ) AS average_interest_rate,
    AVG(dti) AS average_dti,
    (COUNT(DISTINCT CASE
            WHEN loan_status = 'Fully Paid' THEN id
        END)
        / COUNT(DISTINCT id)
    ) * 100 AS fully_paid_loan_percentage
FROM loan_data;

-- 1. Year wise loan amount

SELECT
    YEAR(STR_TO_DATE(issue_d, '%d-%m-%Y')) AS loan_year,
    SUM(loan_amnt) AS total_loan_amount
FROM loan_data
WHERE
    (@loan_year IS NULL OR
     YEAR(STR_TO_DATE(issue_d, '%d-%m-%Y')) = @loan_year)
GROUP BY loan_year
ORDER BY loan_year;

-- Year filter
SET @loan_year = null;

-- 2. Grade and sub grade wise revol_bal
SELECT
    grade,
    sub_grade,
    SUM(revol_bal) AS total_revolving_balance
FROM loan_data
WHERE
    (@grade IS NULL OR grade = @grade)
    AND
    (@sub_grade IS NULL OR sub_grade = @sub_grade)
GROUP BY
    grade,
    sub_grade
ORDER BY
    grade,
    sub_grade;
    
-- Grade Filter
SET @grade = null;
SET @sub_grade = NULL;

-- 3. Total Payment for Verified Status Vs Total Payment for Non Verified Status
SELECT
    verification_group,
    SUM(total_pymnt) AS total_payment
FROM
(
    SELECT
        CASE
            WHEN verification_status IN ('Verified', 'Source Verified')
            THEN 'Verified'
            ELSE 'Not Verified'
        END AS verification_group,
        total_pymnt
    FROM loan_data
) AS verification_data
WHERE
    (@verification IS NULL
     OR verification_group = @verification)
GROUP BY verification_group;

-- Verification status filter
SET @verification = null;

-- 4. State wise and last_credit_pull_d wise loan status


SELECT
    addr_state AS state,
    YEAR(
        STR_TO_DATE(
            CONCAT('01-', TRIM(last_credit_pull_d)),
            '%d-%b-%y'
        )
    ) AS credit_pull_year,
    loan_status,
    COUNT(id) AS total_loans
FROM loan_data
WHERE
    (@state IS NULL OR addr_state = @state)
    AND (@loan_status IS NULL OR loan_status = @loan_status)
    AND (
        @credit_pull_year IS NULL
        OR YEAR(
            STR_TO_DATE(
                CONCAT('01-', TRIM(last_credit_pull_d)),
                '%d-%b-%y'
            )
        ) = @credit_pull_year
    )
GROUP BY
    addr_state,
    credit_pull_year,
    loan_status
ORDER BY
    addr_state,
    credit_pull_year,
    loan_status;
    
-- Filter for state, Loan Status, Last credit pull date
SET @state = NULL;
SET @loan_status = NULL;
SET @credit_pull_year = NULL;

-- Home ownership Vs last payment date

SELECT
    home_ownership,
    YEAR(
        STR_TO_DATE(
            CONCAT('01-', TRIM(last_pymnt_d)),
            '%d-%b-%y'
        )
    ) AS last_payment_year,
    SUM(total_pymnt) AS total_payment
FROM loan_data
WHERE
    (@home_ownership IS NULL
     OR home_ownership = @home_ownership)
    AND
    (
        @last_payment_year IS NULL
        OR YEAR(
            STR_TO_DATE(
                CONCAT('01-', TRIM(last_pymnt_d)),
                '%d-%b-%y'
            )
        ) = @last_payment_year
    )
GROUP BY
    home_ownership,
    last_payment_year
ORDER BY
    home_ownership,
    last_payment_year;
    
-- Filter for home ownership

SET @home_ownership = NULL;
SET @last_payment_year = NULL;