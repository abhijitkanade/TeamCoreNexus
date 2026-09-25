

USE ROLE SYSADMIN;

CREATE DATABASE IF NOT EXISTS BANKING_RISK_COMPLIANCE;
CREATE SCHEMA IF NOT EXISTS BANKING_RISK_COMPLIANCE.RAW;
CREATE SCHEMA IF NOT EXISTS BANKING_RISK_COMPLIANCE.CURATED;
CREATE SCHEMA IF NOT EXISTS BANKING_RISK_COMPLIANCE.REGULATORY;
CREATE SCHEMA IF NOT EXISTS BANKING_RISK_COMPLIANCE.PIPELINES;

USE DATABASE BANKING_RISK_COMPLIANCE;
USE SCHEMA RAW;
USE WAREHOUSE COMPUTE_WH;

-- ============================================================================
-- 1. CUSTOMERS (KYC, demographics, risk tier)
-- ============================================================================
CREATE OR REPLACE TABLE RAW.CUSTOMERS (
    CUSTOMER_ID         VARCHAR(20)   NOT NULL,
    FULL_NAME           VARCHAR(200),
    DATE_OF_BIRTH       DATE,
    NATIONALITY         VARCHAR(50),
    RESIDENCE_COUNTRY   VARCHAR(50),
    KYC_STATUS          VARCHAR(20),    -- VERIFIED, PENDING, EXPIRED, REJECTED
    RISK_TIER           VARCHAR(10),    -- LOW, MEDIUM, HIGH, CRITICAL
    PEP_FLAG            BOOLEAN,        -- Politically Exposed Person
    ONBOARDING_DATE     DATE,
    LAST_KYC_REVIEW     DATE,
    OCCUPATION          VARCHAR(100),
    ANNUAL_INCOME       NUMBER(15,2),
    SOURCE_OF_FUNDS     VARCHAR(100)
);

INSERT INTO RAW.CUSTOMERS
SELECT
    'CUST-' || LPAD(SEQ4()::VARCHAR, 6, '0') AS CUSTOMER_ID,
    CASE MOD(SEQ4(), 20)
        WHEN 0 THEN 'Rajesh Kumar' WHEN 1 THEN 'Priya Sharma'
        WHEN 2 THEN 'Amit Patel' WHEN 3 THEN 'Sunita Reddy'
        WHEN 4 THEN 'Vikram Singh' WHEN 5 THEN 'Anjali Gupta'
        WHEN 6 THEN 'Mohammed Ali' WHEN 7 THEN 'Deepika Nair'
        WHEN 8 THEN 'Suresh Iyer' WHEN 9 THEN 'Kavita Joshi'
        WHEN 10 THEN 'Rahul Verma' WHEN 11 THEN 'Meera Krishnan'
        WHEN 12 THEN 'Arun Mishra' WHEN 13 THEN 'Pooja Desai'
        WHEN 14 THEN 'Sanjay Mehta' WHEN 15 THEN 'Neha Agarwal'
        WHEN 16 THEN 'Karthik Rajan' WHEN 17 THEN 'Lakshmi Pillai'
        WHEN 18 THEN 'Ravi Shankar' WHEN 19 THEN 'Anita Banerjee'
    END || ' ' || SEQ4()::VARCHAR AS FULL_NAME,
    DATEADD(DAY, -UNIFORM(7000, 25000, RANDOM()), CURRENT_DATE()) AS DATE_OF_BIRTH,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 90 THEN 'Indian'
         WHEN UNIFORM(1, 100, RANDOM()) <= 95 THEN 'British'
         ELSE 'American' END AS NATIONALITY,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN 'India'
         WHEN UNIFORM(1, 100, RANDOM()) <= 90 THEN 'UAE'
         WHEN UNIFORM(1, 100, RANDOM()) <= 95 THEN 'Singapore'
         ELSE 'United Kingdom' END AS RESIDENCE_COUNTRY,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 75 THEN 'VERIFIED'
         WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN 'PENDING'
         WHEN UNIFORM(1, 100, RANDOM()) <= 95 THEN 'EXPIRED'
         ELSE 'REJECTED' END AS KYC_STATUS,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 50 THEN 'LOW'
         WHEN UNIFORM(1, 100, RANDOM()) <= 80 THEN 'MEDIUM'
         WHEN UNIFORM(1, 100, RANDOM()) <= 95 THEN 'HIGH'
         ELSE 'CRITICAL' END AS RISK_TIER,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 5 THEN TRUE ELSE FALSE END AS PEP_FLAG,
    DATEADD(DAY, -UNIFORM(30, 2000, RANDOM()), CURRENT_DATE()) AS ONBOARDING_DATE,
    DATEADD(DAY, -UNIFORM(0, 365, RANDOM()), CURRENT_DATE()) AS LAST_KYC_REVIEW,
    CASE MOD(SEQ4(), 8)
        WHEN 0 THEN 'Business Owner' WHEN 1 THEN 'Salaried Employee'
        WHEN 2 THEN 'Self-Employed' WHEN 3 THEN 'Government Official'
        WHEN 4 THEN 'Retired' WHEN 5 THEN 'Student'
        WHEN 6 THEN 'Freelancer' WHEN 7 THEN 'Investor'
    END AS OCCUPATION,
    ROUND(UNIFORM(100000, 50000000, RANDOM()), 2) AS ANNUAL_INCOME,
    CASE MOD(SEQ4(), 5)
        WHEN 0 THEN 'Salary' WHEN 1 THEN 'Business Income'
        WHEN 2 THEN 'Investments' WHEN 3 THEN 'Inheritance'
        WHEN 4 THEN 'Rental Income'
    END AS SOURCE_OF_FUNDS
FROM TABLE(GENERATOR(ROWCOUNT => 500));

-- ============================================================================
-- 2. ACCOUNTS (types, balances, status)
-- ============================================================================
CREATE OR REPLACE TABLE RAW.ACCOUNTS (
    ACCOUNT_ID          VARCHAR(20)   NOT NULL,
    CUSTOMER_ID         VARCHAR(20)   NOT NULL,
    ACCOUNT_TYPE        VARCHAR(30),    -- SAVINGS, CURRENT, LOAN, CREDIT_CARD, FD, NRE
    CURRENCY            VARCHAR(3),
    OPENING_DATE        DATE,
    CURRENT_BALANCE     NUMBER(18,2),
    CREDIT_LIMIT        NUMBER(18,2),
    ACCOUNT_STATUS      VARCHAR(15),    -- ACTIVE, DORMANT, FROZEN, CLOSED
    BRANCH_CODE         VARCHAR(10),
    IFSC_CODE           VARCHAR(15),
    LAST_ACTIVITY_DATE  DATE
);

INSERT INTO RAW.ACCOUNTS
SELECT
    'ACC-' || LPAD(SEQ4()::VARCHAR, 8, '0') AS ACCOUNT_ID,
    'CUST-' || LPAD(UNIFORM(0, 499, RANDOM())::VARCHAR, 6, '0') AS CUSTOMER_ID,
    CASE MOD(SEQ4(), 6)
        WHEN 0 THEN 'SAVINGS' WHEN 1 THEN 'CURRENT'
        WHEN 2 THEN 'LOAN' WHEN 3 THEN 'CREDIT_CARD'
        WHEN 4 THEN 'FIXED_DEPOSIT' WHEN 5 THEN 'NRE'
    END AS ACCOUNT_TYPE,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN 'INR'
         WHEN UNIFORM(1, 100, RANDOM()) <= 95 THEN 'USD'
         ELSE 'GBP' END AS CURRENCY,
    DATEADD(DAY, -UNIFORM(30, 2500, RANDOM()), CURRENT_DATE()) AS OPENING_DATE,
    ROUND(UNIFORM(1000, 10000000, RANDOM()), 2) AS CURRENT_BALANCE,
    CASE WHEN MOD(SEQ4(), 6) = 3 THEN ROUND(UNIFORM(50000, 2000000, RANDOM()), 2)
         ELSE NULL END AS CREDIT_LIMIT,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 70 THEN 'ACTIVE'
         WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN 'DORMANT'
         WHEN UNIFORM(1, 100, RANDOM()) <= 95 THEN 'FROZEN'
         ELSE 'CLOSED' END AS ACCOUNT_STATUS,
    'BR-' || LPAD(UNIFORM(1, 50, RANDOM())::VARCHAR, 3, '0') AS BRANCH_CODE,
    'HDFC0' || LPAD(UNIFORM(1, 500, RANDOM())::VARCHAR, 5, '0') AS IFSC_CODE,
    DATEADD(DAY, -UNIFORM(0, 400, RANDOM()), CURRENT_DATE()) AS LAST_ACTIVITY_DATE
FROM TABLE(GENERATOR(ROWCOUNT => 1000));

-- ============================================================================
-- 3. TRANSACTIONS TABLE
-- ============================================================================
CREATE OR REPLACE TABLE RAW.TRANSACTIONS (
    TRANSACTION_ID        VARCHAR(30)   NOT NULL,
    ACCOUNT_ID            VARCHAR(20)   NOT NULL,
    CUSTOMER_ID           VARCHAR(20)   NOT NULL,
    TRANSACTION_TIMESTAMP TIMESTAMP_NTZ NOT NULL,
    AMOUNT                NUMBER(18,2)  NOT NULL,
    CURRENCY              VARCHAR(3),
    TRANSACTION_TYPE      VARCHAR(30),    -- DEBIT, CREDIT, TRANSFER_OUT, TRANSFER_IN, CASH_DEPOSIT, CASH_WITHDRAWAL, POS, ONLINE
    CHANNEL               VARCHAR(20),    -- BRANCH, ATM, MOBILE, INTERNET, POS, SWIFT, RTGS, NEFT, UPI
    MERCHANT_CATEGORY     VARCHAR(50),
    COUNTERPARTY_ACCOUNT  VARCHAR(30),
    ORIGINATING_COUNTRY   VARCHAR(50),
    DESTINATION_COUNTRY   VARCHAR(50),
    IP_ADDRESS            VARCHAR(45),
    DEVICE_ID             VARCHAR(50),
    REFERENCE_NOTE        VARCHAR(200),
    IS_FLAGGED            BOOLEAN DEFAULT FALSE
);

-- ============================================================================
-- 3a. NORMAL TRANSACTIONS (~8,500 rows, legitimate patterns)
-- ============================================================================
INSERT INTO RAW.TRANSACTIONS
SELECT
    'TXN-' || LPAD(SEQ4()::VARCHAR, 10, '0') AS TRANSACTION_ID,
    'ACC-' || LPAD(UNIFORM(0, 999, RANDOM())::VARCHAR, 8, '0') AS ACCOUNT_ID,
    'CUST-' || LPAD(UNIFORM(0, 499, RANDOM())::VARCHAR, 6, '0') AS CUSTOMER_ID,
    DATEADD(SECOND,
        -UNIFORM(0, 31536000, RANDOM()),  -- random second within last 365 days
        CURRENT_TIMESTAMP()) AS TRANSACTION_TIMESTAMP,
    CASE
        WHEN UNIFORM(1, 100, RANDOM()) <= 40 THEN ROUND(UNIFORM(50, 5000, RANDOM()), 2)        -- small retail
        WHEN UNIFORM(1, 100, RANDOM()) <= 70 THEN ROUND(UNIFORM(5000, 50000, RANDOM()), 2)     -- medium
        WHEN UNIFORM(1, 100, RANDOM()) <= 90 THEN ROUND(UNIFORM(50000, 500000, RANDOM()), 2)   -- large
        ELSE ROUND(UNIFORM(500000, 5000000, RANDOM()), 2)                                       -- very large
    END AS AMOUNT,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN 'INR'
         WHEN UNIFORM(1, 100, RANDOM()) <= 95 THEN 'USD'
         ELSE 'GBP' END AS CURRENCY,
    CASE MOD(SEQ4(), 8)
        WHEN 0 THEN 'DEBIT' WHEN 1 THEN 'CREDIT'
        WHEN 2 THEN 'TRANSFER_OUT' WHEN 3 THEN 'TRANSFER_IN'
        WHEN 4 THEN 'CASH_DEPOSIT' WHEN 5 THEN 'CASH_WITHDRAWAL'
        WHEN 6 THEN 'POS' WHEN 7 THEN 'ONLINE'
    END AS TRANSACTION_TYPE,
    CASE MOD(SEQ4(), 9)
        WHEN 0 THEN 'BRANCH' WHEN 1 THEN 'ATM' WHEN 2 THEN 'MOBILE'
        WHEN 3 THEN 'INTERNET' WHEN 4 THEN 'POS' WHEN 5 THEN 'SWIFT'
        WHEN 6 THEN 'RTGS' WHEN 7 THEN 'NEFT' WHEN 8 THEN 'UPI'
    END AS CHANNEL,
    CASE MOD(SEQ4(), 10)
        WHEN 0 THEN 'Retail Shopping' WHEN 1 THEN 'Utilities'
        WHEN 2 THEN 'Salary Credit' WHEN 3 THEN 'Rent Payment'
        WHEN 4 THEN 'Groceries' WHEN 5 THEN 'Fuel'
        WHEN 6 THEN 'Insurance Premium' WHEN 7 THEN 'EMI Payment'
        WHEN 8 THEN 'Investment' WHEN 9 THEN 'Government Fee'
    END AS MERCHANT_CATEGORY,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 60
         THEN 'ACC-' || LPAD(UNIFORM(0, 999, RANDOM())::VARCHAR, 8, '0')
         ELSE NULL END AS COUNTERPARTY_ACCOUNT,
    'India' AS ORIGINATING_COUNTRY,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 80 THEN 'India'
         WHEN UNIFORM(1, 100, RANDOM()) <= 90 THEN 'UAE'
         WHEN UNIFORM(1, 100, RANDOM()) <= 95 THEN 'Singapore'
         ELSE 'United States' END AS DESTINATION_COUNTRY,
    CONCAT(UNIFORM(10, 223, RANDOM())::VARCHAR, '.',
           UNIFORM(0, 255, RANDOM())::VARCHAR, '.',
           UNIFORM(0, 255, RANDOM())::VARCHAR, '.',
           UNIFORM(1, 254, RANDOM())::VARCHAR) AS IP_ADDRESS,
    'DEV-' || LPAD(UNIFORM(1, 800, RANDOM())::VARCHAR, 5, '0') AS DEVICE_ID,
    CASE MOD(SEQ4(), 5)
        WHEN 0 THEN 'Monthly payment' WHEN 1 THEN 'Salary transfer'
        WHEN 2 THEN 'Bill settlement' WHEN 3 THEN 'Vendor payment'
        WHEN 4 THEN 'Personal transfer'
    END AS REFERENCE_NOTE,
    FALSE AS IS_FLAGGED
FROM TABLE(GENERATOR(ROWCOUNT => 8500));

-- ============================================================================
-- 3b. FRAUD PATTERN: STRUCTURING (sub-threshold transactions)
--     Multiple transactions just below INR 10,00,000 reporting threshold
--     Same customer, same day, 3-5 transactions of 9,00,000 - 9,99,000
-- ============================================================================
INSERT INTO RAW.TRANSACTIONS
WITH structuring_base AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY SEQ4()) AS RN,
        FLOOR((ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1) / 4) AS CLUSTER_ID
    FROM TABLE(GENERATOR(ROWCOUNT => 200))  -- 50 clusters of 4 txns each
)
SELECT
    'TXN-STRUCT-' || LPAD(RN::VARCHAR, 5, '0') AS TRANSACTION_ID,
    'ACC-' || LPAD((100 + CLUSTER_ID)::VARCHAR, 8, '0') AS ACCOUNT_ID,
    'CUST-' || LPAD((50 + CLUSTER_ID)::VARCHAR, 6, '0') AS CUSTOMER_ID,
    DATEADD(MINUTE,
        MOD(RN, 4) * UNIFORM(15, 120, RANDOM()),
        DATEADD(DAY, -UNIFORM(1, 180, RANDOM()), CURRENT_TIMESTAMP())
    ) AS TRANSACTION_TIMESTAMP,
    ROUND(UNIFORM(900000, 999000, RANDOM()), 2) AS AMOUNT,  -- just below 10L threshold
    'INR' AS CURRENCY,
    'CASH_DEPOSIT' AS TRANSACTION_TYPE,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 60 THEN 'BRANCH' ELSE 'ATM' END AS CHANNEL,
    'Cash Deposit' AS MERCHANT_CATEGORY,
    NULL AS COUNTERPARTY_ACCOUNT,
    'India' AS ORIGINATING_COUNTRY,
    'India' AS DESTINATION_COUNTRY,
    CONCAT('192.168.', CLUSTER_ID::VARCHAR, '.', UNIFORM(1, 254, RANDOM())::VARCHAR) AS IP_ADDRESS,
    'DEV-' || LPAD((900 + CLUSTER_ID)::VARCHAR, 5, '0') AS DEVICE_ID,
    'Cash deposit - personal funds' AS REFERENCE_NOTE,
    TRUE AS IS_FLAGGED
FROM structuring_base;

-- ============================================================================
-- 3c. FRAUD PATTERN: RAPID VELOCITY (burst transactions across geographies)
--     5+ transactions within 10 minutes from different countries
-- ============================================================================
INSERT INTO RAW.TRANSACTIONS
WITH velocity_base AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY SEQ4()) AS RN,
        FLOOR((ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1) / 6) AS BURST_ID
    FROM TABLE(GENERATOR(ROWCOUNT => 180))  -- 30 bursts of 6 txns
)
SELECT
    'TXN-VELOC-' || LPAD(RN::VARCHAR, 5, '0') AS TRANSACTION_ID,
    'ACC-' || LPAD((200 + BURST_ID)::VARCHAR, 8, '0') AS ACCOUNT_ID,
    'CUST-' || LPAD((100 + BURST_ID)::VARCHAR, 6, '0') AS CUSTOMER_ID,
    DATEADD(SECOND,
        MOD(RN, 6) * UNIFORM(30, 120, RANDOM()),  -- within minutes of each other
        DATEADD(DAY, -UNIFORM(1, 90, RANDOM()), CURRENT_TIMESTAMP())
    ) AS TRANSACTION_TIMESTAMP,
    ROUND(UNIFORM(20000, 200000, RANDOM()), 2) AS AMOUNT,
    'USD' AS CURRENCY,
    'ONLINE' AS TRANSACTION_TYPE,
    'INTERNET' AS CHANNEL,
    CASE MOD(RN, 6)
        WHEN 0 THEN 'Electronics' WHEN 1 THEN 'Jewelry'
        WHEN 2 THEN 'Luxury Goods' WHEN 3 THEN 'Gift Cards'
        WHEN 4 THEN 'Cryptocurrency' WHEN 5 THEN 'Wire Transfer'
    END AS MERCHANT_CATEGORY,
    'ACC-EXT-' || LPAD(UNIFORM(1, 999, RANDOM())::VARCHAR, 6, '0') AS COUNTERPARTY_ACCOUNT,
    CASE MOD(RN, 6)
        WHEN 0 THEN 'India' WHEN 1 THEN 'Nigeria'
        WHEN 2 THEN 'Russia' WHEN 3 THEN 'Panama'
        WHEN 4 THEN 'Cayman Islands' WHEN 5 THEN 'Hong Kong'
    END AS ORIGINATING_COUNTRY,
    CASE MOD(RN, 6)
        WHEN 0 THEN 'Nigeria' WHEN 1 THEN 'Russia'
        WHEN 2 THEN 'Panama' WHEN 3 THEN 'Cayman Islands'
        WHEN 4 THEN 'Hong Kong' WHEN 5 THEN 'India'
    END AS DESTINATION_COUNTRY,
    CONCAT(UNIFORM(40, 190, RANDOM())::VARCHAR, '.',
           UNIFORM(0, 255, RANDOM())::VARCHAR, '.',
           UNIFORM(0, 255, RANDOM())::VARCHAR, '.',
           UNIFORM(1, 254, RANDOM())::VARCHAR) AS IP_ADDRESS,
    'DEV-' || LPAD((800 + BURST_ID)::VARCHAR, 5, '0') AS DEVICE_ID,
    'Urgent payment' AS REFERENCE_NOTE,
    TRUE AS IS_FLAGGED
FROM velocity_base;

-- ============================================================================
-- 3d. FRAUD PATTERN: ROUND-TRIPPING (money sent out, returned via intermediary)
--     A -> B -> C -> A pattern within 48 hours
-- ============================================================================
INSERT INTO RAW.TRANSACTIONS
WITH round_trip_legs AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY SEQ4()) AS RN,
        FLOOR((ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1) / 3) AS TRIP_ID
    FROM TABLE(GENERATOR(ROWCOUNT => 150))  -- 50 round trips, 3 legs each
)
SELECT
    'TXN-RTRIP-' || LPAD(RN::VARCHAR, 5, '0') AS TRANSACTION_ID,
    CASE MOD(RN, 3)
        WHEN 0 THEN 'ACC-' || LPAD((300 + TRIP_ID)::VARCHAR, 8, '0')       -- A sends
        WHEN 1 THEN 'ACC-' || LPAD((500 + TRIP_ID)::VARCHAR, 8, '0')       -- B forwards
        WHEN 2 THEN 'ACC-' || LPAD((700 + TRIP_ID)::VARCHAR, 8, '0')       -- C returns to A
    END AS ACCOUNT_ID,
    'CUST-' || LPAD((150 + TRIP_ID)::VARCHAR, 6, '0') AS CUSTOMER_ID,
    DATEADD(HOUR,
        MOD(RN, 3) * UNIFORM(4, 16, RANDOM()),  -- legs spread over hours
        DATEADD(DAY, -UNIFORM(5, 120, RANDOM()), CURRENT_TIMESTAMP())
    ) AS TRANSACTION_TIMESTAMP,
    ROUND(UNIFORM(500000, 5000000, RANDOM()), 2) AS AMOUNT,
    'INR' AS CURRENCY,
    'TRANSFER_OUT' AS TRANSACTION_TYPE,
    CASE MOD(RN, 3)
        WHEN 0 THEN 'RTGS' WHEN 1 THEN 'SWIFT' WHEN 2 THEN 'NEFT'
    END AS CHANNEL,
    'Inter-account Transfer' AS MERCHANT_CATEGORY,
    CASE MOD(RN, 3)
        WHEN 0 THEN 'ACC-' || LPAD((500 + TRIP_ID)::VARCHAR, 8, '0')  -- A->B
        WHEN 1 THEN 'ACC-' || LPAD((700 + TRIP_ID)::VARCHAR, 8, '0')  -- B->C
        WHEN 2 THEN 'ACC-' || LPAD((300 + TRIP_ID)::VARCHAR, 8, '0')  -- C->A
    END AS COUNTERPARTY_ACCOUNT,
    CASE MOD(RN, 3)
        WHEN 0 THEN 'India' WHEN 1 THEN 'UAE' WHEN 2 THEN 'India'
    END AS ORIGINATING_COUNTRY,
    CASE MOD(RN, 3)
        WHEN 0 THEN 'UAE' WHEN 1 THEN 'India' WHEN 2 THEN 'India'
    END AS DESTINATION_COUNTRY,
    CONCAT('10.', TRIP_ID::VARCHAR, '.', MOD(RN, 3)::VARCHAR, '.1') AS IP_ADDRESS,
    'DEV-' || LPAD((700 + TRIP_ID)::VARCHAR, 5, '0') AS DEVICE_ID,
    CASE MOD(RN, 3)
        WHEN 0 THEN 'Business advance' WHEN 1 THEN 'Trade settlement'
        WHEN 2 THEN 'Return of funds'
    END AS REFERENCE_NOTE,
    TRUE AS IS_FLAGGED
FROM round_trip_legs;

-- ============================================================================
-- 3e. FRAUD PATTERN: DORMANT ACCOUNT SPIKE
--     Account inactive 6+ months, then sudden large transactions
-- ============================================================================
INSERT INTO RAW.TRANSACTIONS
WITH dormant_spike AS (
    SELECT SEQ4() AS RN
    FROM TABLE(GENERATOR(ROWCOUNT => 120))
)
SELECT
    'TXN-DORMT-' || LPAD(RN::VARCHAR, 5, '0') AS TRANSACTION_ID,
    'ACC-' || LPAD((400 + MOD(RN, 30))::VARCHAR, 8, '0') AS ACCOUNT_ID,
    'CUST-' || LPAD((200 + MOD(RN, 30))::VARCHAR, 6, '0') AS CUSTOMER_ID,
    DATEADD(HOUR,
        -UNIFORM(0, 72, RANDOM()),  -- all within last 3 days (after long dormancy)
        CURRENT_TIMESTAMP()
    ) AS TRANSACTION_TIMESTAMP,
    ROUND(UNIFORM(1000000, 8000000, RANDOM()), 2) AS AMOUNT,  -- very large
    'INR' AS CURRENCY,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 50 THEN 'TRANSFER_OUT' ELSE 'CASH_WITHDRAWAL' END AS TRANSACTION_TYPE,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 40 THEN 'INTERNET'
         WHEN UNIFORM(1, 100, RANDOM()) <= 70 THEN 'BRANCH'
         ELSE 'RTGS' END AS CHANNEL,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 50 THEN 'Wire Transfer'
         ELSE 'Cash Withdrawal' END AS MERCHANT_CATEGORY,
    'ACC-EXT-' || LPAD(UNIFORM(1, 200, RANDOM())::VARCHAR, 6, '0') AS COUNTERPARTY_ACCOUNT,
    'India' AS ORIGINATING_COUNTRY,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 40 THEN 'India'
         WHEN UNIFORM(1, 100, RANDOM()) <= 60 THEN 'UAE'
         WHEN UNIFORM(1, 100, RANDOM()) <= 80 THEN 'Hong Kong'
         ELSE 'Panama' END AS DESTINATION_COUNTRY,
    CONCAT(UNIFORM(50, 200, RANDOM())::VARCHAR, '.',
           UNIFORM(0, 255, RANDOM())::VARCHAR, '.',
           UNIFORM(0, 255, RANDOM())::VARCHAR, '.',
           UNIFORM(1, 254, RANDOM())::VARCHAR) AS IP_ADDRESS,
    'DEV-' || LPAD((600 + MOD(RN, 30))::VARCHAR, 5, '0') AS DEVICE_ID,
    'Urgent business requirement' AS REFERENCE_NOTE,
    TRUE AS IS_FLAGGED
FROM dormant_spike;

-- ============================================================================
-- 3f. FRAUD PATTERN: GEOGRAPHIC ANOMALY (impossible travel)
--     Transaction from India, then 5 min later from Nigeria/Russia
-- ============================================================================
INSERT INTO RAW.TRANSACTIONS
WITH geo_anomaly AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY SEQ4()) AS RN,
        FLOOR((ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1) / 2) AS PAIR_ID
    FROM TABLE(GENERATOR(ROWCOUNT => 100))  -- 50 impossible-travel pairs
)
SELECT
    'TXN-GEOAN-' || LPAD(RN::VARCHAR, 5, '0') AS TRANSACTION_ID,
    'ACC-' || LPAD((450 + PAIR_ID)::VARCHAR, 8, '0') AS ACCOUNT_ID,
    'CUST-' || LPAD((250 + PAIR_ID)::VARCHAR, 6, '0') AS CUSTOMER_ID,
    DATEADD(MINUTE,
        MOD(RN, 2) * UNIFORM(3, 8, RANDOM()),  -- second txn 3-8 min after first
        DATEADD(DAY, -UNIFORM(1, 60, RANDOM()), CURRENT_TIMESTAMP())
    ) AS TRANSACTION_TIMESTAMP,
    ROUND(UNIFORM(50000, 500000, RANDOM()), 2) AS AMOUNT,
    CASE WHEN MOD(RN, 2) = 0 THEN 'INR' ELSE 'USD' END AS CURRENCY,
    'POS' AS TRANSACTION_TYPE,
    'POS' AS CHANNEL,
    CASE MOD(RN, 2)
        WHEN 0 THEN 'Retail Shopping'  -- first: legitimate looking
        WHEN 1 THEN 'Jewelry'          -- second: high-value in foreign country
    END AS MERCHANT_CATEGORY,
    NULL AS COUNTERPARTY_ACCOUNT,
    CASE MOD(RN, 2)
        WHEN 0 THEN 'India'
        WHEN 1 THEN CASE MOD(PAIR_ID, 4)
            WHEN 0 THEN 'Nigeria' WHEN 1 THEN 'Russia'
            WHEN 2 THEN 'North Korea' WHEN 3 THEN 'Iran'
        END
    END AS ORIGINATING_COUNTRY,
    CASE MOD(RN, 2)
        WHEN 0 THEN 'India'
        WHEN 1 THEN CASE MOD(PAIR_ID, 4)
            WHEN 0 THEN 'Nigeria' WHEN 1 THEN 'Russia'
            WHEN 2 THEN 'North Korea' WHEN 3 THEN 'Iran'
        END
    END AS DESTINATION_COUNTRY,
    CASE MOD(RN, 2)
        WHEN 0 THEN CONCAT('103.', UNIFORM(1, 255, RANDOM())::VARCHAR, '.', UNIFORM(0, 255, RANDOM())::VARCHAR, '.', UNIFORM(1, 254, RANDOM())::VARCHAR)
        WHEN 1 THEN CONCAT(UNIFORM(41, 95, RANDOM())::VARCHAR, '.', UNIFORM(0, 255, RANDOM())::VARCHAR, '.', UNIFORM(0, 255, RANDOM())::VARCHAR, '.', UNIFORM(1, 254, RANDOM())::VARCHAR)
    END AS IP_ADDRESS,
    'DEV-' || LPAD((500 + PAIR_ID)::VARCHAR, 5, '0') AS DEVICE_ID,  -- same device for pair
    CASE MOD(RN, 2) WHEN 0 THEN 'Regular purchase' WHEN 1 THEN 'Gift purchase' END AS REFERENCE_NOTE,
    TRUE AS IS_FLAGGED
FROM geo_anomaly;

-- ============================================================================
-- 3g. FRAUD PATTERN: SMURFING (same device, many different accounts)
--     Small deposits across 10+ accounts using same device/IP
-- ============================================================================
INSERT INTO RAW.TRANSACTIONS
WITH smurf_base AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY SEQ4()) AS RN,
        FLOOR((ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1) / 12) AS SMURF_GROUP
    FROM TABLE(GENERATOR(ROWCOUNT => 240))  -- 20 smurf groups, 12 txns each
)
SELECT
    'TXN-SMURF-' || LPAD(RN::VARCHAR, 5, '0') AS TRANSACTION_ID,
    'ACC-' || LPAD((600 + RN)::VARCHAR, 8, '0') AS ACCOUNT_ID,  -- different account each time
    'CUST-' || LPAD((300 + RN)::VARCHAR, 6, '0') AS CUSTOMER_ID, -- different customer
    DATEADD(MINUTE,
        MOD(RN, 12) * UNIFORM(5, 30, RANDOM()),  -- spread over a few hours
        DATEADD(DAY, -UNIFORM(1, 45, RANDOM()), CURRENT_TIMESTAMP())
    ) AS TRANSACTION_TIMESTAMP,
    ROUND(UNIFORM(25000, 95000, RANDOM()), 2) AS AMOUNT,  -- small amounts
    'INR' AS CURRENCY,
    'CASH_DEPOSIT' AS TRANSACTION_TYPE,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 70 THEN 'ATM' ELSE 'BRANCH' END AS CHANNEL,
    'Cash Deposit' AS MERCHANT_CATEGORY,
    NULL AS COUNTERPARTY_ACCOUNT,
    'India' AS ORIGINATING_COUNTRY,
    'India' AS DESTINATION_COUNTRY,
    -- Same IP per smurf group (the key signal)
    CONCAT('172.16.', SMURF_GROUP::VARCHAR, '.', UNIFORM(1, 5, RANDOM())::VARCHAR) AS IP_ADDRESS,
    -- Same device per smurf group (the key signal)
    'DEV-SMURF-' || LPAD(SMURF_GROUP::VARCHAR, 3, '0') AS DEVICE_ID,
    'Cash deposit' AS REFERENCE_NOTE,
    TRUE AS IS_FLAGGED
FROM smurf_base;

-- ============================================================================
-- 4. FRAUD SIGNALS (scored indicators per transaction)
-- ============================================================================
CREATE OR REPLACE TABLE CURATED.FRAUD_SIGNALS (
    SIGNAL_ID           VARCHAR(30),
    TRANSACTION_ID      VARCHAR(30),
    SIGNAL_TYPE         VARCHAR(50),
    CONFIDENCE_SCORE    NUMBER(5,4),   -- 0.0000 to 1.0000
    RULE_TRIGGERED      VARCHAR(100),
    DETECTION_TIMESTAMP TIMESTAMP_NTZ,
    ANALYST_REVIEWED    BOOLEAN,
    DISPOSITION         VARCHAR(20)    -- CONFIRMED_FRAUD, FALSE_POSITIVE, UNDER_REVIEW, ESCALATED
);

INSERT INTO CURATED.FRAUD_SIGNALS
SELECT
    'SIG-' || LPAD(SEQ4()::VARCHAR, 8, '0') AS SIGNAL_ID,
    CASE
        WHEN SEQ4() < 200 THEN 'TXN-STRUCT-' || LPAD((SEQ4() + 1)::VARCHAR, 5, '0')
        WHEN SEQ4() < 380 THEN 'TXN-VELOC-' || LPAD((SEQ4() - 199)::VARCHAR, 5, '0')
        WHEN SEQ4() < 530 THEN 'TXN-RTRIP-' || LPAD((SEQ4() - 379)::VARCHAR, 5, '0')
        WHEN SEQ4() < 650 THEN 'TXN-DORMT-' || LPAD((SEQ4() - 529)::VARCHAR, 5, '0')
        WHEN SEQ4() < 750 THEN 'TXN-GEOAN-' || LPAD((SEQ4() - 649)::VARCHAR, 5, '0')
        ELSE 'TXN-SMURF-' || LPAD((SEQ4() - 749)::VARCHAR, 5, '0')
    END AS TRANSACTION_ID,
    CASE
        WHEN SEQ4() < 200 THEN 'STRUCTURING'
        WHEN SEQ4() < 380 THEN 'VELOCITY_ANOMALY'
        WHEN SEQ4() < 530 THEN 'ROUND_TRIPPING'
        WHEN SEQ4() < 650 THEN 'DORMANT_ACTIVATION'
        WHEN SEQ4() < 750 THEN 'IMPOSSIBLE_TRAVEL'
        ELSE 'SMURFING'
    END AS SIGNAL_TYPE,
    ROUND(UNIFORM(6000, 9900, RANDOM()) / 10000.0, 4) AS CONFIDENCE_SCORE,
    CASE
        WHEN SEQ4() < 200 THEN 'RULE_CTR_001: Multiple sub-threshold deposits same day'
        WHEN SEQ4() < 380 THEN 'RULE_VEL_002: >5 txns in 10min across jurisdictions'
        WHEN SEQ4() < 530 THEN 'RULE_RTR_003: Circular fund flow within 48h'
        WHEN SEQ4() < 650 THEN 'RULE_DRM_004: Dormant >180d then high-value activity'
        WHEN SEQ4() < 750 THEN 'RULE_GEO_005: Impossible geographic transition <30min'
        ELSE 'RULE_SMF_006: Same device depositing to 10+ accounts'
    END AS RULE_TRIGGERED,
    DATEADD(MINUTE, UNIFORM(1, 30, RANDOM()),
        DATEADD(DAY, -UNIFORM(0, 90, RANDOM()), CURRENT_TIMESTAMP())
    ) AS DETECTION_TIMESTAMP,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 60 THEN TRUE ELSE FALSE END AS ANALYST_REVIEWED,
    CASE
        WHEN UNIFORM(1, 100, RANDOM()) <= 40 THEN 'CONFIRMED_FRAUD'
        WHEN UNIFORM(1, 100, RANDOM()) <= 60 THEN 'FALSE_POSITIVE'
        WHEN UNIFORM(1, 100, RANDOM()) <= 80 THEN 'UNDER_REVIEW'
        ELSE 'ESCALATED'
    END AS DISPOSITION
FROM TABLE(GENERATOR(ROWCOUNT => 990));

-- ============================================================================
-- 5. CREDIT RISK SCORES (PD/LGD/EAD per account)
-- ============================================================================
CREATE OR REPLACE TABLE CURATED.CREDIT_RISK_SCORES (
    SCORE_ID            VARCHAR(20),
    ACCOUNT_ID          VARCHAR(20),
    CUSTOMER_ID         VARCHAR(20),
    ASSESSMENT_DATE     DATE,
    PD_SCORE            NUMBER(7,6),    -- Probability of Default (0-1)
    LGD_ESTIMATE        NUMBER(5,4),    -- Loss Given Default (0-1)
    EAD_AMOUNT          NUMBER(18,2),   -- Exposure at Default
    RISK_WEIGHT         NUMBER(5,4),    -- Basel risk weight
    CREDIT_RATING       VARCHAR(5),     -- AAA to D
    DAYS_PAST_DUE       INTEGER,
    NPA_STATUS          VARCHAR(20),    -- STANDARD, SMA-0, SMA-1, SMA-2, SUBSTANDARD, DOUBTFUL, LOSS
    PROVISION_AMOUNT    NUMBER(18,2)
);

INSERT INTO CURATED.CREDIT_RISK_SCORES
SELECT
    'CRS-' || LPAD(SEQ4()::VARCHAR, 6, '0') AS SCORE_ID,
    'ACC-' || LPAD(SEQ4()::VARCHAR, 8, '0') AS ACCOUNT_ID,
    'CUST-' || LPAD(UNIFORM(0, 499, RANDOM())::VARCHAR, 6, '0') AS CUSTOMER_ID,
    DATEADD(DAY, -UNIFORM(0, 30, RANDOM()), CURRENT_DATE()) AS ASSESSMENT_DATE,
    ROUND(UNIFORM(1, 9000, RANDOM()) / 10000.0, 6) AS PD_SCORE,
    ROUND(UNIFORM(1000, 8500, RANDOM()) / 10000.0, 4) AS LGD_ESTIMATE,
    ROUND(UNIFORM(100000, 50000000, RANDOM()), 2) AS EAD_AMOUNT,
    ROUND(UNIFORM(200, 15000, RANDOM()) / 10000.0, 4) AS RISK_WEIGHT,
    CASE
        WHEN UNIFORM(1, 100, RANDOM()) <= 20 THEN 'AAA'
        WHEN UNIFORM(1, 100, RANDOM()) <= 40 THEN 'AA'
        WHEN UNIFORM(1, 100, RANDOM()) <= 60 THEN 'A'
        WHEN UNIFORM(1, 100, RANDOM()) <= 75 THEN 'BBB'
        WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN 'BB'
        WHEN UNIFORM(1, 100, RANDOM()) <= 92 THEN 'B'
        WHEN UNIFORM(1, 100, RANDOM()) <= 97 THEN 'CCC'
        ELSE 'D'
    END AS CREDIT_RATING,
    CASE
        WHEN UNIFORM(1, 100, RANDOM()) <= 70 THEN 0
        WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN UNIFORM(1, 30, RANDOM())
        WHEN UNIFORM(1, 100, RANDOM()) <= 95 THEN UNIFORM(31, 90, RANDOM())
        ELSE UNIFORM(91, 365, RANDOM())
    END AS DAYS_PAST_DUE,
    CASE
        WHEN UNIFORM(1, 100, RANDOM()) <= 60 THEN 'STANDARD'
        WHEN UNIFORM(1, 100, RANDOM()) <= 75 THEN 'SMA-0'
        WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN 'SMA-1'
        WHEN UNIFORM(1, 100, RANDOM()) <= 92 THEN 'SMA-2'
        WHEN UNIFORM(1, 100, RANDOM()) <= 96 THEN 'SUBSTANDARD'
        WHEN UNIFORM(1, 100, RANDOM()) <= 98 THEN 'DOUBTFUL'
        ELSE 'LOSS'
    END AS NPA_STATUS,
    ROUND(UNIFORM(0, 5000000, RANDOM()), 2) AS PROVISION_AMOUNT
FROM TABLE(GENERATOR(ROWCOUNT => 1000));

-- ============================================================================
-- 6. LIQUIDITY POSITIONS (daily LCR/NSFR)
-- ============================================================================
CREATE OR REPLACE TABLE CURATED.LIQUIDITY_POSITIONS (
    POSITION_DATE       DATE,
    HQLA_LEVEL1        NUMBER(18,2),   -- High Quality Liquid Assets Level 1
    HQLA_LEVEL2A       NUMBER(18,2),
    HQLA_LEVEL2B       NUMBER(18,2),
    TOTAL_HQLA         NUMBER(18,2),
    NET_CASH_OUTFLOW_30D NUMBER(18,2),
    LCR_RATIO          NUMBER(7,4),    -- Liquidity Coverage Ratio (target >100%)
    NSFR_RATIO         NUMBER(7,4),    -- Net Stable Funding Ratio
    STRESS_LCR         NUMBER(7,4),    -- Stressed scenario
    BREACH_FLAG        BOOLEAN
);

INSERT INTO CURATED.LIQUIDITY_POSITIONS
SELECT
    DATEADD(DAY, -SEQ4(), CURRENT_DATE()) AS POSITION_DATE,
    ROUND(UNIFORM(80000000000, 120000000000, RANDOM()), 2) AS HQLA_LEVEL1,
    ROUND(UNIFORM(15000000000, 30000000000, RANDOM()), 2) AS HQLA_LEVEL2A,
    ROUND(UNIFORM(5000000000, 15000000000, RANDOM()), 2) AS HQLA_LEVEL2B,
    ROUND(UNIFORM(100000000000, 165000000000, RANDOM()), 2) AS TOTAL_HQLA,
    ROUND(UNIFORM(70000000000, 140000000000, RANDOM()), 2) AS NET_CASH_OUTFLOW_30D,
    ROUND(UNIFORM(8500, 15000, RANDOM()) / 100.0, 4) AS LCR_RATIO,
    ROUND(UNIFORM(9000, 14000, RANDOM()) / 100.0, 4) AS NSFR_RATIO,
    ROUND(UNIFORM(7000, 12000, RANDOM()) / 100.0, 4) AS STRESS_LCR,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 8 THEN TRUE ELSE FALSE END AS BREACH_FLAG
FROM TABLE(GENERATOR(ROWCOUNT => 365));

-- ============================================================================
-- 7. AML FILINGS (SAR/STR with narrative text)
-- ============================================================================
CREATE OR REPLACE TABLE REGULATORY.AML_FILINGS (
    FILING_ID           VARCHAR(20),
    FILING_TYPE         VARCHAR(10),    -- SAR, STR, CTR
    CUSTOMER_ID         VARCHAR(20),
    ACCOUNT_ID          VARCHAR(20),
    FILING_DATE         DATE,
    REPORTING_ENTITY    VARCHAR(100),
    SUSPICIOUS_ACTIVITY_START DATE,
    SUSPICIOUS_ACTIVITY_END   DATE,
    TOTAL_AMOUNT_INVOLVED     NUMBER(18,2),
    NARRATIVE           VARCHAR(2000),  -- detailed description for NLP/search
    STATUS              VARCHAR(20),    -- DRAFT, SUBMITTED, ACKNOWLEDGED, UNDER_INVESTIGATION
    FIU_REFERENCE       VARCHAR(30),
    PRIORITY            VARCHAR(10)     -- LOW, MEDIUM, HIGH, CRITICAL
);

INSERT INTO REGULATORY.AML_FILINGS
SELECT
    'FIL-' || LPAD(SEQ4()::VARCHAR, 6, '0') AS FILING_ID,
    CASE MOD(SEQ4(), 3) WHEN 0 THEN 'SAR' WHEN 1 THEN 'STR' WHEN 2 THEN 'CTR' END AS FILING_TYPE,
    'CUST-' || LPAD(UNIFORM(0, 499, RANDOM())::VARCHAR, 6, '0') AS CUSTOMER_ID,
    'ACC-' || LPAD(UNIFORM(0, 999, RANDOM())::VARCHAR, 8, '0') AS ACCOUNT_ID,
    DATEADD(DAY, -UNIFORM(0, 180, RANDOM()), CURRENT_DATE()) AS FILING_DATE,
    'ABC Bank Ltd - Compliance Division' AS REPORTING_ENTITY,
    DATEADD(DAY, -UNIFORM(30, 200, RANDOM()), CURRENT_DATE()) AS SUSPICIOUS_ACTIVITY_START,
    DATEADD(DAY, -UNIFORM(0, 29, RANDOM()), CURRENT_DATE()) AS SUSPICIOUS_ACTIVITY_END,
    ROUND(UNIFORM(1000000, 50000000, RANDOM()), 2) AS TOTAL_AMOUNT_INVOLVED,
    CASE MOD(SEQ4(), 10)
        WHEN 0 THEN 'Subject conducted multiple cash deposits just below the INR 10,00,000 reporting threshold over a period of 5 business days. Total aggregate amount: INR 45,00,000. Pattern consistent with structuring to avoid CTR filing requirements. Subject has no declared business income to justify cash volumes.'
        WHEN 1 THEN 'Account showed sudden reactivation after 8 months of dormancy with immediate high-value wire transfers to jurisdictions flagged as high-risk (UAE, Panama). Total outflow of INR 2.3 Cr within 48 hours. Subject could not provide satisfactory explanation for source of funds.'
        WHEN 2 THEN 'Circular fund movement detected: funds transferred from subject account to shell company in Dubai, then routed through Singapore entity, returning to related account within 72 hours. Consistent with layering phase of money laundering. Total value: INR 5.1 Cr.'
        WHEN 3 THEN 'POS transactions recorded in Mumbai and Lagos within 4 minutes of each other using same card credentials. Impossible geographic transition indicates compromised card or synthetic identity fraud. Combined transaction value: USD 45,000.'
        WHEN 4 THEN 'Single device (ID: DEV-SMURF-007) used to deposit cash into 15 different accounts held by apparently unrelated individuals over 3 hours. Total deposits: INR 12,50,000. Pattern consistent with smurfing operation using money mules.'
        WHEN 5 THEN 'Subject, a Politically Exposed Person (PEP), received unexplained credits totaling INR 8.5 Cr from multiple offshore entities in tax haven jurisdictions. Transactions do not align with declared income sources. Enhanced due diligence triggered.'
        WHEN 6 THEN 'Trade-based money laundering suspected: Subject importing goods at 300% above market value from related entity in Hong Kong. Over-invoicing pattern detected across 12 transactions over 6 months. Estimated illicit value: INR 15 Cr.'
        WHEN 7 THEN 'Rapid succession of loan applications across 4 NBFC entities using same PAN but different addresses. Loans disbursed and immediately transferred to cryptocurrency exchange. Total exposure: INR 1.2 Cr. Coordinated loan fraud suspected.'
        WHEN 8 THEN 'Account used to receive and immediately redistribute funds from 50+ unique senders in amounts under INR 50,000 each. Pattern consistent with collection account in an online fraud/phishing scheme. Total throughput: INR 85 lakhs over 30 days.'
        WHEN 9 THEN 'Benami transaction suspected: Property purchase of INR 4.5 Cr funded through multiple accounts held by domestic help and drivers of the actual beneficiary. Funds originated from cash deposits with no declared source. Violation of Benami Transactions Act suspected.'
    END AS NARRATIVE,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 20 THEN 'DRAFT'
         WHEN UNIFORM(1, 100, RANDOM()) <= 50 THEN 'SUBMITTED'
         WHEN UNIFORM(1, 100, RANDOM()) <= 80 THEN 'ACKNOWLEDGED'
         ELSE 'UNDER_INVESTIGATION' END AS STATUS,
    'FIU-IND-' || LPAD(UNIFORM(10000, 99999, RANDOM())::VARCHAR, 8, '0') AS FIU_REFERENCE,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 20 THEN 'LOW'
         WHEN UNIFORM(1, 100, RANDOM()) <= 50 THEN 'MEDIUM'
         WHEN UNIFORM(1, 100, RANDOM()) <= 80 THEN 'HIGH'
         ELSE 'CRITICAL' END AS PRIORITY
FROM TABLE(GENERATOR(ROWCOUNT => 200));

-- ============================================================================
-- 8. POLICY DOCUMENTS (Basel/AML regulation text for semantic search)
-- ============================================================================
CREATE OR REPLACE TABLE REGULATORY.POLICY_DOCUMENTS (
    DOCUMENT_ID     VARCHAR(20),
    TITLE           VARCHAR(200),
    REGULATION      VARCHAR(50),     -- BASEL_III, PMLA, RBI_KYC, FEMA, SEBI_AML
    SECTION         VARCHAR(100),
    EFFECTIVE_DATE  DATE,
    CONTENT_CHUNK   VARCHAR(4000),   -- text chunk for embedding/search
    CHUNK_INDEX     INTEGER,
    VERSION         VARCHAR(10)
);

INSERT INTO REGULATORY.POLICY_DOCUMENTS VALUES
('POL-001', 'Prevention of Money Laundering Act 2002 - Section 12', 'PMLA', 'Reporting Obligations', '2023-04-01',
 'Every reporting entity shall furnish information of all transactions referred to in clause (b) of sub-section (1) of Section 12 to the Director within such time as may be prescribed. Cash transactions above INR 10,00,000 or its equivalent in foreign currency, all cash transactions where forged or counterfeit notes have been used, and all suspicious transactions whether or not made in cash must be reported to FIU-IND within the prescribed timeline.', 1, '2.0'),
('POL-002', 'RBI Master Direction - KYC Norms', 'RBI_KYC', 'Customer Due Diligence', '2023-07-01',
 'Regulated Entities shall carry out Customer Due Diligence (CDD) at the time of opening accounts, when there is doubt about the veracity of previously obtained data, when there is a suspicion of money laundering or terrorist financing, and when there is change in the beneficial ownership of the customer. Enhanced Due Diligence (EDD) is mandatory for PEPs, high-risk customers, and non-face-to-face transactions.', 1, '3.1'),
('POL-003', 'Basel III - Liquidity Coverage Ratio', 'BASEL_III', 'Pillar 1 - Minimum Requirements', '2023-01-01',
 'Banks shall maintain an adequate level of unencumbered High-Quality Liquid Assets (HQLA) that can be converted into cash to meet liquidity needs over a 30 calendar day period under a significantly severe liquidity stress scenario. The minimum LCR requirement is 100%. HQLA are categorized as Level 1 (cash, central bank reserves, sovereign securities), Level 2A (corporate bonds rated AA- or higher), and Level 2B (lower-rated corporate bonds, RMBS, equities).', 1, '4.0'),
('POL-004', 'Basel III - Net Stable Funding Ratio', 'BASEL_III', 'Pillar 1 - Funding Stability', '2023-01-01',
 'The NSFR requires banks to maintain a stable funding profile in relation to their on- and off-balance sheet activities. Available Stable Funding (ASF) must exceed Required Stable Funding (RSF) at all times, yielding a ratio of at least 100%. Capital instruments, preferred stock with maturity > 1 year, and stable deposits receive 90-100% ASF factors. Short-term unsecured wholesale funding receives 0% ASF factor.', 1, '4.0'),
('POL-005', 'RBI Circular - NPA Classification', 'RBI_IRAC', 'Income Recognition and Asset Classification', '2023-10-01',
 'An asset shall be classified as Non-Performing if interest or principal payment remains overdue for more than 90 days (for term loans) or the account remains out of order for more than 90 days (for OD/CC). Special Mention Accounts: SMA-0 (1-30 days), SMA-1 (31-60 days), SMA-2 (61-90 days). Sub-standard: NPA for <=12 months. Doubtful: NPA for >12 months. Loss: identified by bank/auditor/RBI as unrecoverable.', 1, '2.5'),
('POL-006', 'FEMA Regulations - Cross-border Transactions', 'FEMA', 'Current Account Transactions', '2023-06-01',
 'Any person may sell or draw foreign exchange to or from an authorized person for a current account transaction. Liberalized Remittance Scheme (LRS) allows resident individuals to remit up to USD 250,000 per financial year for permitted current/capital account transactions. All transactions above USD 25,000 require purpose code declaration and AD bank verification. Suspicious cross-border patterns must be reported to FIU-IND.', 1, '3.0'),
('POL-007', 'RBI Guidelines - Fraud Reporting', 'RBI_FRAUD', 'Fraud Classification and Reporting', '2024-01-01',
 'Banks and NBFCs shall report all frauds above INR 1 lakh to RBI within 3 weeks of detection. Frauds of INR 100 Cr and above: immediate flash report to RBI within 1 day, FIR within 1 week. Classification: Type A (misappropriation), Type B (fraudulent encashment), Type C (manipulation of books), Type D (unauthorized credit facility), Type E (cheating/forgery), Type F (cyber fraud). Red-flagged accounts (RFA) must be reported on CRILC platform.', 1, '1.5'),
('POL-008', 'Basel III - Credit Risk Standardized Approach', 'BASEL_III', 'Pillar 1 - Credit Risk', '2023-01-01',
 'Under the Standardized Approach, banks assign risk weights to exposures based on external credit ratings. Sovereign: 0-150% based on rating. Banks: 20-150%. Corporates: 20-150%. Retail: 75%. Residential mortgage: 35-100%. Commercial real estate: 100%. Past due exposures: 100-150% depending on specific provisions. Expected Loss (EL) = PD x LGD x EAD. Capital requirement = 8% of Risk Weighted Assets.', 1, '4.0'),
('POL-009', 'PMLA - Suspicious Transaction Indicators', 'PMLA', 'STR Filing Guidelines', '2023-04-01',
 'Indicators of suspicious transactions include: transactions inconsistent with customer profile, unusual cash deposits followed by immediate wire transfers, structuring deposits to avoid reporting thresholds, rapid movement of funds without clear economic purpose, transactions involving high-risk jurisdictions (FATF grey/black list), use of shell companies, round-tripping of funds, dormant accounts suddenly activated for large transfers, and multiple accounts operated by a single person or device.', 1, '2.0'),
('POL-010', 'RBI Framework - Prompt Corrective Action', 'RBI_PCA', 'Supervisory Intervention', '2023-09-01',
 'RBI may invoke PCA framework when: Capital adequacy (CRAR) < 10.25% (Risk Threshold 1), < 7.75% (RT2), < 3.625% (RT3). Net NPA > 6% (RT1), > 9% (RT2), > 12% (RT3). Return on Assets negative for 2 consecutive years (RT1), negative for 3 years (RT2), negative for 4 years (RT3). Mandatory actions include restriction on dividend, branch expansion, directors compensation, and merger/amalgamation requirements.', 1, '2.0');

-- Additional policy chunks
INSERT INTO REGULATORY.POLICY_DOCUMENTS
SELECT
    'POL-' || LPAD((10 + SEQ4())::VARCHAR, 3, '0') AS DOCUMENT_ID,
    CASE MOD(SEQ4(), 8)
        WHEN 0 THEN 'Basel III - Operational Risk Framework'
        WHEN 1 THEN 'RBI - Digital Lending Guidelines'
        WHEN 2 THEN 'SEBI - AML/CFT Circular for Market Intermediaries'
        WHEN 3 THEN 'IRDAI - AML Guidelines for Insurance Sector'
        WHEN 4 THEN 'RBI - Outsourcing Risk Management'
        WHEN 5 THEN 'Basel III - Market Risk Standard'
        WHEN 6 THEN 'RBI - IT Governance and Cyber Security'
        WHEN 7 THEN 'PMLA - Record Keeping Requirements'
    END AS TITLE,
    CASE MOD(SEQ4(), 8)
        WHEN 0 THEN 'BASEL_III' WHEN 1 THEN 'RBI_DIGITAL'
        WHEN 2 THEN 'SEBI_AML' WHEN 3 THEN 'IRDAI_AML'
        WHEN 4 THEN 'RBI_OUTSOURCING' WHEN 5 THEN 'BASEL_III'
        WHEN 6 THEN 'RBI_CYBER' WHEN 7 THEN 'PMLA'
    END AS REGULATION,
    'Section ' || UNIFORM(1, 20, RANDOM())::VARCHAR AS SECTION,
    DATEADD(DAY, -UNIFORM(0, 730, RANDOM()), CURRENT_DATE()) AS EFFECTIVE_DATE,
    CASE MOD(SEQ4(), 8)
        WHEN 0 THEN 'Operational risk capital is calculated using the Basic Indicator Approach (15% of average gross income over 3 years), Standardized Approach (12-18% by business line), or Advanced Measurement Approach (internal models). Loss events are categorized as: internal fraud, external fraud, employment practices, clients/products, physical assets damage, business disruption, and execution/delivery failures.'
        WHEN 1 THEN 'Digital lending platforms must disclose all-inclusive cost (APR), cooling-off period must be offered, data collected must be need-based with explicit consent, disbursement and repayment must flow directly between bank account and borrower (no pass-through via lending platform), and all fees must be paid to the Regulated Entity and not the platform.'
        WHEN 2 THEN 'Market intermediaries shall implement risk-based AML program, file STRs within 10 days of forming suspicion, maintain records for 5 years post-transaction, conduct ongoing due diligence on all clients, and apply enhanced measures for PEPs and clients from non-compliant FATF jurisdictions. Wire transfers above INR 50,000 must carry originator and beneficiary details.'
        WHEN 3 THEN 'Insurance companies shall verify identity of all policyholders paying premiums above INR 50,000 annually. Surrenders within 2 years, free-look cancellations with refund to third-party, and single premium policies above INR 5 lakh require enhanced verification. Suspicious patterns include multiple policies with same beneficiary or frequent policy changes.'
        WHEN 4 THEN 'Banks must conduct comprehensive risk assessment before outsourcing, maintain effective oversight, ensure business continuity, protect customer data, and retain ability to comply with regulatory requirements. Cloud computing arrangements require data residency in India for critical systems. Subcontracting requires prior approval.'
        WHEN 5 THEN 'Market risk capital covers interest rate risk, equity position risk, foreign exchange risk, and commodity risk in the trading book. Revised market risk framework (FRTB) introduces Sensitivities-Based Method, Default Risk Charge, and Residual Risk Add-on. Internal models must pass P&L attribution and backtesting requirements.'
        WHEN 6 THEN 'Banks must implement continuous cybersecurity monitoring, report cyber incidents to CERT-In within 6 hours, maintain SOC with 24x7 coverage, implement zero-trust architecture, conduct quarterly VAPT, and ensure board-level oversight of cyber risk. Data breach notification to affected customers within 72 hours of discovery is mandatory.'
        WHEN 7 THEN 'Reporting entities must maintain records of all transactions (domestic and international) for minimum 5 years from date of transaction. Records of customer identity must be maintained for 5 years after closure of account or termination of business relationship. All records must be sufficient to permit reconstruction of individual transactions.'
    END AS CONTENT_CHUNK,
    UNIFORM(1, 5, RANDOM()) AS CHUNK_INDEX,
    CASE WHEN UNIFORM(1, 10, RANDOM()) <= 7 THEN '2.0' ELSE '3.0' END AS VERSION
FROM TABLE(GENERATOR(ROWCOUNT => 40));

-- ============================================================================
-- 9. AUDIT FINDINGS (documented findings with evidence)
-- ============================================================================
CREATE OR REPLACE TABLE REGULATORY.AUDIT_FINDINGS (
    FINDING_ID          VARCHAR(20),
    FINDING_DATE        DATE,
    CATEGORY            VARCHAR(50),
    SEVERITY            VARCHAR(10),    -- LOW, MEDIUM, HIGH, CRITICAL
    TITLE               VARCHAR(200),
    DESCRIPTION         VARCHAR(2000),
    EVIDENCE_REFERENCES VARCHAR(500),   -- links to supporting signals/transactions
    REMEDIATION_STATUS  VARCHAR(20),    -- OPEN, IN_PROGRESS, REMEDIATED, ACCEPTED_RISK
    ASSIGNED_TO         VARCHAR(100),
    DUE_DATE            DATE,
    REGULATION_REFERENCE VARCHAR(100)
);

INSERT INTO REGULATORY.AUDIT_FINDINGS
SELECT
    'FIND-' || LPAD(SEQ4()::VARCHAR, 5, '0') AS FINDING_ID,
    DATEADD(DAY, -UNIFORM(0, 180, RANDOM()), CURRENT_DATE()) AS FINDING_DATE,
    CASE MOD(SEQ4(), 8)
        WHEN 0 THEN 'AML_COMPLIANCE' WHEN 1 THEN 'KYC_DEFICIENCY'
        WHEN 2 THEN 'TRANSACTION_MONITORING' WHEN 3 THEN 'CAPITAL_ADEQUACY'
        WHEN 4 THEN 'LIQUIDITY_RISK' WHEN 5 THEN 'OPERATIONAL_RISK'
        WHEN 6 THEN 'FRAUD_CONTROL' WHEN 7 THEN 'DATA_GOVERNANCE'
    END AS CATEGORY,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 20 THEN 'LOW'
         WHEN UNIFORM(1, 100, RANDOM()) <= 55 THEN 'MEDIUM'
         WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN 'HIGH'
         ELSE 'CRITICAL' END AS SEVERITY,
    CASE MOD(SEQ4(), 10)
        WHEN 0 THEN 'Delayed STR filing exceeding 7-day regulatory timeline'
        WHEN 1 THEN 'Incomplete KYC documentation for high-risk customers'
        WHEN 2 THEN 'Transaction monitoring rules not calibrated for NBFC products'
        WHEN 3 THEN 'Capital buffer below internal threshold during stress test'
        WHEN 4 THEN 'LCR breach on 3 consecutive days without escalation'
        WHEN 5 THEN 'Inadequate segregation of duties in treasury operations'
        WHEN 6 THEN 'Fraud detection model drift - false negative rate increased 40%'
        WHEN 7 THEN 'Customer data retained beyond regulatory mandate without purging'
        WHEN 8 THEN 'Cross-border transaction screening gaps for FATF grey-list countries'
        WHEN 9 THEN 'Board risk committee not informed of material risk events within SLA'
    END AS TITLE,
    CASE MOD(SEQ4(), 10)
        WHEN 0 THEN 'Review of 50 STR filings found 12 (24%) were filed beyond the mandated 7-day window from date of suspicion formation. Average delay was 14 days. Root cause: manual review bottleneck in compliance team and lack of automated escalation for pending reviews.'
        WHEN 1 THEN '35 high-risk customers (risk tier: HIGH or CRITICAL) found with expired KYC documents (>12 months since last review). 8 customers are PEPs with no enhanced due diligence documentation on file. Immediate remediation required per RBI Master Direction.'
        WHEN 2 THEN 'Transaction monitoring rules designed for traditional banking products do not adequately cover NBFC-specific products (microfinance, gold loans, P2P lending). 15 known typologies for NBFC fraud are not covered by current rule set. Gap analysis attached.'
        WHEN 3 THEN 'Q3 stress test results show CRAR dropping to 9.8% under severe adverse scenario, below internal buffer of 10.5% (regulatory minimum 9%). Concentrated exposure to real estate sector (18% of book) is primary driver. Capital plan revision needed.'
        WHEN 4 THEN 'LCR fell below 100% on Sept 12-14 due to unexpected wholesale deposit outflow. Breach was not escalated to ALCO within mandated 4-hour window. Contingency Funding Plan (CFP) not activated despite protocol trigger. Process failure in Treasury Middle Office.'
        WHEN 5 THEN 'Single dealer authorized to both initiate and approve treasury transactions up to INR 50 Cr without independent verification. Compensating controls (post-trade surveillance) found to be ineffective due to T+2 review lag. Potential for unauthorized trading.'
        WHEN 6 THEN 'Quarterly model validation shows fraud detection model (v3.2) precision dropped from 87% to 71% over last quarter. False negative rate for structuring patterns increased from 5% to 19%. Model retraining overdue by 45 days. Estimated undetected fraud exposure: INR 3.2 Cr.'
        WHEN 7 THEN 'Data retention audit found 45,000 customer records retained 3+ years beyond the 5-year PMLA mandate without documented business justification. Privacy risk assessment not conducted for extended retention. Non-compliance with proposed Digital Personal Data Protection Act provisions.'
        WHEN 8 THEN 'Sanctions screening system not updated for latest FATF grey-list additions (Myanmar, South Africa as of Oct 2023). 127 transactions to/from these jurisdictions processed without enhanced screening in Q3. Potential regulatory penalty exposure.'
        WHEN 9 THEN 'Three material risk events (>INR 10 Cr potential impact) identified in October were reported to Board Risk Committee only in the quarterly meeting (45-day delay). Governance framework requires reporting within 48 hours for events exceeding materiality threshold.'
    END AS DESCRIPTION,
    'SIG-' || LPAD(UNIFORM(1, 990, RANDOM())::VARCHAR, 8, '0') || ', TXN-' ||
        CASE MOD(SEQ4(), 5)
            WHEN 0 THEN 'STRUCT' WHEN 1 THEN 'VELOC' WHEN 2 THEN 'RTRIP'
            WHEN 3 THEN 'DORMT' WHEN 4 THEN 'GEOAN'
        END || '-' || LPAD(UNIFORM(1, 100, RANDOM())::VARCHAR, 5, '0') AS EVIDENCE_REFERENCES,
    CASE WHEN UNIFORM(1, 100, RANDOM()) <= 30 THEN 'OPEN'
         WHEN UNIFORM(1, 100, RANDOM()) <= 60 THEN 'IN_PROGRESS'
         WHEN UNIFORM(1, 100, RANDOM()) <= 85 THEN 'REMEDIATED'
         ELSE 'ACCEPTED_RISK' END AS REMEDIATION_STATUS,
    CASE MOD(SEQ4(), 5)
        WHEN 0 THEN 'Chief Compliance Officer' WHEN 1 THEN 'Head - AML'
        WHEN 2 THEN 'CRO - Credit Risk' WHEN 3 THEN 'Head - Treasury'
        WHEN 4 THEN 'CISO'
    END AS ASSIGNED_TO,
    DATEADD(DAY, UNIFORM(15, 90, RANDOM()), CURRENT_DATE()) AS DUE_DATE,
    CASE MOD(SEQ4(), 5)
        WHEN 0 THEN 'PMLA Section 12' WHEN 1 THEN 'RBI KYC Master Direction'
        WHEN 2 THEN 'Basel III Pillar 1' WHEN 3 THEN 'RBI LCR Guidelines'
        WHEN 4 THEN 'RBI Cyber Security Framework'
    END AS REGULATION_REFERENCE
FROM TABLE(GENERATOR(ROWCOUNT => 100));

-- ============================================================================
-- 10. PIPELINE INFRASTRUCTURE (Streams, Dynamic Tables, Tasks)
-- ============================================================================
USE SCHEMA PIPELINES;

-- Stream on transactions for CDC
CREATE OR REPLACE STREAM PIPELINES.TRANSACTIONS_STREAM
    ON TABLE RAW.TRANSACTIONS
    APPEND_ONLY = TRUE;

-- Dynamic Table: Enriched transactions (joins customer risk + account info)
CREATE OR REPLACE DYNAMIC TABLE PIPELINES.ENRICHED_TRANSACTIONS
    TARGET_LAG = '1 minute'
    WAREHOUSE = COMPUTE_WH
AS
SELECT
    t.TRANSACTION_ID,
    t.ACCOUNT_ID,
    t.CUSTOMER_ID,
    t.TRANSACTION_TIMESTAMP,
    t.AMOUNT,
    t.CURRENCY,
    t.TRANSACTION_TYPE,
    t.CHANNEL,
    t.MERCHANT_CATEGORY,
    t.ORIGINATING_COUNTRY,
    t.DESTINATION_COUNTRY,
    t.IS_FLAGGED,
    c.RISK_TIER AS CUSTOMER_RISK_TIER,
    c.PEP_FLAG,
    c.KYC_STATUS,
    a.ACCOUNT_TYPE,
    a.ACCOUNT_STATUS,
    CASE
        WHEN t.AMOUNT > 1000000 AND c.RISK_TIER IN ('HIGH', 'CRITICAL') THEN 'HIGH_VALUE_HIGH_RISK'
        WHEN t.IS_FLAGGED = TRUE THEN 'FLAGGED'
        WHEN t.ORIGINATING_COUNTRY != t.DESTINATION_COUNTRY AND t.AMOUNT > 500000 THEN 'LARGE_CROSS_BORDER'
        ELSE 'NORMAL'
    END AS RISK_CATEGORY
FROM RAW.TRANSACTIONS t
LEFT JOIN RAW.CUSTOMERS c ON t.CUSTOMER_ID = c.CUSTOMER_ID
LEFT JOIN RAW.ACCOUNTS a ON t.ACCOUNT_ID = a.ACCOUNT_ID;

-- Dynamic Table: Regulatory aggregates for Basel/Liquidity reporting
CREATE OR REPLACE DYNAMIC TABLE PIPELINES.DAILY_RISK_SUMMARY
    TARGET_LAG = '5 minutes'
    WAREHOUSE = COMPUTE_WH
AS
SELECT
    DATE(t.TRANSACTION_TIMESTAMP) AS REPORT_DATE,
    t.CUSTOMER_ID,
    c.RISK_TIER,
    COUNT(*) AS TXN_COUNT,
    SUM(t.AMOUNT) AS TOTAL_AMOUNT,
    SUM(CASE WHEN t.IS_FLAGGED THEN 1 ELSE 0 END) AS FLAGGED_COUNT,
    SUM(CASE WHEN t.ORIGINATING_COUNTRY != t.DESTINATION_COUNTRY THEN t.AMOUNT ELSE 0 END) AS CROSS_BORDER_AMOUNT,
    MAX(t.AMOUNT) AS MAX_SINGLE_TXN,
    COUNT(DISTINCT t.ORIGINATING_COUNTRY) AS UNIQUE_COUNTRIES
FROM RAW.TRANSACTIONS t
LEFT JOIN RAW.CUSTOMERS c ON t.CUSTOMER_ID = c.CUSTOMER_ID
GROUP BY 1, 2, 3;

-- Task: AML Screening (runs every 15 minutes)
CREATE OR REPLACE TASK PIPELINES.AML_SCREENING_TASK
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '15 MINUTE'
    WHEN SYSTEM$STREAM_HAS_DATA('PIPELINES.TRANSACTIONS_STREAM')
AS
    INSERT INTO CURATED.FRAUD_SIGNALS (SIGNAL_ID, TRANSACTION_ID, SIGNAL_TYPE, CONFIDENCE_SCORE, RULE_TRIGGERED, DETECTION_TIMESTAMP, ANALYST_REVIEWED, DISPOSITION)
    SELECT
        'SIG-AUTO-' || UUID_STRING() AS SIGNAL_ID,
        TRANSACTION_ID,
        CASE
            WHEN AMOUNT BETWEEN 900000 AND 999999 THEN 'STRUCTURING'
            WHEN ORIGINATING_COUNTRY != DESTINATION_COUNTRY AND AMOUNT > 500000 THEN 'CROSS_BORDER_HIGH_VALUE'
            ELSE 'ANOMALY'
        END AS SIGNAL_TYPE,
        0.7500 AS CONFIDENCE_SCORE,
        'AUTO_RULE: Stream-based real-time detection' AS RULE_TRIGGERED,
        CURRENT_TIMESTAMP() AS DETECTION_TIMESTAMP,
        FALSE AS ANALYST_REVIEWED,
        'UNDER_REVIEW' AS DISPOSITION
    FROM PIPELINES.TRANSACTIONS_STREAM
    WHERE IS_FLAGGED = TRUE
       OR (AMOUNT BETWEEN 900000 AND 999999)
       OR (ORIGINATING_COUNTRY != DESTINATION_COUNTRY AND AMOUNT > 500000);

-- Resume the task
ALTER TASK PIPELINES.AML_SCREENING_TASK RESUME;