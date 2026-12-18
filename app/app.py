from pathlib import Path

import pandas as pd
import streamlit as st

st.set_page_config(page_title="Retail Forecast Viewer", layout="wide")

DATA = Path(__file__).parent / "data"


@st.cache_data
def load():
    fc = pd.read_csv(DATA / "forecasts.csv", parse_dates=["Date"])
    hist = pd.read_csv(DATA / "history.csv", parse_dates=["Date"])
    return fc, hist


fc, hist = load()
cutoff = fc["Date"].min()

st.title("Retail Forecast Viewer")
st.write(
    "Does gradient boosting beat 'same week last year'? Pick a store and department "
    "to compare the model, the baseline and the actual sales over the last 13 weeks."
)

# overall scores, worked out from the data
c1, c2, c3 = st.columns(3)
m_mae, b_mae = fc["Model_Error"].mean(), fc["Baseline_Error"].mean()
c1.metric("Model MAE (all series)", f"{m_mae:,.0f}")
c2.metric("Baseline MAE (all series)", f"{b_mae:,.0f}")
c3.metric("Model error vs baseline", f"{(1 - m_mae / b_mae):.1%} lower")
st.caption(
    f"Scored rows: {len(fc):,} store-department-weeks, {cutoff:%d %b %Y} onward. "
    "MAE = average dollar miss per store-department-week. Lower is better."
)

# choose a series
st.sidebar.header("Choose a series")
store = st.sidebar.selectbox("Store", sorted(fc["Store"].unique()))
depts = sorted(fc.loc[fc["Store"] == store, "Dept"].unique())
dept = st.sidebar.selectbox("Department", depts)

f = fc[(fc["Store"] == store) & (fc["Dept"] == dept)].sort_values("Date")
h = hist[(hist["Store"] == store) & (hist["Dept"] == dept)].sort_values("Date")

st.subheader(f"Store {store}, Department {dept}")
meta = f.iloc[0]
st.caption(f"Store type {meta['Type']}, size {int(meta['Size']):,}, series size group: {meta['Size_Group']}")

chart = pd.DataFrame(index=h["Date"])
chart["Actual"] = h.set_index("Date")["Weekly_Sales"]
chart["Model forecast"] = f.set_index("Date")["Model"]
chart["Baseline (same week last year)"] = f.set_index("Date")["Baseline"]
st.line_chart(chart, color=["#2F2F2F", "#1F6FEB", "#8A8F98"])
st.caption("Forecasts cover only the last 13 weeks. Earlier weeks show actual sales.")

s1, s2, s3 = st.columns(3)
sm, sb = f["Model_Error"].mean(), f["Baseline_Error"].mean()
s1.metric("Model MAE (this series)", f"{sm:,.0f}")
s2.metric("Baseline MAE (this series)", f"{sb:,.0f}")
s3.metric("Better forecast", "Model" if sm < sb else "Baseline")

with st.expander("Weekly numbers"):
    show = f[["Date", "Actual", "Model", "Baseline"]].copy()
    show["Date"] = show["Date"].dt.date
    st.dataframe(show.round(0), hide_index=True, width="stretch")

with st.expander("What this does not show"):
    st.write(
        "- The 13-week window has one holiday week (Labor Day) and no Thanksgiving or Christmas, "
        "so peak-season accuracy is untested.\n"
        "- The model beats the baseline in fewer than half of the individual series. "
        "It is clearly better for large series and worse for the smallest.\n"
        "- Data is the public Walmart Store Sales Forecasting set from Kaggle, not real company results."
    )