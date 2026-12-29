# CodeAlpha\_EDA\_Website\_Traffic

**Exploratory Data Analysis of the Global Distribution of Website Traffic**
CodeAlpha Data Analytics Internship, Task 2, completed in R.

## What this project does

This project explores a dataset of 1,000 popular websites. For each site, the data lists the five countries that send the most traffic and each country's percentage share. The analysis answers six questions about where website traffic comes from and how concentrated it is:

1. Which countries dominate website traffic?
2. Does audience concentration differ between website categories?
3. Do US-led websites differ from websites led by other countries?
4. Which websites depend almost entirely on one country?
5. Does the leading country differ by category?
6. Does a strong first country leave less room for the others?

## Main findings

* The US is the largest audience for **77%** of websites (768 of 998); India is next but leads only 5.9%.
* A typical website gets about **a third of its traffic from one country** (median 31.6%).
* Concentration differs by category: News, Publishing, Travel and Health are the most concentrated; Technology, AI and Creativity are the most spread out (Kruskal-Wallis p < 0.001, epsilon-squared = 0.12).
* US-led sites are more concentrated than other sites (median 33.7% vs 22.4%; Wilcoxon p < 0.001).
* Only **10 websites** get 90% or more of their traffic from one country.

Full details are in [`reports/EDA\_Report.md`](reports/EDA_Report.md).

## Dataset

* **Name:** Global 1000 Websites Traffic Distribution Dataset
* **Author:** shinyfire (Kaggle)
* **Link:** https://www.kaggle.com/datasets/shinyfire/global-1000-websites-traffic-distribution-dataset
* **Licence:** MIT
* **Period:** September to November 2026
* **Size:** 1,000 rows and 15 columns (998 rows after cleaning)

The original file is kept unchanged in `data/raw/`. The source does not explain how traffic shares were measured, and only the top five countries per website are listed.

## Project structure

```
CodeAlpha\_EDA\_Website\_Traffic/
  ├── data/
  │   ├── raw/                 original CSV (never edited)
  │   └── processed/           cleaned data (wide and long format)
  ├── scripts/
  │   ├── 00\_run\_all.R         runs everything in order
  │   ├── 01\_import\_and\_inspect.R
  │   ├── 02\_clean\_data.R
  │   ├── 03\_descriptive\_stats.R
  │   ├── 04\_country\_and\_category\_analysis.R
  │   └── 05\_relationships\_and\_hypotheses.R
  ├── visualizations/          9 charts (PNG)
  ├── reports/
  │   ├── EDA\_Report.md        written report
  │   └── results/             printed output of each script
  └── README.md
```

## How to reproduce the analysis

1. Install R (version 4.3 or later) and RStudio.
2. Download or clone this repository.
3. Open the folder as an RStudio project, so that the working directory is the main project folder.
4. Install the required packages (once):

```r
   install.packages(c("tidyverse", "psych"))
   ```

5. Run the whole analysis:

```r
   source("scripts/00\_run\_all.R")
   ```

   This recreates the cleaned data, all charts and the saved results.

## Methods used

Descriptive statistics and skewness, IQR outlier detection, Kruskal-Wallis test, Wilcoxon rank-sum test, chi-square test with simulated p-value, Spearman correlation. Each test answers one of the questions above.

## Limitations

The data is a snapshot (87.6% of rows are from October), covers only the top five countries per site, and does not state how traffic was measured. Findings describe this sample of websites, not the whole web, and show associations, not causes. See section 7 of the report.

## Author

Andrianaivosolo Toavina Dylan

