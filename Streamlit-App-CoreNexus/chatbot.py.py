# Banking Risk & Compliance AI Chatbot with Cortex Agent (search + analyst tools)
# Co-authored with CoCo
# chatbot.py
# Banking Risk & Compliance AI Assistant


import json
import re

import streamlit as st
from snowflake.snowpark.functions import lit


# ============================================================
# SCHEMA CONTEXT
# ============================================================

SCHEMA_CONTEXT = """
You are a banking risk and compliance data analyst.

You have access to these Snowflake tables.

TABLE 1:
BANKING_RISK_COMPLIANCE.CURATED.CREDIT_RISK_SCORES

Columns:
SCORE_ID
ACCOUNT_ID
CUSTOMER_ID
ASSESSMENT_DATE
PD_SCORE
LGD_ESTIMATE
EAD_AMOUNT
RISK_WEIGHT
CREDIT_RATING
DAYS_PAST_DUE
NPA_STATUS
PROVISION_AMOUNT


TABLE 2:
BANKING_RISK_COMPLIANCE.CURATED.FRAUD_SIGNALS

Columns:
SIGNAL_ID
TRANSACTION_ID
SIGNAL_TYPE
CONFIDENCE_SCORE
RULE_TRIGGERED
DETECTION_TIMESTAMP
ANALYST_REVIEWED
DISPOSITION


TABLE 3:
BANKING_RISK_COMPLIANCE.CURATED.LIQUIDITY_POSITIONS

Columns:
POSITION_DATE
HQLA_LEVEL1
HQLA_LEVEL2A
HQLA_LEVEL2B
TOTAL_HQLA
NET_CASH_OUTFLOW_30D
LCR_RATIO
NSFR_RATIO
STRESS_LCR
BREACH_FLAG


TABLE 4:
BANKING_RISK_COMPLIANCE.REGULATORY.AML_FILINGS

Columns:
FILING_ID
FILING_TYPE
CUSTOMER_ID
ACCOUNT_ID
FILING_DATE
REPORTING_ENTITY
SUSPICIOUS_ACTIVITY_START
SUSPICIOUS_ACTIVITY_END
TOTAL_AMOUNT_INVOLVED
NARRATIVE
STATUS
FIU_REFERENCE
PRIORITY


TABLE 5:
BANKING_RISK_COMPLIANCE.REGULATORY.AUDIT_FINDINGS

Columns:
FINDING_ID
FINDING_DATE
CATEGORY
SEVERITY
TITLE
DESCRIPTION
EVIDENCE_REFERENCES
REMEDIATION_STATUS
ASSIGNED_TO
DUE_DATE
REGULATION_REFERENCE


SQL RULES:

- Return ONLY valid Snowflake SQL.
- Do NOT return markdown.
- Do NOT return ```sql.
- Do NOT include explanations.
- Use only the tables and columns listed above.
- Fully qualify table names.
- Generate SELECT queries only.
- Never modify data.
- Never use INSERT.
- Never use UPDATE.
- Never use DELETE.
- Never use DROP.
- Never use ALTER.
- Never use CREATE.
- Never use MERGE.
"""


# ============================================================
# HELPER: Run SQL via Snowpark session
# ============================================================

def run_query(session, sql, params=None):
    """
    Execute SQL via Snowpark session and return a pandas DataFrame.
    Uses parameterized queries when params are provided.
    """
    if params:
        result = session.sql(sql, params=params)
    else:
        result = session.sql(sql)

    return result.to_pandas()


# ============================================================
# QUESTION CLASSIFICATION
# ============================================================

def is_data_question(question):

    data_keywords = [
        "how many",
        "count",
        "total",
        "average",
        "avg",
        "sum",
        "breakdown",
        "trend",
        "distribution",
        "top",
        "highest",
        "lowest",
        "ratio",
        "score",
        "amount",
        "number of",
        "list all",
        "show me",
        "what is the",
        "what are the",
        "npa",
        "lcr",
        "nsfr",
        "pd score",
        "fraud signal",
        "flagged",
        "filing",
        "finding",
        "audit finding",
        "credit rating",
        "days past due",
        "provision",
        "liquidity",
        "fraud",
        "aml filing",
        "severity",
        "remediation status",
        "risk tier",
        "risk category",
    ]

    q_lower = question.lower()

    return any(
        keyword in q_lower
        for keyword in data_keywords
    )


# ============================================================
# SQL CLEANING
# ============================================================

def clean_generated_sql(raw_sql):

    if raw_sql is None:
        return None

    sql = str(raw_sql).strip()

    if not sql:
        return None

    if "```" in sql:

        parts = sql.split("```")

        if len(parts) >= 2:
            sql = parts[1].strip()

            if sql.lower().startswith("sql"):
                sql = sql[3:].strip()

    sql = sql.replace("```sql", "")
    sql = sql.replace("```SQL", "")
    sql = sql.replace("```", "")

    if sql.lower().startswith("sql:"):
        sql = sql[4:].strip()

    sql = sql.rstrip(";").strip()

    return sql if sql else None


# ============================================================
# SQL VALIDATION
# ============================================================

def validate_read_only_sql(sql):

    if not sql:
        return False

    normalized = sql.strip().upper()

    if not (
        normalized.startswith("SELECT ")
        or normalized.startswith("SELECT\n")
        or normalized.startswith("WITH ")
        or normalized.startswith("WITH\n")
    ):
        return False

    blocked = [
        "INSERT ",
        "UPDATE ",
        "DELETE ",
        "MERGE ",
        "DROP ",
        "ALTER ",
        "TRUNCATE ",
        "CREATE ",
        "GRANT ",
        "REVOKE ",
        "CALL ",
        "EXECUTE ",
    ]

    for keyword in blocked:

        if keyword in normalized:
            return False

    return True


# ============================================================
# REMOVE RAW HTML FROM AI RESPONSE
# ============================================================

def clean_assistant_text(text):

    if text is None:
        return ""

    text = str(text)

    text = re.sub(
        r"<script.*?>.*?</script>",
        "",
        text,
        flags=re.IGNORECASE | re.DOTALL
    )

    text = re.sub(
        r"<style.*?>.*?</style>",
        "",
        text,
        flags=re.IGNORECASE | re.DOTALL
    )

    text = re.sub(
        r"<[^>]+>",
        "",
        text
    )

    replacements = {
        "&nbsp;": " ",
        "&amp;": "&",
        "&lt;": "<",
        "&gt;": ">",
        "&quot;": '"',
        "&#39;": "'",
    }

    for old, new in replacements.items():
        text = text.replace(old, new)

    return text.strip()


# ============================================================
# FORMAT DATA RESULT
# ============================================================

def format_data_answer(data_result):

    if data_result is None:
        return "I couldn't find any matching data."

    try:
        if data_result.empty:
            return "I couldn't find any matching records."

    except Exception:
        pass

    try:
        row_count = len(data_result)
    except Exception:
        row_count = 0

    try:

        if len(data_result.columns) == 1 and row_count == 1:

            column_name = data_result.columns[0]
            value = data_result.iloc[0][column_name]

            return (
                f"**{column_name.replace('_', ' ').title()}:** "
                f"{value}"
            )

    except Exception:
        pass

    if row_count <= 10:

        return (
            f"I found **{row_count} matching record(s)**. "
            "The results are shown below."
        )

    return (
        f"I found **{row_count} matching record(s)**. "
        "The most relevant results are shown below."
    )


# ============================================================
# DIRECT DATA ANALYST
# ============================================================

def call_analyst_direct(session, user_question):

    try:

        prompt = (
            f"{SCHEMA_CONTEXT}\n\n"
            f"User question:\n"
            f"{user_question}\n\n"
            f"SQL:"
        )

        generation_result = run_query(
            session,
            """
            SELECT SNOWFLAKE.CORTEX.COMPLETE(
                'claude-sonnet-4-6',
                ?
            ) AS RESPONSE
            """,
            params=[prompt]
        )

    except Exception as e:

        return {
            "text": (
                "I couldn't generate the requested data query. "
                "Please try rephrasing the question."
            ),
            "sql": None,
            "data": None,
            "citations": []
        }

    try:

        if (
            generation_result is None
            or generation_result.empty
        ):

            return {
                "text": (
                    "I couldn't generate a data query "
                    "for that question."
                ),
                "sql": None,
                "data": None,
                "citations": []
            }

        raw_sql = generation_result.iloc[0]["RESPONSE"]

    except Exception:

        return {
            "text": (
                "I couldn't read the generated data request."
            ),
            "sql": None,
            "data": None,
            "citations": []
        }

    generated_sql = clean_generated_sql(raw_sql)

    if not generated_sql:

        return {
            "text": (
                "I couldn't generate a valid data request."
            ),
            "sql": None,
            "data": None,
            "citations": []
        }

    if not validate_read_only_sql(generated_sql):

        return {
            "text": (
                "I couldn't safely execute that request. "
                "Please try a different question."
            ),
            "sql": None,
            "data": None,
            "citations": []
        }

    try:

        data_result = run_query(
            session,
            generated_sql
        )

    except Exception as e:

        return {
            "text": (
                "I couldn't retrieve the requested data. "
                "Please try rephrasing your question."
            ),
            "sql": None,
            "data": None,
            "citations": []
        }

    try:

        if (
            data_result is None
            or data_result.empty
        ):

            return {
                "text": (
                    "I couldn't find any matching records."
                ),
                "sql": None,
                "data": None,
                "citations": []
            }

    except Exception:

        return {
            "text": (
                "The query completed, but no usable "
                "results were returned."
            ),
            "sql": None,
            "data": None,
            "citations": []
        }

    answer = format_data_answer(
        data_result
    )

    return {
        "text": answer,
        "sql": None,
        "data": data_result,
        "citations": []
    }


# ============================================================
# CORTEX SEARCH AGENT
# ============================================================

def call_search_agent(
    session,
    user_question,
    conversation_history
):

    messages = []

    for msg in conversation_history:

        if not msg.get("content"):
            continue

        if msg.get("role") not in [
            "user",
            "assistant"
        ]:
            continue

        messages.append(
            {
                "role": msg["role"],
                "content": [
                    {
                        "type": "text",
                        "text": msg["content"]
                    }
                ]
            }
        )

    messages.append(
        {
            "role": "user",
            "content": [
                {
                    "type": "text",
                    "text": user_question
                }
            ]
        }
    )

    request_body = {

        "messages": messages,

        "models": {
            "orchestration": "claude-sonnet-4-6"
        },

        "instructions": {
            "orchestration": (
                "You are a banking risk and compliance "
                "assistant. Answer the user's question clearly "
                "and professionally. "
                "\n\n"
                "Use the available search tools when the "
                "question relates to regulations, policies, "
                "AML, suspicious activity, or audit findings. "
                "\n\n"
                "Use the risk_compliance_analytics tool when "
                "the question involves data lookups, metrics, "
                "counts, totals, trends, or analytics about "
                "credit risk, fraud signals, liquidity, "
                "AML filings, or audit findings. "
                "\n\n"
                "Do not expose internal SQL, tool calls, "
                "JSON, HTML, or implementation details. "
                "\n\n"
                "Return a normal human-readable answer in "
                "Markdown."
            )
        },

        "tools": [

            {
                "tool_spec": {
                    "type": "cortex_search",
                    "name": "policy_search",
                    "description": (
                        "Searches regulatory policy documents "
                        "including Basel III, PMLA, RBI KYC "
                        "Master Direction, and other "
                        "compliance policies."
                    )
                }
            },

            {
                "tool_spec": {
                    "type": "cortex_search",
                    "name": "aml_filings_search",
                    "description": (
                        "Searches AML/STR filing narratives "
                        "for suspicious activity patterns "
                        "and regulatory filing details."
                    )
                }
            },

            {
                "tool_spec": {
                    "type": "cortex_search",
                    "name": "audit_findings_search",
                    "description": (
                        "Searches audit finding descriptions "
                        "for compliance gaps, remediation "
                        "status, and regulatory issues."
                    )
                }
            },

            {
                "tool_spec": {
                    "type": "cortex_analyst",
                    "name": "risk_compliance_analytics",
                    "description": (
                        "Answers data and analytics questions "
                        "about banking risk and compliance "
                        "metrics including credit risk scores, "
                        "fraud signals, liquidity positions, "
                        "AML filings, and audit findings."
                    )
                }
            }
        ],

        "tool_resources": {

            "policy_search": {
                "search_service":
                    "BANKING_RISK_COMPLIANCE.REGULATORY."
                    "POLICY_SEARCH_SERVICE"
            },

            "aml_filings_search": {
                "search_service":
                    "BANKING_RISK_COMPLIANCE.REGULATORY."
                    "AML_FILINGS_SEARCH_SERVICE"
            },

            "audit_findings_search": {
                "search_service":
                    "BANKING_RISK_COMPLIANCE.REGULATORY."
                    "AUDIT_FINDINGS_SEARCH_SERVICE"
            },

            "risk_compliance_analytics": {
                "semantic_view":
                    "BANKING_RISK_COMPLIANCE.REGULATORY."
                    "RISK_COMPLIANCE_ANALYTICS"
            }
        }
    }

    try:

        result = run_query(
            session,
            """
            SELECT SNOWFLAKE.CORTEX.AGENT_RUN(?) AS RESPONSE
            """,
            params=[json.dumps(request_body)]
        )

    except Exception:

        return {
            "text": (
                "I couldn't connect to the compliance "
                "knowledge assistant. Please try again."
            ),
            "citations": [],
            "sql": None,
            "data": None
        }

    return parse_agent_response(
        result
    )


# ============================================================
# PARSE AGENT RESPONSE
# ============================================================

def parse_agent_response(result):

    if (
        result is None
        or result.empty
    ):

        return {
            "text": (
                "I wasn't able to get a response. "
                "Please try again."
            ),
            "citations": [],
            "sql": None,
            "data": None
        }

    try:

        raw = result.iloc[0]["RESPONSE"]

        if isinstance(raw, str):

            response_data = json.loads(
                raw
            )

        else:

            response_data = raw

    except Exception:

        return {
            "text": (
                "I received an unexpected response "
                "from the AI assistant."
            ),
            "citations": [],
            "sql": None,
            "data": None
        }

    if not isinstance(
        response_data,
        dict
    ):

        return {
            "text": clean_assistant_text(
                str(response_data)
            ),
            "citations": [],
            "sql": None,
            "data": None
        }

    if (
        "code" in response_data
        and "message" in response_data
        and "content" not in response_data
    ):

        return {
            "text": (
                "The compliance assistant returned an error. "
                "Please try again."
            ),
            "citations": [],
            "sql": None,
            "data": None
        }

    text_parts = []
    citations = []

    content_blocks = response_data.get(
        "content",
        []
    )

    if (
        not content_blocks
        and "message" in response_data
    ):

        message = response_data["message"]

        if isinstance(
            message,
            dict
        ):

            content_blocks = message.get(
                "content",
                []
            )

        elif isinstance(
            message,
            str
        ):

            text_parts.append(
                message
            )

    for block in content_blocks:

        if not isinstance(
            block,
            dict
        ):
            continue

        block_type = block.get(
            "type",
            ""
        )

        if block_type == "text":

            text = block.get(
                "text",
                ""
            )

            if text:

                text_parts.append(
                    clean_assistant_text(
                        text
                    )
                )

        elif block_type == "tool_result":

            tool_result = block.get(
                "tool_result",
                {}
            )

            if not isinstance(
                tool_result,
                dict
            ):
                continue

            tool_content = tool_result.get(
                "content",
                []
            )

            if not isinstance(
                tool_content,
                list
            ):

                tool_content = [
                    tool_content
                ]

            for item in tool_content:

                if not isinstance(
                    item,
                    dict
                ):
                    continue

                if item.get(
                    "type"
                ) != "json":
                    continue

                json_data = item.get(
                    "json",
                    {}
                )

                if not isinstance(
                    json_data,
                    dict
                ):
                    continue

                search_results = json_data.get(
                    "search_results",
                    []
                )

                for search_result in search_results:

                    if not isinstance(
                        search_result,
                        dict
                    ):
                        continue

                    snippet = search_result.get(
                        "text",
                        ""
                    )

                    if snippet:

                        cleaned = clean_assistant_text(
                            snippet
                        )

                        if cleaned:
                            citations.append(
                                cleaned[:300]
                            )

    cleaned_parts = []

    for part in text_parts:

        part = clean_assistant_text(
            part
        )

        if not part:
            continue

        if part not in cleaned_parts:

            cleaned_parts.append(
                part
            )

    final_text = "\n\n".join(
        cleaned_parts
    )

    if not final_text:

        final_text = (
            "I couldn't generate a response "
            "for that question."
        )

    return {
        "text": final_text,
        "citations": citations,
        "sql": None,
        "data": None
    }


# ============================================================
# PROCESS USER QUESTION
# ============================================================

def process_user_question(
    session,
    prompt,
    conversation_history=None
):

    if conversation_history is None:
        conversation_history = []

    prompt = str(
        prompt
    ).strip()

    if not prompt:

        return {
            "text": "Please enter a question.",
            "sql": None,
            "data": None,
            "citations": []
        }

    if is_data_question(
        prompt
    ):

        return call_analyst_direct(
            session,
            prompt
        )

    return call_search_agent(
        session,
        prompt,
        conversation_history
    )


# ============================================================
# RENDER ASSISTANT RESPONSE
# ============================================================

def render_assistant_response(
    response
):

    if response is None:
        return

    text = response.get(
        "text",
        "No response generated."
    )

    text = clean_assistant_text(
        text
    )

    if text:

        st.markdown(
            text
        )

    data = response.get(
        "data"
    )

    if data is not None:

        try:

            display_data = data.head(
                20
            ).copy()

            st.dataframe(
                display_data,
                use_container_width=True
            )

            try:

                total_rows = len(data)

                if total_rows > 20:

                    st.caption(
                        "Showing the first "
                        f"20 of {total_rows} results."
                    )

            except Exception:
                pass

        except Exception:

            st.warning(
                "The data was retrieved, "
                "but it could not be displayed."
            )


# ============================================================
# CHAT HISTORY RENDERING
# ============================================================

def render_chat_history():

    messages = st.session_state.get(
        "chat_messages",
        []
    )

    for msg in messages:

        role = msg.get(
            "role"
        )

        content = msg.get(
            "content",
            ""
        )

        if not content:
            continue

        if role == "user":

            st.caption("You")

            st.info(
                content
            )

        elif role == "assistant":

            st.caption("AI Assistant")

            st.markdown(
                clean_assistant_text(
                    content
                )
            )

            stored_data = msg.get(
                "data"
            )

            if stored_data is not None:

                try:

                    st.dataframe(
                        stored_data.head(20),
                        use_container_width=True
                    )

                except Exception:
                    pass

        st.divider()


# ============================================================
# SUGGESTED QUESTIONS
# ============================================================

SUGGESTIONS = [
    "What are the key requirements under PMLA for suspicious transaction reporting?",
    "What is the total credit exposure by credit rating?",
    "What are the open high-severity audit findings?",
    "What are the AML filing counts by type and status?",
]


def render_suggestions():

    st.markdown("**Suggested questions**")

    col1, col2 = st.columns(2)

    with col1:
        if st.button(
            SUGGESTIONS[0],
            key="suggestion_0",
            use_container_width=True
        ):
            st.session_state["pending_question"] = SUGGESTIONS[0]

        if st.button(
            SUGGESTIONS[2],
            key="suggestion_2",
            use_container_width=True
        ):
            st.session_state["pending_question"] = SUGGESTIONS[2]

    with col2:
        if st.button(
            SUGGESTIONS[1],
            key="suggestion_1",
            use_container_width=True
        ):
            st.session_state["pending_question"] = SUGGESTIONS[1]

        if st.button(
            SUGGESTIONS[3],
            key="suggestion_3",
            use_container_width=True
        ):
            st.session_state["pending_question"] = SUGGESTIONS[3]


# ============================================================
# PROCESS + STORE MESSAGE
# ============================================================

def process_and_store_message(
    session,
    prompt
):

    prompt = str(
        prompt
    ).strip()

    if not prompt:
        return

    st.session_state.chat_messages.append(
        {
            "role": "user",
            "content": prompt
        }
    )

    history = [
        msg
        for msg in st.session_state.chat_messages[:-1]
        if (
            msg.get("role") in [
                "user",
                "assistant"
            ]
            and msg.get("content")
        )
    ]

    history = history[-8:]

    with st.spinner(
        "Analyzing your question..."
    ):

        response = process_user_question(
            session,
            prompt,
            history
        )

    assistant_message = {
        "role": "assistant",
        "content": response.get(
            "text",
            "No response generated."
        ),
        "citations": response.get(
            "citations",
            []
        )
    }

    if response.get(
        "data"
    ) is not None:

        assistant_message[
            "data"
        ] = response.get(
            "data"
        )

    st.session_state.chat_messages.append(
        assistant_message
    )


# ============================================================
# MAIN CHATBOT UI
# ============================================================

def render_chatbot(session):

    # --------------------------------------------------------
    # Session state
    # --------------------------------------------------------

    if (
        "chat_messages"
        not in st.session_state
    ):

        st.session_state.chat_messages = []

    # --------------------------------------------------------
    # Handle pending question from suggestion buttons
    # --------------------------------------------------------

    pending = st.session_state.pop("pending_question", None)

    if pending:
        process_and_store_message(session, pending)



    # --------------------------------------------------------
    # New Chat button
    # --------------------------------------------------------

    new_chat_col, spacer = st.columns(
        [1, 5]
    )

    with new_chat_col:

        if st.button(
            "New Chat",
            use_container_width=True,
            type="primary"
        ):

            st.session_state.chat_messages = []
            st.session_state.pop("pending_question", None)

    # --------------------------------------------------------
    # Empty state
    # --------------------------------------------------------

    if not st.session_state.chat_messages:

        #st.markdown(
        #    "### How can I help?"
        #)

        #st.write(
        #    "Ask me about banking risk, "
        #    "fraud, AML, liquidity, regulations, "
        #    "or audit findings."
        #)

        st.write("")

        render_suggestions()

        st.write("")

    else:

        render_chat_history()

    # --------------------------------------------------------
    # QUESTION INPUT
    # --------------------------------------------------------

    st.markdown(
        "### Ask a question"
    )

    question = st.text_area(
        "Question",
        placeholder=(
            "Example: What are the current high-severity "
            "audit findings?"
        ),
        height=90,
        key="chat_question",
        label_visibility="collapsed"
    )

    submit_col, clear_col = st.columns(
        [1, 1]
    )

    with submit_col:

        ask_clicked = st.button(
            "Ask Assistant",
            use_container_width=True
        )

    with clear_col:

        clear_clicked = st.button(
            "Clear Chat",
            use_container_width=True
        )

    # --------------------------------------------------------
    # Clear input / conversation
    # --------------------------------------------------------

    if clear_clicked:

        st.session_state.chat_messages = []
        st.session_state.pop("pending_question", None)

        st.info(
            "Chat cleared. You can ask a new question."
        )

        return

    # --------------------------------------------------------
    # Submit question
    # --------------------------------------------------------

    if ask_clicked:

        if not question or not question.strip():

            st.warning(
                "Please enter a question."
            )

        else:

            process_and_store_message(
                session,
                question.strip()
            )

            # Re-render the latest exchange inline so the
            # user sees the response immediately.
            st.caption("You")
            st.info(question.strip())
            st.caption("AI Assistant")

            last_msg = st.session_state.chat_messages[-1]
            render_assistant_response(
                {
                    "text": last_msg.get("content", ""),
                    "data": last_msg.get("data"),
                    "citations": last_msg.get("citations", []),
                }
            )


# ============================================================
# END OF FILE
# ============================================================
