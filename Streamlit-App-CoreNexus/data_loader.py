# ============================================================
# Co-authored with CoCo
# data_loader.py
# Banking Risk & Compliance Dashboard
# ============================================================

import streamlit as st
from snowflake.snowpark.context import get_active_session


# ============================================================
# SNOWFLAKE SESSION
# ============================================================

def _get_session():
    """
    Get the active Snowflake session provided by
    Streamlit in Snowflake.
    """
    return get_active_session()


# ============================================================
# CREDIT RISK
# ============================================================

@st.cache_data(ttl=600)
def load_credit_risk_scores():

    session = _get_session()

    return session.sql("""
        SELECT
            SCORE_ID,
            ACCOUNT_ID,
            CUSTOMER_ID,
            ASSESSMENT_DATE,
            PD_SCORE,
            LGD_ESTIMATE,
            EAD_AMOUNT,
            RISK_WEIGHT,
            CREDIT_RATING,
            DAYS_PAST_DUE,
            NPA_STATUS,
            PROVISION_AMOUNT
        FROM BANKING_RISK_COMPLIANCE.CURATED.CREDIT_RISK_SCORES
        ORDER BY ASSESSMENT_DATE DESC
    """).to_pandas()


# ============================================================
# FRAUD SIGNALS
# ============================================================

@st.cache_data(ttl=600)
def load_fraud_signals():

    session = _get_session()

    return session.sql("""
        SELECT
            SIGNAL_ID,
            TRANSACTION_ID,
            SIGNAL_TYPE,
            CONFIDENCE_SCORE,
            RULE_TRIGGERED,
            DETECTION_TIMESTAMP,
            ANALYST_REVIEWED,
            DISPOSITION
        FROM BANKING_RISK_COMPLIANCE.CURATED.FRAUD_SIGNALS
        ORDER BY DETECTION_TIMESTAMP DESC
    """).to_pandas()


# ============================================================
# LIQUIDITY
# ============================================================

@st.cache_data(ttl=600)
def load_liquidity_positions():

    session = _get_session()

    return session.sql("""
        SELECT
            POSITION_DATE,
            HQLA_LEVEL1,
            HQLA_LEVEL2A,
            HQLA_LEVEL2B,
            TOTAL_HQLA,
            NET_CASH_OUTFLOW_30D,
            LCR_RATIO,
            NSFR_RATIO,
            STRESS_LCR,
            BREACH_FLAG
        FROM BANKING_RISK_COMPLIANCE.CURATED.LIQUIDITY_POSITIONS
        ORDER BY POSITION_DATE DESC
    """).to_pandas()


# ============================================================
# DAILY RISK SUMMARY
# ============================================================

@st.cache_data(ttl=600)
def load_daily_risk_summary():

    session = _get_session()

    return session.sql("""
        SELECT
            REPORT_DATE,
            CUSTOMER_ID,
            RISK_TIER,
            TXN_COUNT,
            TOTAL_AMOUNT,
            FLAGGED_COUNT,
            CROSS_BORDER_AMOUNT,
            MAX_SINGLE_TXN,
            UNIQUE_COUNTRIES
        FROM BANKING_RISK_COMPLIANCE.PIPELINES.DAILY_RISK_SUMMARY
        ORDER BY REPORT_DATE DESC
    """).to_pandas()


# ============================================================
# ENRICHED TRANSACTIONS
# ============================================================

@st.cache_data(ttl=600)
def load_enriched_transactions():

    session = _get_session()

    return session.sql("""
        SELECT
            TRANSACTION_ID,
            ACCOUNT_ID,
            CUSTOMER_ID,
            TRANSACTION_TIMESTAMP,
            AMOUNT,
            CURRENCY,
            TRANSACTION_TYPE,
            CHANNEL,
            MERCHANT_CATEGORY,
            ORIGINATING_COUNTRY,
            DESTINATION_COUNTRY,
            IS_FLAGGED,
            CUSTOMER_RISK_TIER,
            PEP_FLAG,
            KYC_STATUS,
            ACCOUNT_TYPE,
            ACCOUNT_STATUS,
            RISK_CATEGORY
        FROM BANKING_RISK_COMPLIANCE.PIPELINES.ENRICHED_TRANSACTIONS
        ORDER BY TRANSACTION_TIMESTAMP DESC
    """).to_pandas()


# ============================================================
# AML FILINGS
# ============================================================

@st.cache_data(ttl=600)
def load_aml_filings():

    session = _get_session()

    return session.sql("""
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
        ORDER BY FILING_DATE DESC
    """).to_pandas()


# ============================================================
# AUDIT FINDINGS
# ============================================================

@st.cache_data(ttl=600)
def load_audit_findings():

    session = _get_session()

    return session.sql("""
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
        ORDER BY FINDING_DATE DESC
    """).to_pandas()


# ============================================================
# CUSTOMERS
# ============================================================

@st.cache_data(ttl=600)
def load_customers():

    session = _get_session()

    return session.sql("""
        SELECT
            CUSTOMER_ID,
            FULL_NAME,
            DATE_OF_BIRTH,
            NATIONALITY,
            RESIDENCE_COUNTRY,
            KYC_STATUS,
            RISK_TIER,
            PEP_FLAG,
            ONBOARDING_DATE,
            LAST_KYC_REVIEW,
            OCCUPATION,
            ANNUAL_INCOME,
            SOURCE_OF_FUNDS
        FROM BANKING_RISK_COMPLIANCE.RAW.CUSTOMERS
    """).to_pandas()


# ============================================================
# KPI SUMMARY
# ============================================================

@st.cache_data(ttl=600)
def load_kpi_summary():

    session = _get_session()

    return session.sql("""
        SELECT

            (
                SELECT COUNT(*)
                FROM BANKING_RISK_COMPLIANCE.CURATED.CREDIT_RISK_SCORES
                WHERE NPA_STATUS != 'STANDARD'
            ) AS NPA_COUNT,

            (
                SELECT AVG(PD_SCORE)
                FROM BANKING_RISK_COMPLIANCE.CURATED.CREDIT_RISK_SCORES
            ) AS AVG_PD_SCORE,

            (
                SELECT COALESCE(SUM(PROVISION_AMOUNT), 0)
                FROM BANKING_RISK_COMPLIANCE.CURATED.CREDIT_RISK_SCORES
            ) AS TOTAL_PROVISIONS,

            (
                SELECT COUNT(*)
                FROM BANKING_RISK_COMPLIANCE.CURATED.FRAUD_SIGNALS
                WHERE DISPOSITION = 'CONFIRMED_FRAUD'
            ) AS CONFIRMED_FRAUDS,

            (
                SELECT COUNT(*)
                FROM BANKING_RISK_COMPLIANCE.CURATED.FRAUD_SIGNALS
                WHERE ANALYST_REVIEWED = FALSE
            ) AS PENDING_REVIEWS,

            (
                SELECT LCR_RATIO
                FROM BANKING_RISK_COMPLIANCE.CURATED.LIQUIDITY_POSITIONS
                ORDER BY POSITION_DATE DESC
                LIMIT 1
            ) AS LATEST_LCR,

            (
                SELECT NSFR_RATIO
                FROM BANKING_RISK_COMPLIANCE.CURATED.LIQUIDITY_POSITIONS
                ORDER BY POSITION_DATE DESC
                LIMIT 1
            ) AS LATEST_NSFR,

            (
                SELECT COUNT(*)
                FROM BANKING_RISK_COMPLIANCE.REGULATORY.AML_FILINGS
                WHERE STATUS = 'SUBMITTED'
            ) AS AML_SUBMITTED,

            (
                SELECT COUNT(*)
                FROM BANKING_RISK_COMPLIANCE.REGULATORY.AUDIT_FINDINGS
                WHERE REMEDIATION_STATUS = 'IN_PROGRESS'
            ) AS OPEN_FINDINGS,

            (
                SELECT COUNT(*)
                FROM BANKING_RISK_COMPLIANCE.REGULATORY.AUDIT_FINDINGS
                WHERE SEVERITY IN ('HIGH', 'CRITICAL')
            ) AS HIGH_SEV_FINDINGS

    """).to_pandas()
