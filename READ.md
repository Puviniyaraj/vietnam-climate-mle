# ASEAN Climate MLE Studio — Central Vietnam (1960–2014)

Interactive ShinyR dashboard applying Maximum Likelihood Estimation (MLE), Observed Fisher Information, and Wilks' Profile Likelihood Confidence Intervals to 55 years of daily NASA GLDAS-2.0 climate records for Central Vietnam.

## Project Structure
- `shinyapp.R` — Main ShinyR application (`bslib` + `plotly`)
- `R/mle_core.R` — Custom log-likelihoods, analytical score functions, `optim()` wrappers, Observed Fisher Information, and Profile Likelihood CIs
- `data/central_vietnam_clean.csv` — Cleaned daily climate dataset (1960–2014, n = 20,089)
- `renv.lock` — Reproducible R package dependency manifest

## How to Run Locally
1. Open this project folder in RStudio.
2. Restore exact package versions:
   ```r
   install.packages("renv")
   renv::restore()