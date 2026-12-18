# Retail Demand Forecasting and Planning

**Business question:** Can a gradient boosting model forecast weekly sales by store and department 13 weeks ahead better than the simple rule "same week last year"?

Data: Walmart Store Sales Forecasting, a public dataset from Kaggle (45 stores, 81 departments, 143 weeks, Feb 2010 to Oct 2012). This is public data, not a real company's results.

## Key findings

1. **The model is modestly better.** On the last 13 weeks (37,442 store-department-weeks) its weighted error (WMAE) was 1,620.24 against 1,743.56 for the baseline, 7.1% lower. Plain MAE was 1,618.54 against 1,716.90, 5.7% lower.
2. **The gain comes from the large series.** The model has the lower average miss in 41 of 75 departments. In the largest quarter of series by sales its MAE is 3,492 against 4,067, but in the smallest quarter the baseline is better (301 against 428).
3. **Peak season is untested.** The validation window has one holiday week (Labor Day) and no Thanksgiving or Christmas. Five departments (38, 72, 92, 95, 3) carry 23.7% of the model's error, and Store 14 has the largest average miss (4,529).

## Recommendation

Use the model for large series and keep "same week last year" for small ones. Review departments 38, 72, 92, 95 and 3 and Store 14 first. Before relying on the model for November and December, test it on a window that includes those weeks.

## Dashboard

![Forecast overview](screenshots/page1_overview.png)
![Accuracy](screenshots/page2_accuracy.png)
![Planning](screenshots/page3_planning.png)

Live app: _link added after deployment_

## Method

- **Baseline:** seasonal naive. Forecast = actual sales 364 days earlier.
- **Model:** scikit-learn HistGradientBoostingRegressor. Features: store, department, store size and type, week of year, month, holiday flag, sales lags of 13, 26 and 52 weeks, and a 13-week rolling mean.
- **No leakage:** every lag is at least 13 weeks old, because only that much is known when forecasting 13 weeks ahead.
- **Validation:** time-ordered split. Training on dates before 2012-08-03, scoring the last 13 weeks. Data is never shuffled, and early stopping is off because it uses a random split.
- **Scored series:** the 2,962 store-department series with at least 52 weeks of history before the cutoff.
- **Metrics:** MAE, and WMAE with holiday weeks counted 5 times.
- **SQL:** the baseline and its error by department were reproduced in PostgreSQL (`sql/`) and match the Python results.

## Data cleaning

- 1,285 rows (0.3%) have negative sales. They are kept and flagged as probable returns, which is an assumption.
- MarkDown columns exist only from Nov 2011, so missing values are filled with 0 and a flag shows whether markdown data existed.

## Limitations

- Under three years of history, so each holiday season appears only twice.
- One 13-week validation window, so the 7.1% gain could change on another window.
- The model beats the baseline in fewer than half of the individual series.
- Any money estimate depends on an assumed cost per unit of forecast error and is not real company money.

## Versions

Python 3.11.16, pandas 3.1.2, numpy 2.4.6, scikit-learn 1.9.1, matplotlib 3.11.2.

## Files

- `forecasting.ipynb`: full analysis
- `sql/`: PostgreSQL scripts
- `powerbi/`: theme, DAX measures and build sheet
- `data/raw/` is not in the repository. Download the dataset from Kaggle (Walmart Recruiting - Store Sales Forecasting).
