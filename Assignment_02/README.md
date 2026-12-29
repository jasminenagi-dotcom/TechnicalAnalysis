# Technical analysis — preliminary stage

BDA400 Assignment 2 | Jasmeen Gill

## Setup and run

1. Install R and RStudio Desktop on Windows.
2. Install packages using the RStudio Console:
   ```r
   install.packages(c("quantmod", "TTR", "zoo"), repos = "https://cloud.r-project.org")
   ```
3. Keep these project files together. Open `02_run_analysis.R` in RStudio, then choose Session > Set Working Directory > To Source File Location. Click Source.
4. Review the console, Plots tab and the files generated under `outputs/`.

## Method

AAPL, MSFT and GOOGL are example symbols for learning, not recommendations. The analysis covers daily records for calendar year 2025, using Yahoo Finance via quantmod. The scripts calculate descriptive statistics on the Close column (USD; Yahoo labels its Close as split-adjusted, distinct from the Adjusted column), a 20-trading-observation simple moving average, and mode rounded to cents. All tied modes are listed; if no values repeat, no mode is reported. Sample standard deviation is used. No trading signals or investment advice are provided.

## Files

- portfolio.txt — symbols, one per line
- 01_stock_functions.R — loading and statistics utilities
- 02_run_analysis.R — execution, console display, CSV exports, charts and numerical checks
- outputs/ — contains the three exported stock datasets, three charts and combined statistics from the completed local RStudio run
- Jasmeen_Gill_BDA400_A02.docx — final report with setup, screenshot evidence, results and repository link

The scripts were drafted with ChatGPT (GPT-6.2, December 29, 2026) and reviewed for structure, but were not executed in R in the assistant environment. No stock prices or output values were invented. The scripts were executed locally by the student in RStudio. All three automated comparison checks passed; the original generated output files are included. Independent comparison with the external source prices has not been confirmed.

References: [quantmod getSymbols](https://search.r-project.org/CRAN/refmans/quantmod/help/getSymbols.html); [TTR reference](https://cran.r-project.org/web/packages/TTR/TTR.pdf); [Yahoo Finance historical prices](https://finance.yahoo.com/quote/AAPL/history/).
