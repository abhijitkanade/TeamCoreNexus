-- ============================================================
-- CORTEX SEARCH SERVICES
-- Search over regulatory text data (policy docs, AML filings, audit findings)
-- Requires: SYSADMIN role (or role with CREATE CORTEX SEARCH SERVICE privilege)
-- ============================================================

USE ROLE SYSADMIN;
USE WAREHOUSE COMPUTE_WH;
USE DATABASE BANKING_RISK_COMPLIANCE;

-- 1. Cortex Search on Policy Documents
-- Enables natural language search over regulatory policy content
CREATE OR REPLACE CORTEX SEARCH SERVICE BANKING_RISK_COMPLIANCE.REGULATORY.POLICY_SEARCH_SERVICE
  ON CONTENT_CHUNK
  ATTRIBUTES TITLE, REGULATION, SECTION, EFFECTIVE_DATE, VERSION
  WAREHOUSE = COMPUTE_WH
  TARGET_LAG = '1 day'
  AS (
    SELECT
        DOCUMENT_ID,
        TITLE,
        REGULATION,
        SECTION,
        EFFECTIVE_DATE,
        CONTENT_CHUNK,
        CHUNK_INDEX,
        VERSION
    FROM BANKING_RISK_COMPLIANCE.REGULATORY.POLICY_DOCUMENTS
  );

-- 2. Cortex Search on AML Filings
-- Enables search over suspicious activity narratives
CREATE OR REPLACE CORTEX SEARCH SERVICE BANKING_RISK_COMPLIANCE.REGULATORY.AML_FILINGS_SEARCH_SERVICE
  ON NARRATIVE
  ATTRIBUTES FILING_TYPE, FILING_DATE, STATUS, PRIORITY, REPORTING_ENTITY
  WAREHOUSE = COMPUTE_WH
  TARGET_LAG = '1 day'
  AS (
    SELECT
        FILING_ID,
        FILING_TYPE,
        CUSTOMER_ID,
        ACCOUNT_ID,
        FILING_DATE,
        REPORTING_ENTITY,
        SUSPICIOUS_ACTIVITY_START,
        SUSPICIOUS_ACTIVITY_END,
        TOTAL_AMOUNT_INVOLVED,
        NARRATIVE,
        STATUS,
        FIU_REFERENCE,
        PRIORITY
    FROM BANKING_RISK_COMPLIANCE.REGULATORY.AML_FILINGS
  );

-- 3. Cortex Search on Audit Findings
-- Enables search over audit finding descriptions and evidence
CREATE OR REPLACE CORTEX SEARCH SERVICE BANKING_RISK_COMPLIANCE.REGULATORY.AUDIT_FINDINGS_SEARCH_SERVICE
  ON DESCRIPTION
  ATTRIBUTES CATEGORY, SEVERITY, TITLE, REMEDIATION_STATUS, REGULATION_REFERENCE
  WAREHOUSE = COMPUTE_WH
  TARGET_LAG = '1 day'
  AS (
    SELECT
        FINDING_ID,
        FINDING_DATE,
        CATEGORY,
        SEVERITY,
        TITLE,
        DESCRIPTION,
        EVIDENCE_REFERENCES,
        REMEDIATION_STATUS,
        ASSIGNED_TO,
        DUE_DATE,
        REGULATION_REFERENCE
    FROM BANKING_RISK_COMPLIANCE.REGULATORY.AUDIT_FINDINGS
  );

-- ============================================================
-- VERIFY CORTEX SEARCH SERVICES
-- ============================================================
SHOW CORTEX SEARCH SERVICES IN SCHEMA BANKING_RISK_COMPLIANCE.REGULATORY;

-- ============================================================
-- EXAMPLE QUERIES USING CORTEX SEARCH
-- ============================================================

-- Search for KYC-related policies
SELECT PARSE_JSON(
  SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'BANKING_RISK_COMPLIANCE.REGULATORY.POLICY_SEARCH_SERVICE',
    '{
      "query": "KYC requirements for high-risk customers",
      "columns": ["TITLE", "REGULATION", "SECTION", "CONTENT_CHUNK"],
      "limit": 5
    }'
  )
) AS results;

-- Search for structuring-related AML filings
SELECT PARSE_JSON(
  SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'BANKING_RISK_COMPLIANCE.REGULATORY.AML_FILINGS_SEARCH_SERVICE',
    '{
      "query": "structuring transactions to avoid reporting thresholds",
      "columns": ["FILING_TYPE", "NARRATIVE", "STATUS", "PRIORITY"],
      "limit": 5
    }'
  )
) AS results;