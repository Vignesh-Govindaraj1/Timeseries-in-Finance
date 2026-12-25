# Time Series in Finance — macroeconomic indicators and monthly returns

Academic project exploring relationships between Nifty 50 observations, interest rates, inflation and GDP, including R-based regression, decomposition, stationarity diagnostics and SARIMA forecasting. The existing source, datasets, reports and saved workspaces are historical artifacts; their original results are preserved, not re-verified here. Exact original data-provider licensing and individual/group contributions have not been independently confirmed.

## Reproducible, release-aware evaluation

The AI-assisted maintenance extension in `research/` is a separate synthetic experiment, using base R only. It demonstrates how to compare forecasting models without using future observations or macroeconomic releases. It neither downloads data nor uses the original market datasets.

From the repository root, with R 4.5.2 (CI version):

```bash
Rscript tests/test_evaluation.R
Rscript research/run.R
# Optional CSV exports (overwrites prior files in output/):
Rscript research/run.R output
```

The generated dataset contains 180 months of fictitious monthly return percentages, interest rates, inflation and GDP growth. A fixed seed and explicit R random-number algorithm generate autocorrelated indicators and returns with a deliberately constructed lagged macro signal plus noise. Dates are illustrative, not actual market or macroeconomic observations.

### Forecast contract

At the end of month t, predict the return in month t+1. Synthetic release assumptions:

| Predictor | Most recent reference month |
| --- | --- |
| Observed return | t |
| Interest rate | t |
| Inflation | t−1 |
| GDP growth | t−2 |

These assumptions are illustrative, not real release calendars. The first three months are warm-up; the first 96 eligible rows train the initial models. The expanding window refits every month using only targets already observed at that origin, with 81 one-step-ahead predictions under the default configuration.

Three prespecified models are compared using MAE and RMSE in percentage points over the same forecast dates:

- Historical mean return (naive baseline).
- AR(1) linear regression on the previous return.
- AR(1) plus the available macro indicators.

No hyperparameter or model selection uses test results. The tests verify calendar alignment, release lags, fold bounds, causality under future/release perturbations, invalid inputs, reproducibility and metric calculations. These are forecasting error metrics, not investment returns. A favorable result is expected by construction on some synthetic signals and is not evidence that macroeconomic information predicts real markets.

### Observed synthetic run

R 4.5.2, seed 42, 81 forecasts from April 2018 through December 2024 (illustrative dates):

| Model | MAE (percentage points) | RMSE (percentage points) |
| --- | ---: | ---: |
| Historical mean | 1.34449 | 1.71657 |
| AR(1) | 1.21216 | 1.54193 |
| Macro AR | 1.21445 | 1.48660 |

The macro model has lower RMSE but slightly higher MAE than AR(1) on this constructed sample. One synthetic simulation is not evidence of real-world predictive value. These values were observed in the [R CI run](https://github.com/Vignesh-Govindaraj1/Timeseries-in-Finance/actions/runs/51819268415).

## Original coursework

- [Project_R_File.R](Project_R_File.R): historical merging, statistical analysis, decomposition, forecasting and residual diagnostics.
- [Project_2.R](Project_2.R) and [Project_1.R](Project_1.R): earlier exploration and scripts.
- [Dataset](Dataset/): historical price/macro files and analysis artifacts.
- [Project report](Vignesh_Govindaraj_Project_Report.pdf): original academic submission.
- [Project notes](Project_Notes.txt): original research ideas.

The academic scripts depend on R packages including zoo, forecast, lubridate, tseries, dplyr and others. Exact compatible versions and working-directory/data assumptions are not locked. The original models use contemporaneous macro values and full-period fitting; they do not establish an out-of-sample, release-aware forecast comparison. Reproducing them would require verified data provenance, release dates and revisions, dependency compatibility and a separate evaluation protocol. No historical results are replaced and no real-market inference is claimed.
