# Banking Risk & Compliance Dashboard with KPI gradient container
# Co-authored with CoCo
# streamlit_app.py
# Banking Risk & Compliance Dashboard
# ==============================================================

import streamlit as st
import pandas as pd

from snowflake.snowpark.context import get_active_session

from data_loader import (
    load_credit_risk_scores,
    load_fraud_signals,
    load_liquidity_positions,
    load_enriched_transactions,
    load_aml_filings,
    load_audit_findings,
    load_customers,
    load_kpi_summary,
)

from chatbot import render_chatbot


# ============================================================
# PAGE CONFIGURATION
# ============================================================

st.set_page_config(
    page_title="Core Nexus",
    page_icon=":shield:",
    layout="wide",
    initial_sidebar_state="expanded",
)


# ============================================================
# THEME / CUSTOM CSS
# ============================================================

st.markdown(
    """
    <style>

    /* ========================================================
       MAIN APPLICATION BACKGROUND
       ======================================================== */

    .stApp {
        background-color: #F8FAFC;
    }


    /* ========================================================
       SIDEBAR
       ======================================================== */

    section[data-testid="stSidebar"] {
        background: linear-gradient(
            135deg,
            #071A3D 0%,
            #0B2A5B 35%,
            #123F73 70%,
            #0B1F57 100%
        );

        background-size: 400% 400%;

        animation: sidebarGradient 12s ease infinite;
    }


    @keyframes sidebarGradient {

        0% {
            background-position: 0% 50%;
        }

        25% {
            background-position: 50% 100%;
        }

        50% {
            background-position: 100% 50%;
        }

        75% {
            background-position: 50% 0%;
        }

        100% {
            background-position: 0% 50%;
        }

    }


    /* ========================================================
       SIDEBAR TEXT
       ======================================================== */

    section[data-testid="stSidebar"] * {
        color: #F8FAFC !important;
    }


    /* ========================================================
       SIDEBAR BUTTONS
       ======================================================== */

    .stButton > button {

        background: linear-gradient(
            135deg,
            #1E293B,
            #243B64,
            #1E3A5F
        );

        background-size: 200% 200%;

        border: 1px solid #3B5A82;

        color: #FFFFFF !important;

        border-radius: 8px;

        font-weight: 500;

        transition: all 0.3s ease;

        text-align: left;
    }


    .stButton > button:hover {

        background: linear-gradient(
            135deg,
            #2563EB,
            #0891B2,
            #06B6D4
        );

        background-size: 200% 200%;

        animation: buttonGradient 3s ease infinite;

        border-color: #38BDF8;

        color: #FFFFFF !important;

        box-shadow:
            0 4px 15px rgba(37, 99, 235, 0.35);

        transform: translateY(-2px);
    }


    @keyframes buttonGradient {

        0% {
            background-position: 0% 50%;
        }

        50% {
            background-position: 100% 50%;
        }

        100% {
            background-position: 0% 50%;
        }

    }


    /* ========================================================
       ACTIVE SIDEBAR BUTTON
       ======================================================== */

    .stButton > button[kind="primary"],
    .stButton > button[data-testid="baseButton-primary"] {

        background: linear-gradient(
            135deg,
            #2563EB,
            #0891B2,
            #06B6D4
        );

        background-size: 300% 300%;

        animation: activeButtonGradient 6s ease infinite;

        border: 1px solid #38BDF8;

        color: #FFFFFF !important;

        font-weight: 700;

        border-radius: 8px;

        box-shadow:
            0 4px 14px rgba(37, 99, 235, 0.30);

        text-align: left;
    }


    @keyframes activeButtonGradient {

        0% {
            background-position: 0% 50%;
        }

        50% {
            background-position: 100% 50%;
        }

        100% {
            background-position: 0% 50%;
        }

    }


    .stButton > button[kind="primary"]:hover,
    .stButton > button[data-testid="baseButton-primary"]:hover {

        background: linear-gradient(
            135deg,
            #1D4ED8,
            #0284C7,
            #0891B2
        );

        border-color: #67E8F9;

        color: #FFFFFF !important;
    }


    /* ========================================================
       MAIN PAGE H1
       ======================================================== */

    h1 {

        text-align: center !important;

        color: #FFFFFF !important;

        font-family: 'Inter', sans-serif !important;

        font-size: 2rem !important;

        font-weight: 800 !important;

        letter-spacing: -0.02em !important;

        padding: 18px 25px !important;

        margin-top: 10px !important;

        margin-bottom: 20px !important;

        border-radius: 12px;

        border: 1px solid rgba(56, 189, 248, 0.55);

        background: linear-gradient(
            135deg,
            #0F172A,
            #123F73,
            #2563EB,
            #0891B2,
            #0F766E
        );

        background-size: 400% 400%;

        animation: headerGradient 10s ease infinite;

        box-shadow:
            0 6px 20px rgba(15, 23, 42, 0.18);
    }


    /* ========================================================
       H2
       ======================================================== */

    h2 {

        text-align: center !important;

        color: #FFFFFF !important;

        font-family: 'Inter', sans-serif !important;

        font-size: 1.45rem !important;

        font-weight: 750 !important;

        letter-spacing: -0.01em !important;

        padding: 13px 20px !important;

        margin-top: 18px !important;

        margin-bottom: 15px !important;

        border-radius: 10px;

        border: 1px solid rgba(56, 189, 248, 0.45);

        background: linear-gradient(
            135deg,
            #0F172A,
            #1E3A5F,
            #2563EB,
            #0891B2
        );

        background-size: 400% 400%;

        animation: headerGradient 10s ease infinite;

        box-shadow:
            0 4px 15px rgba(15, 23, 42, 0.15);
    }


    /* ========================================================
       H3
       ======================================================== */

    h3 {

        text-align: center !important;

        color: #FFFFFF !important;

        font-family: 'Inter', sans-serif !important;

        font-size: 1.15rem !important;

        font-weight: 700 !important;

        letter-spacing: 0 !important;

        padding: 10px 18px !important;

        margin-top: 14px !important;

        margin-bottom: 12px !important;

        border-radius: 8px;

        border: 1px solid rgba(56, 189, 248, 0.40);

        background: linear-gradient(
            135deg,
            #172554,
            #1E40AF,
            #0369A1,
            #0E7490
        );

        background-size: 400% 400%;

        animation: headerGradient 10s ease infinite;

        box-shadow:
            0 3px 12px rgba(15, 23, 42, 0.12);
    }


    /* ========================================================
       HEADER GRADIENT ANIMATION
       ======================================================== */

    @keyframes headerGradient {

        0% {
            background-position: 0% 50%;
        }

        25% {
            background-position: 50% 100%;
        }

        50% {
            background-position: 100% 50%;
        }

        75% {
            background-position: 50% 0%;
        }

        100% {
            background-position: 0% 50%;
        }

    }


    /* ========================================================
       KPI CARDS
       ======================================================== */

    [data-testid="stMetric"] {

        background: linear-gradient(
            135deg,
            #FFFFFF 0%,
            #F0F9FF 50%,
            #E0F2FE 100%
        );

        border: 2px solid transparent;

        border-radius: 14px;

        background-clip: padding-box;

        padding: 18px 20px;

        min-height: 105px;

        position: relative;

        box-shadow:
            0 5px 15px rgba(14, 116, 144, 0.18);

        transition:
            transform 0.25s ease,
            box-shadow 0.25s ease;
    }


    [data-testid="stMetric"]::before {

        content: "";

        position: absolute;

        top: -2px;
        left: -2px;
        right: -2px;
        bottom: -2px;

        border-radius: 15px;

        background: linear-gradient(
            135deg,
            #2563EB 0%,
            #0891B2 30%,
            #06B6D4 60%,
            #38BDF8 100%
        );

        background-size: 300% 300%;

        animation: kpiBorderGradient 6s ease infinite;

        z-index: -1;
    }


    @keyframes kpiBorderGradient {

        0% {
            background-position: 0% 50%;
        }

        50% {
            background-position: 100% 50%;
        }

        100% {
            background-position: 0% 50%;
        }

    }


    [data-testid="stMetric"]:hover {

        transform: translateY(-3px);

        box-shadow:
            0 8px 22px rgba(14, 116, 144, 0.30);
    }


    /* ========================================================
       KPI LABEL
       ======================================================== */

    [data-testid="stMetricLabel"] {

        color: #0F3D5E !important;

        font-size: 0.85rem !important;

        font-weight: 700 !important;

        opacity: 1 !important;
    }


    [data-testid="stMetricLabel"] p {

        color: #0F3D5E !important;

        font-weight: 700 !important;
    }


    /* ========================================================
       KPI VALUE
       ======================================================== */

    [data-testid="stMetricValue"] {

        color: #073B5C !important;

        font-size: 1.65rem !important;

        font-weight: 800 !important;

        opacity: 1 !important;
    }


    [data-testid="stMetricValue"] div {

        color: #073B5C !important;

        font-weight: 800 !important;
    }


    [data-testid="stMetricValue"] p {

        color: #073B5C !important;

        font-weight: 800 !important;
    }


    /* ========================================================
       METRIC DELTA
       ======================================================== */

    [data-testid="stMetricDelta"] {

        color: #0F3D5E !important;

        font-weight: 600 !important;
    }


    /* ========================================================
       DIVIDERS
       ======================================================== */

    hr {

        border-color: #B3E5FC;
    }


    /* ========================================================
       TABS
       ======================================================== */

    .stTabs [data-baseweb="tab"] {

        color: #11567F;

        font-weight: 600;
    }


    .stTabs [aria-selected="true"] {

        border-bottom-color: #29B5E8;

        color: #29B5E8;
    }


    /* ========================================================
       CAPTIONS
       ======================================================== */

    .stCaption {

        text-align: center;
    }


    /* ========================================================
       DATAFRAME
       ======================================================== */

    [data-testid="stDataFrame"] {

        border-radius: 10px;
    }


    </style>
    """,
    unsafe_allow_html=True,
)


# ============================================================
# SNOWFLAKE ACTIVE SESSION
# ============================================================

try:

    session = get_active_session()

except Exception as e:

    st.error(
        "Unable to get the active Snowflake session: "
        + str(e)
    )

    st.stop()


# ============================================================
# HELPER FUNCTIONS
# ============================================================

def safe_float(value, default=0.0):

    try:

        if pd.isna(value):
            return default

        return float(value)

    except (TypeError, ValueError):

        return default


def safe_int(value, default=0):

    try:

        if pd.isna(value):
            return default

        return int(value)

    except (TypeError, ValueError):

        return default


def show_metric(label, value):

    st.metric(
        label=label,
        value=value
    )


def show_table(data):

    st.dataframe(
        data,
        use_container_width=True
    )


def show_section(title):

    st.subheader(title)


def refresh_data():

    loaders = [
        load_credit_risk_scores,
        load_fraud_signals,
        load_liquidity_positions,
        load_enriched_transactions,
        load_aml_filings,
        load_audit_findings,
        load_customers,
        load_kpi_summary,
    ]

    cleared = 0

    for loader in loaders:

        try:

            loader.clear()

            cleared += 1

        except Exception:

            pass

    st.success(
        "Data cache cleared. Reload the application to fetch fresh data."
    )


# ============================================================
# SIDEBAR
# ============================================================

with st.sidebar:

    st.title(
        ":shield: Core Nexus"
    )

    st.caption(
        "Intelligence That Protects Every Decision."
    )

    st.divider()


    nav_options = {

        ":bar_chart: Executive Dashboard":
            "Executive Dashboard",

        ":credit_card: Credit Risk":
            "Credit Risk",

        ":rotating_light: Fraud Detection":
            "Fraud Detection",

        ":droplet: Liquidity":
            "Liquidity",

        ":page_facing_up: Regulatory & AML":
            "Regulatory & AML",

        ":mag: Audit Findings":
            "Audit Findings",

        ":robot_face: AI Assistant":
            "AI Assistant",
    }


    if "selected_page" not in st.session_state:

        st.session_state.selected_page = (
            "Executive Dashboard"
        )


    for label, page_name in nav_options.items():

        is_active = (
            st.session_state.selected_page
            == page_name
        )

        btn_type = (
            "primary"
            if is_active
            else "secondary"
        )

        if st.button(
            label,
            key=f"nav_{page_name}",
            use_container_width=True,
            type=btn_type,
        ):

            st.session_state.selected_page = (
                page_name
            )


    page = st.session_state.selected_page

    st.divider()


    if st.button(
        ":arrows_counterclockwise: Refresh Data",
        use_container_width=True,
    ):

        refresh_data()


# ============================================================
# EXECUTIVE DASHBOARD
# ============================================================

if page == "Executive Dashboard":

    st.header(
        "Executive Risk & Compliance Dashboard"
    )

    st.caption(
        "Enterprise banking risk, compliance, fraud, "
        "liquidity and audit overview"
    )

    st.divider()


    # ========================================================
    # KPI SUMMARY
    # ========================================================

    with st.spinner("Loading KPIs..."):

        try:

            kpis = load_kpi_summary()

        except Exception as e:

            st.error(
                "Unable to load KPI summary: "
                + str(e)
            )

            kpis = pd.DataFrame()


    if kpis is not None and not kpis.empty:

        row = kpis.iloc[0]


        # ====================================================
        # KPI ROW 1
        # ====================================================

        col1, col2, col3, col4 = st.columns(
            4,
            gap="medium"
        )


        with col1:

            show_metric(
                "NPA Accounts",
                "{:,}".format(
                    safe_int(
                        row.get("NPA_COUNT")
                    )
                ),
            )


        with col2:

            show_metric(
                "Avg PD Score",
                "{:.4f}".format(
                    safe_float(
                        row.get("AVG_PD_SCORE")
                    )
                ),
            )


        with col3:

            show_metric(
                "Total Provisions",
                "₹{:.2f}B".format(
                    safe_float(
                        row.get(
                            "TOTAL_PROVISIONS"
                        )
                    ) / 1e9
                ),
            )


        with col4:

            show_metric(
                "Confirmed Frauds",
                "{:,}".format(
                    safe_int(
                        row.get(
                            "CONFIRMED_FRAUDS"
                        )
                    )
                ),
            )


        # ====================================================
        # KPI ROW 2
        # ====================================================

        col1, col2, col3, col4 = st.columns(
            4,
            gap="medium"
        )


        with col1:

            show_metric(
                "Pending Reviews",
                "{:,}".format(
                    safe_int(
                        row.get(
                            "PENDING_REVIEWS"
                        )
                    )
                ),
            )


        with col2:

            show_metric(
                "Latest LCR",
                "{:.1f}%".format(
                    safe_float(
                        row.get(
                            "LATEST_LCR"
                        )
                    )
                ),
            )


        with col3:

            show_metric(
                "Latest NSFR",
                "{:.1f}%".format(
                    safe_float(
                        row.get(
                            "LATEST_NSFR"
                        )
                    )
                ),
            )


        with col4:

            show_metric(
                "AML Filed",
                "{:,}".format(
                    safe_int(
                        row.get(
                            "AML_SUBMITTED"
                        )
                    )
                ),
            )


        # ====================================================
        # KPI ROW 3
        # ====================================================

        col1, col2, col3, col4 = st.columns(
            4,
            gap="medium"
        )


        with col1:

            show_metric(
                "Open Findings",
                "{:,}".format(
                    safe_int(
                        row.get(
                            "OPEN_FINDINGS"
                        )
                    )
                ),
            )


        with col2:

            show_metric(
                "High/Critical Findings",
                "{:,}".format(
                    safe_int(
                        row.get(
                            "HIGH_SEV_FINDINGS"
                        )
                    )
                ),
            )


        with col3:

            st.empty()


        with col4:

            st.empty()


    else:

        st.warning(
            "No KPI summary data available."
        )


    # ========================================================
    # LOAD CREDIT DATA
    # ========================================================

    try:

        credit = load_credit_risk_scores()

    except Exception as e:

        st.error(
            "Unable to load credit risk data: "
            + str(e)
        )

        credit = pd.DataFrame()


    # ========================================================
    # LOAD FRAUD DATA
    # ========================================================

    try:

        fraud = load_fraud_signals()

    except Exception as e:

        st.error(
            "Unable to load fraud data: "
            + str(e)
        )

        fraud = pd.DataFrame()


    # ========================================================
    # CREDIT RATING DISTRIBUTION
    # ========================================================

    col1, col2 = st.columns(
        2,
        gap="medium"
    )


    with col1:

        show_section(
            "Credit Rating Distribution"
        )

        if (
            credit is not None
            and not credit.empty
        ):

            rating_dist = (
                credit
                .groupby("CREDIT_RATING")
                .size()
                .reset_index(name="COUNT")
            )

            st.bar_chart(
                rating_dist.set_index(
                    "CREDIT_RATING"
                )
            )

        else:

            st.info(
                "No credit risk data available."
            )


    # ========================================================
    # FRAUD SIGNALS BY TYPE
    # ========================================================

    with col2:

        show_section(
            "Fraud Signals by Type"
        )

        if (
            fraud is not None
            and not fraud.empty
        ):

            signal_dist = (
                fraud
                .groupby("SIGNAL_TYPE")
                .size()
                .reset_index(name="COUNT")
            )

            st.bar_chart(
                signal_dist.set_index(
                    "SIGNAL_TYPE"
                )
            )

        else:

            st.info(
                "No fraud signal data available."
            )


    # ========================================================
    # LIQUIDITY
    # ========================================================

    try:

        liq = load_liquidity_positions()

    except Exception as e:

        st.error(
            "Unable to load liquidity data: "
            + str(e)
        )

        liq = pd.DataFrame()


    col1, col2 = st.columns(
        2,
        gap="medium"
    )


    with col1:

        show_section(
            "LCR & NSFR Trend"
        )

        if (
            liq is not None
            and not liq.empty
        ):

            liq_sorted = liq.sort_values(
                "POSITION_DATE"
            )

            chart_data = liq_sorted[
                [
                    "POSITION_DATE",
                    "LCR_RATIO",
                    "NSFR_RATIO",
                ]
            ].copy()

            chart_data = chart_data.set_index(
                "POSITION_DATE"
            )

            st.line_chart(
                chart_data
            )

        else:

            st.info(
                "No liquidity data available."
            )


    # ========================================================
    # FRAUD DISPOSITION
    # ========================================================

    with col2:

        show_section(
            "Fraud Signals Overview"
        )

        if (
            fraud is not None
            and not fraud.empty
        ):

            disp_dist = (
                fraud
                .groupby("DISPOSITION")
                .size()
                .reset_index(name="COUNT")
            )

            st.bar_chart(
                disp_dist.set_index(
                    "DISPOSITION"
                )
            )

        else:

            st.info(
                "No fraud data available."
            )


# ============================================================
# CREDIT RISK
# ============================================================

elif page == "Credit Risk":

    st.header(
        "Credit Risk Analysis"
    )

    st.divider()


    try:

        credit = load_credit_risk_scores()

    except Exception as e:

        st.error(
            "Unable to load credit risk data: "
            + str(e)
        )

        credit = pd.DataFrame()


    if (
        credit is not None
        and not credit.empty
    ):

        col1, col2, col3 = st.columns(3)


        with col1:

            rating_filter = st.multiselect(
                "Credit Rating",
                sorted(
                    credit[
                        "CREDIT_RATING"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        with col2:

            npa_filter = st.multiselect(
                "NPA Status",
                sorted(
                    credit[
                        "NPA_STATUS"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        with col3:

            pd_range = st.slider(
                "PD Score Range",
                0.0,
                1.0,
                (0.0, 1.0),
                0.01,
            )


        filtered = credit.copy()


        if rating_filter:

            filtered = filtered[
                filtered[
                    "CREDIT_RATING"
                ].isin(
                    rating_filter
                )
            ]


        if npa_filter:

            filtered = filtered[
                filtered[
                    "NPA_STATUS"
                ].isin(
                    npa_filter
                )
            ]


        filtered = filtered[
            (
                filtered[
                    "PD_SCORE"
                ] >= pd_range[0]
            )
            &
            (
                filtered[
                    "PD_SCORE"
                ] <= pd_range[1]
            )
        ]


        # ====================================================
        # METRICS
        # ====================================================

        col1, col2, col3, col4 = st.columns(
            4,
            gap="medium"
        )


        with col1:

            show_metric(
                "Records",
                "{:,}".format(
                    len(filtered)
                ),
            )


        with col2:

            avg_pd = (
                filtered[
                    "PD_SCORE"
                ].mean()
                if not filtered.empty
                else 0
            )

            show_metric(
                "Avg PD",
                "{:.4f}".format(
                    safe_float(avg_pd)
                ),
            )


        with col3:

            avg_lgd = (
                filtered[
                    "LGD_ESTIMATE"
                ].mean()
                if not filtered.empty
                else 0
            )

            show_metric(
                "Avg LGD",
                "{:.4f}".format(
                    safe_float(avg_lgd)
                ),
            )


        with col4:

            total_ead = (
                filtered[
                    "EAD_AMOUNT"
                ].sum()
                if not filtered.empty
                else 0
            )

            show_metric(
                "Total EAD",
                "₹{:.2f}B".format(
                    safe_float(
                        total_ead
                    ) / 1e9
                ),
            )


        # ====================================================
        # CHARTS
        # ====================================================

        col1, col2 = st.columns(
            2,
            gap="medium"
        )


        with col1:

            show_section(
                "NPA Status Breakdown"
            )

            npa_dist = (
                filtered
                .groupby("NPA_STATUS")
                .size()
                .reset_index(name="COUNT")
            )

            if not npa_dist.empty:

                st.bar_chart(
                    npa_dist.set_index(
                        "NPA_STATUS"
                    )
                )

            else:

                st.info(
                    "No data matches the selected filters."
                )


        with col2:

            show_section(
                "PD Score by Rating"
            )

            pd_by_rating = (
                filtered
                .groupby("CREDIT_RATING")[
                    "PD_SCORE"
                ]
                .mean()
                .reset_index()
            )

            if not pd_by_rating.empty:

                st.bar_chart(
                    pd_by_rating.set_index(
                        "CREDIT_RATING"
                    )
                )

            else:

                st.info(
                    "No data matches the selected filters."
                )


        show_section(
            "Detailed Credit Risk Scores"
        )

        show_table(
            filtered
        )


    else:

        st.warning(
            "No credit risk data available."
        )


# ============================================================
# FRAUD DETECTION
# ============================================================

elif page == "Fraud Detection":

    st.header(
        "Fraud Detection & Signals"
    )

    st.divider()


    try:

        fraud = load_fraud_signals()

    except Exception as e:

        st.error(
            "Unable to load fraud data: "
            + str(e)
        )

        fraud = pd.DataFrame()


    if (
        fraud is not None
        and not fraud.empty
    ):

        col1, col2, col3 = st.columns(3)


        with col1:

            type_filter = st.multiselect(
                "Signal Type",
                sorted(
                    fraud[
                        "SIGNAL_TYPE"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        with col2:

            disp_filter = st.multiselect(
                "Disposition",
                sorted(
                    fraud[
                        "DISPOSITION"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        with col3:

            conf_range = st.slider(
                "Confidence Score",
                0.0,
                1.0,
                (0.0, 1.0),
                0.01,
            )


        filtered = fraud.copy()


        if type_filter:

            filtered = filtered[
                filtered[
                    "SIGNAL_TYPE"
                ].isin(
                    type_filter
                )
            ]


        if disp_filter:

            filtered = filtered[
                filtered[
                    "DISPOSITION"
                ].isin(
                    disp_filter
                )
            ]


        filtered = filtered[
            (
                filtered[
                    "CONFIDENCE_SCORE"
                ] >= conf_range[0]
            )
            &
            (
                filtered[
                    "CONFIDENCE_SCORE"
                ] <= conf_range[1]
            )
        ]


        # ====================================================
        # METRICS
        # ====================================================

        col1, col2, col3, col4 = st.columns(
            4,
            gap="medium"
        )


        with col1:

            show_metric(
                "Total Signals",
                "{:,}".format(
                    len(filtered)
                ),
            )


        with col2:

            avg_confidence = (
                filtered[
                    "CONFIDENCE_SCORE"
                ].mean()
                if not filtered.empty
                else 0
            )

            show_metric(
                "Avg Confidence",
                "{:.3f}".format(
                    safe_float(
                        avg_confidence
                    )
                ),
            )


        with col3:

            reviewed_pct = 0

            if len(filtered) > 0:

                reviewed_pct = (
                    safe_float(
                        filtered[
                            "ANALYST_REVIEWED"
                        ].sum()
                    )
                    / len(filtered)
                    * 100
                )

            show_metric(
                "Reviewed %",
                "{:.1f}%".format(
                    reviewed_pct
                ),
            )


        with col4:

            confirmed = len(
                filtered[
                    filtered[
                        "DISPOSITION"
                    ]
                    == "CONFIRMED_FRAUD"
                ]
            )

            show_metric(
                "Confirmed Fraud",
                "{:,}".format(
                    confirmed
                ),
            )


        # ====================================================
        # CHARTS
        # ====================================================

        col1, col2 = st.columns(
            2,
            gap="medium"
        )


        with col1:

            show_section(
                "Disposition Breakdown"
            )

            disp_dist = (
                filtered
                .groupby("DISPOSITION")
                .size()
                .reset_index(name="COUNT")
            )

            if not disp_dist.empty:

                st.bar_chart(
                    disp_dist.set_index(
                        "DISPOSITION"
                    )
                )

            else:

                st.info(
                    "No data matches the selected filters."
                )


        with col2:

            show_section(
                "Signals by Rule Triggered"
            )

            rule_dist = (
                filtered
                .groupby("RULE_TRIGGERED")
                .size()
                .reset_index(name="COUNT")
                .sort_values(
                    "COUNT",
                    ascending=False
                )
                .head(10)
            )

            if not rule_dist.empty:

                st.bar_chart(
                    rule_dist.set_index(
                        "RULE_TRIGGERED"
                    )
                )

            else:

                st.info(
                    "No data matches the selected filters."
                )


        show_section(
            "Fraud Signal Details"
        )

        show_table(
            filtered
        )


    else:

        st.warning(
            "No fraud signal data available."
        )


# ============================================================
# LIQUIDITY
# ============================================================

elif page == "Liquidity":

    st.header(
        "Liquidity Coverage & NSFR"
    )

    st.divider()


    try:

        liq = load_liquidity_positions()

    except Exception as e:

        st.error(
            "Unable to load liquidity data: "
            + str(e)
        )

        liq = pd.DataFrame()


    if (
        liq is not None
        and not liq.empty
    ):

        liq = liq.sort_values(
            "POSITION_DATE",
            ascending=False
        )

        latest = liq.iloc[0]


        # ====================================================
        # LIQUIDITY METRICS
        # ====================================================

        col1, col2, col3, col4 = st.columns(
            4,
            gap="medium"
        )


        with col1:

            show_metric(
                "Latest LCR",
                "{:.2f}%".format(
                    safe_float(
                        latest.get(
                            "LCR_RATIO"
                        )
                    )
                ),
            )


        with col2:

            show_metric(
                "Latest NSFR",
                "{:.2f}%".format(
                    safe_float(
                        latest.get(
                            "NSFR_RATIO"
                        )
                    )
                ),
            )


        with col3:

            show_metric(
                "Stress LCR",
                "{:.2f}%".format(
                    safe_float(
                        latest.get(
                            "STRESS_LCR"
                        )
                    )
                ),
            )


        with col4:

            show_metric(
                "Total HQLA",
                "₹{:.1f}B".format(
                    safe_float(
                        latest.get(
                            "TOTAL_HQLA"
                        )
                    ) / 1e9
                ),
            )


        breach_count = 0


        if "BREACH_FLAG" in liq.columns:

            try:

                breach_count = int(
                    liq[
                        "BREACH_FLAG"
                    ]
                    .fillna(0)
                    .sum()
                )

            except Exception:

                breach_count = 0


        if breach_count > 0:

            st.warning(
                str(breach_count)
                + " breach day(s) detected in the period."
            )

        else:

            st.success(
                "No liquidity breach days detected."
            )


        liq_sorted = liq.sort_values(
            "POSITION_DATE"
        )


        show_section(
            "LCR, NSFR & Stress LCR Trends"
        )


        trend_cols = [
            "POSITION_DATE",
            "LCR_RATIO",
            "NSFR_RATIO",
            "STRESS_LCR",
        ]


        trend_cols = [
            x
            for x in trend_cols
            if x in liq_sorted.columns
        ]


        if len(trend_cols) > 1:

            trend_data = liq_sorted[
                trend_cols
            ].set_index(
                "POSITION_DATE"
            )

            st.line_chart(
                trend_data
            )


        col1, col2 = st.columns(
            2,
            gap="medium"
        )


        with col1:

            show_section(
                "HQLA Composition - Latest"
            )

            hqla_data = pd.DataFrame(
                {
                    "Category": [
                        "Level 1",
                        "Level 2A",
                        "Level 2B",
                    ],

                    "Amount_B": [
                        safe_float(
                            latest.get(
                                "HQLA_LEVEL1"
                            )
                        ) / 1e9,

                        safe_float(
                            latest.get(
                                "HQLA_LEVEL2A"
                            )
                        ) / 1e9,

                        safe_float(
                            latest.get(
                                "HQLA_LEVEL2B"
                            )
                        ) / 1e9,
                    ],
                }
            )

            st.bar_chart(
                hqla_data.set_index(
                    "Category"
                )
            )


        with col2:

            show_section(
                "Net Cash Outflow - 30D"
            )

            if (
                "NET_CASH_OUTFLOW_30D"
                in liq_sorted.columns
            ):

                cash_data = liq_sorted[
                    [
                        "POSITION_DATE",
                        "NET_CASH_OUTFLOW_30D",
                    ]
                ].set_index(
                    "POSITION_DATE"
                )

                st.line_chart(
                    cash_data
                )


        show_section(
            "Liquidity Position History"
        )

        show_table(
            liq
        )


    else:

        st.warning(
            "No liquidity data available."
        )


# ============================================================
# REGULATORY & AML
# ============================================================

elif page == "Regulatory & AML":

    st.header(
        "Regulatory Filings & AML"
    )

    st.divider()


    try:

        aml = load_aml_filings()

    except Exception as e:

        st.error(
            "Unable to load AML data: "
            + str(e)
        )

        aml = pd.DataFrame()


    if (
        aml is not None
        and not aml.empty
    ):

        col1, col2, col3 = st.columns(3)


        with col1:

            type_filter = st.multiselect(
                "Filing Type",
                sorted(
                    aml[
                        "FILING_TYPE"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        with col2:

            status_filter = st.multiselect(
                "Status",
                sorted(
                    aml[
                        "STATUS"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        with col3:

            priority_filter = st.multiselect(
                "Priority",
                sorted(
                    aml[
                        "PRIORITY"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        filtered = aml.copy()


        if type_filter:

            filtered = filtered[
                filtered[
                    "FILING_TYPE"
                ].isin(
                    type_filter
                )
            ]


        if status_filter:

            filtered = filtered[
                filtered[
                    "STATUS"
                ].isin(
                    status_filter
                )
            ]


        if priority_filter:

            filtered = filtered[
                filtered[
                    "PRIORITY"
                ].isin(
                    priority_filter
                )
            ]


        # ====================================================
        # METRICS
        # ====================================================

        col1, col2, col3, col4 = st.columns(
            4,
            gap="medium"
        )


        with col1:

            show_metric(
                "Total Filings",
                "{:,}".format(
                    len(filtered)
                ),
            )


        with col2:

            total_amount = (
                filtered[
                    "TOTAL_AMOUNT_INVOLVED"
                ].sum()
                if not filtered.empty
                else 0
            )

            show_metric(
                "Total Amount",
                "₹{:.1f}M".format(
                    safe_float(
                        total_amount
                    ) / 1e6
                ),
            )


        with col3:

            submitted = len(
                filtered[
                    filtered[
                        "STATUS"
                    ]
                    == "SUBMITTED"
                ]
            )

            show_metric(
                "Submitted",
                "{:,}".format(
                    submitted
                ),
            )


        with col4:

            high_p = len(
                filtered[
                    filtered[
                        "PRIORITY"
                    ]
                    == "HIGH"
                ]
            )

            show_metric(
                "High Priority",
                "{:,}".format(
                    high_p
                ),
            )


        # ====================================================
        # CHARTS
        # ====================================================

        col1, col2 = st.columns(
            2,
            gap="medium"
        )


        with col1:

            show_section(
                "Filings by Type"
            )

            type_dist = (
                filtered
                .groupby("FILING_TYPE")
                .size()
                .reset_index(name="COUNT")
            )

            if not type_dist.empty:

                st.bar_chart(
                    type_dist.set_index(
                        "FILING_TYPE"
                    )
                )

            else:

                st.info(
                    "No data matches the selected filters."
                )


        with col2:

            show_section(
                "Filings by Status"
            )

            status_dist = (
                filtered
                .groupby("STATUS")
                .size()
                .reset_index(name="COUNT")
            )

            if not status_dist.empty:

                st.bar_chart(
                    status_dist.set_index(
                        "STATUS"
                    )
                )

            else:

                st.info(
                    "No data matches the selected filters."
                )


        show_section(
            "AML Filing Details"
        )


        display_cols = [
            "FILING_ID",
            "FILING_TYPE",
            "FILING_DATE",
            "REPORTING_ENTITY",
            "TOTAL_AMOUNT_INVOLVED",
            "STATUS",
            "PRIORITY",
            "NARRATIVE",
        ]


        available_cols = [
            col
            for col in display_cols
            if col in filtered.columns
        ]


        show_table(
            filtered[
                available_cols
            ]
        )


    else:

        st.warning(
            "No AML filing data available."
        )


# ============================================================
# AUDIT FINDINGS
# ============================================================

elif page == "Audit Findings":

    st.header(
        "Audit Findings & Remediation"
    )

    st.divider()


    try:

        findings = load_audit_findings()

    except Exception as e:

        st.error(
            "Unable to load audit findings: "
            + str(e)
        )

        findings = pd.DataFrame()


    if (
        findings is not None
        and not findings.empty
    ):

        col1, col2, col3 = st.columns(3)


        with col1:

            cat_filter = st.multiselect(
                "Category",
                sorted(
                    findings[
                        "CATEGORY"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        with col2:

            sev_filter = st.multiselect(
                "Severity",
                sorted(
                    findings[
                        "SEVERITY"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        with col3:

            rem_filter = st.multiselect(
                "Remediation Status",
                sorted(
                    findings[
                        "REMEDIATION_STATUS"
                    ]
                    .dropna()
                    .unique()
                    .tolist()
                ),
            )


        filtered = findings.copy()


        if cat_filter:

            filtered = filtered[
                filtered[
                    "CATEGORY"
                ].isin(
                    cat_filter
                )
            ]


        if sev_filter:

            filtered = filtered[
                filtered[
                    "SEVERITY"
                ].isin(
                    sev_filter
                )
            ]


        if rem_filter:

            filtered = filtered[
                filtered[
                    "REMEDIATION_STATUS"
                ].isin(
                    rem_filter
                )
            ]


        # ====================================================
        # METRICS
        # ====================================================

        col1, col2, col3, col4 = st.columns(
            4,
            gap="medium"
        )


        with col1:

            show_metric(
                "Total Findings",
                "{:,}".format(
                    len(filtered)
                ),
            )


        with col2:

            high_crit = len(
                filtered[
                    filtered[
                        "SEVERITY"
                    ].isin(
                        [
                            "HIGH",
                            "CRITICAL",
                        ]
                    )
                ]
            )

            show_metric(
                "High/Critical",
                "{:,}".format(
                    high_crit
                ),
            )


        with col3:

            open_f = len(
                filtered[
                    filtered[
                        "REMEDIATION_STATUS"
                    ]
                    == "IN_PROGRESS"
                ]
            )

            show_metric(
                "In Progress",
                "{:,}".format(
                    open_f
                ),
            )


        with col4:

            overdue = 0


            if (
                not filtered.empty
                and "DUE_DATE"
                in filtered.columns
            ):

                due_dates = pd.to_datetime(
                    filtered[
                        "DUE_DATE"
                    ],
                    errors="coerce",
                )

                today = pd.Timestamp.now()

                overdue = int(
                    (
                        due_dates < today
                    )
                    .fillna(False)
                    .sum()
                )


            show_metric(
                "Overdue",
                "{:,}".format(
                    overdue
                ),
            )


        # ====================================================
        # CHARTS
        # ====================================================

        col1, col2 = st.columns(
            2,
            gap="medium"
        )


        with col1:

            show_section(
                "Findings by Category"
            )

            cat_dist = (
                filtered
                .groupby("CATEGORY")
                .size()
                .reset_index(name="COUNT")
            )

            if not cat_dist.empty:

                st.bar_chart(
                    cat_dist.set_index(
                        "CATEGORY"
                    )
                )

            else:

                st.info(
                    "No data matches the selected filters."
                )


        with col2:

            show_section(
                "Findings by Severity"
            )

            sev_dist = (
                filtered
                .groupby("SEVERITY")
                .size()
                .reset_index(name="COUNT")
            )

            if not sev_dist.empty:

                st.bar_chart(
                    sev_dist.set_index(
                        "SEVERITY"
                    )
                )

            else:

                st.info(
                    "No data matches the selected filters."
                )


        # ====================================================
        # DETAILS
        # ====================================================

        show_section(
            "Audit Finding Details"
        )

        show_table(
            filtered
        )


        # ====================================================
        # FINDING DETAIL VIEW
        # ====================================================

        if not filtered.empty:

            show_section(
                "Finding Detail View"
            )


            if "FINDING_ID" in filtered.columns:

                selected_finding = st.selectbox(
                    "Select Finding",
                    filtered[
                        "FINDING_ID"
                    ].tolist(),
                )


                if selected_finding:

                    selected_rows = filtered[
                        filtered[
                            "FINDING_ID"
                        ]
                        == selected_finding
                    ]


                    if not selected_rows.empty:

                        f = selected_rows.iloc[0]


                        if "TITLE" in f:

                            st.subheader(
                                str(
                                    f["TITLE"]
                                )
                            )


                        if (
                            "SEVERITY" in f
                            and
                            "CATEGORY" in f
                            and
                            "REMEDIATION_STATUS"
                            in f
                        ):

                            st.write(
                                "Severity: "
                                + str(
                                    f["SEVERITY"]
                                )
                                + " | Category: "
                                + str(
                                    f["CATEGORY"]
                                )
                                + " | Status: "
                                + str(
                                    f[
                                        "REMEDIATION_STATUS"
                                    ]
                                )
                            )


                        if (
                            "REGULATION_REFERENCE"
                            in f
                        ):

                            st.write(
                                "Regulation: "
                                + str(
                                    f[
                                        "REGULATION_REFERENCE"
                                    ]
                                )
                            )


                        if (
                            "ASSIGNED_TO"
                            in f
                        ):

                            st.write(
                                "Assigned to: "
                                + str(
                                    f[
                                        "ASSIGNED_TO"
                                    ]
                                )
                            )


                        if (
                            "DUE_DATE"
                            in f
                        ):

                            st.write(
                                "Due: "
                                + str(
                                    f[
                                        "DUE_DATE"
                                    ]
                                )
                            )


                        st.divider()


                        if (
                            "DESCRIPTION"
                            in f
                        ):

                            st.write(
                                f[
                                    "DESCRIPTION"
                                ]
                            )


    else:

        st.warning(
            "No audit findings available."
        )


# ============================================================
# AI ASSISTANT
# ============================================================

elif page == "AI Assistant":

    st.title(
        "AI Assistant"
    )


    st.markdown(
        "AI-powered assistant connected to your "
        "Snowflake risk and compliance data"
    )


    st.divider()


    try:

        render_chatbot(
            session
        )

    except Exception as e:

        st.error(
            "Unable to load AI Assistant: "
            + str(e)
        )