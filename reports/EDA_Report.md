# Where Does Website Traffic Come From? An Exploratory Analysis of 1,000 Global Websites

**Author:** Andrianaivosolo Toavina Dylan Stevy
**Tool:** R (tidyverse, psych)

---

## 1. Summary

I explored a dataset that records, for 1,000 popular websites, the five countries that send them the most traffic and each country's percentage share. After cleaning, 998 websites remained. The main findings are:

1. **The United States is the largest audience for 77% of websites** (768 of 998). India comes next, but leads only 5.9% (59 sites).
2. **A typical website gets about a third of its traffic from one country** (median 31.6%). One in four websites (25.9%) gets half or more from a single country.
3. **Audience concentration differs by category.** News, Publishing, Travel and Health sites are the most concentrated (median top-country share of 48% to 55%). Technology, AI and Creativity sites are the most spread out (median of about 22% to 25%). The difference is statistically significant with a moderate effect (epsilon-squared = 0.12).
4. **Websites led by the US are more concentrated** than sites led by other countries (median 33.7% against 22.4%), a small-to-moderate difference.
5. **Only 10 websites (1%) get 90% or more of their traffic from one country.** Seven are US-led and four are Travel sites.
6. **The leading country depends on the category.** The US leads 92% of Publishing sites but only 33% of Sports sites. India leads about 20% of Creativity sites.

These findings describe *where visitors come from*, as given by the dataset. They do not tell us how large the websites are or how much traffic they receive.

---

## 2. Objective and Questions

The objective was to understand the structure of the data before any further modelling: its variables, quality, distributions and relationships. I asked six questions.

| # | Question |
|---|---|
| Q1 | Which countries dominate website traffic? |
| Q2 | Does audience concentration differ between website categories? |
| Q3 | Do websites led by the US differ from websites led by other countries? |
| Q4 | Which websites depend almost entirely on one country? |
| Q5 | Does the leading country differ by category? |
| Q6 | Does a strong first country leave less room for the others? |

Every statistical test in this report answers one of these questions.

---

## 3. Dataset

**Source:** *Global 1000 Websites Traffic Distribution Dataset*, published on Kaggle by the user "shinyfire".
**Link:** https://www.kaggle.com/datasets/shinyfire/global-1000-websites-traffic-distribution-dataset
**Licence:** MIT.
**Coverage:** September to November 2026.

The dataset has 1,000 rows (one per website) and 15 columns:

| Variable | Type | Meaning |
|---|---|---|
| `id` | Integer | Row number |
| `website` | Text | Website name |
| `country_1` to `country_5` | Text | The five countries sending the most traffic, in order |
| `traffic_share_1_pct` to `traffic_share_5_pct` | Number | Each country's share of the site's traffic (%) |
| `top5_total_share_pct` | Number | Sum of the five shares |
| `category` | Text | Website category (23 groups) |
| `date` | Text | Collection month |

**What the data does not contain.** The description does not explain how the traffic shares were measured, and it does not say whether "traffic" means visits, users or page views. There are no visit counts, rankings or revenue figures. Only the top five countries are listed, so about 40% of each site's traffic is not visible.

---

## 4. Method

### 4.1 Data inspection and cleaning

| Problem found | Action | Reason |
|---|---|---|
| Trip.com appeared twice with identical values | Removed one copy | Exact duplicate |
| `Pschologytoday.com` (id 190) and `Psychologytoday.com` (id 912) described the same site with different data (category, countries, shares) | Removed id 190, kept id 912 | One site cannot have two traffic profiles; id 190 was also the only row with a top-5 total of exactly 100%. This is a judgement call. |
| `Whatsaap.com` misspelled | Corrected to `Whatsapp.com`, original kept in `website_original` | Clear typing error |
| Wordpress.com and Dev.to list India twice among their top five countries | Kept both, marked with `repeated_country_flag` | The correct values cannot be known |
| `date` stored as text | Converted to a date (first day of the month) | Needed for date handling |
| Five categories with fewer than 10 sites (Government, Weather, Charity, Funding, Maps; 18 sites in total) | Combined into "Other (small categories)" in a new column | Very small groups cannot be compared reliably |

No values were missing. After cleaning, the dataset has **998 websites** and no duplicates. Two columns were added: `rest_of_world_pct` (100 minus the top-5 total) and `category_grouped`. The raw file was never changed.

For country-level analysis, the data was also reshaped from wide to long format (4,990 rows: 998 websites x 5 countries).

### 4.2 Statistical techniques

| Technique | Used for | Why this choice |
|---|---|---|
| Mean, median, SD, IQR, skewness | Q1, Q4 (description) | Standard summary of spread and shape |
| IQR rule (1.5 x IQR) | Outliers | Same rule as a boxplot |
| Kruskal-Wallis test, epsilon-squared | Q2: concentration across categories | Shares are skewed and groups differ in size, so ANOVA is not suitable |
| Wilcoxon rank-sum test, rank-biserial correlation | Q3: US-led vs other-led | Two independent groups, skewed data |
| Chi-square test (simulated p-value), Cramer's V | Q5: category vs US-led | Some categories are small, so the usual approximation is unreliable |
| Spearman correlation | Q6: relationships between shares | Skewed data, no assumption of a straight-line relationship |

---

## 5. Findings

### 5.1 The shape of the data

| Variable (%) | Mean | Median | SD | Min | Max | Skewness |
|---|---|---|---|---|---|---|
| Top country's share | 37.08 | 31.61 | 21.01 | 5.51 | 97.44 | 0.79 |
| Top-5 combined share | 60.70 | 58.17 | 17.26 | 23.57 | 98.91 | 0.31 |
| Rest of world | 39.30 | 41.83 | 17.26 | 1.09 | 76.43 | -0.31 |

The top country's share is skewed to the right: a minority of sites depend heavily on one country and pull the mean (37.1%) above the median (31.6%). The mean share falls steeply from the first to the fifth country: 37.1, 9.7, 6.0, 4.5 and 3.6.

![Distribution of the top country's share](../visualizations/01_hist_top_country_share.png)

Using the IQR rule, the top country's share has **no outliers**. Even Gap.com at 97.4% is within the expected range. Shares of ranks 2 to 5 do have outliers (44, 40, 30 and 20 sites), such as Typepad.com (UK at 41.1%) and Box.com (US at 36.4%). These are sites with two strong markets, not errors, so they were kept.

![Share by country rank](../visualizations/03_boxplot_share_by_rank.png)

### 5.2 Q1. Which countries dominate?

The US is the #1 audience for **768 of 998 websites (77.0%)**. The next countries are India (59 sites, 5.9%), Japan (20), the United Kingdom (18) and Indonesia (17).

| Country | Websites with it in the top 5 | % of websites | Average share when present |
|---|---|---|---|
| United States | 961 | 96.3% | 33.4% |
| India | 621 | 62.2% | 8.9% |
| United Kingdom | 607 | 60.8% | 7.0% |
| Canada | 442 | 44.3% | 4.6% |
| Germany | 279 | 28.0% | 6.5% |
| Brazil | 241 | 24.1% | 7.3% |
| Japan | 180 | 18.0% | 11.1% |

The US is nearly always present and usually first. India and the UK are the main secondary markets. Japan appears less often but with a larger share when it does (11.1%), which points to a more dedicated audience.

![Top audience countries](../visualizations/04_bar_top_audience_country.png)

### 5.3 Q2. Does concentration differ by category?

Concentration is measured as the top country's share of traffic.

| Category | Sites | Median top-country share (%) |
|---|---|---|
| News | 67 | 54.9 |
| Publishing | 12 | 49.5 |
| Travel | 37 | 49.1 |
| Health | 24 | 48.0 |
| Technology | 290 | 24.8 |
| AI | 14 | 22.6 |
| Creativity | 46 | 22.4 |
| Other (small categories) | 18 | 20.3 |

Kruskal-Wallis test: H = 120.53, df = 18, p < 0.001, epsilon-squared = 0.121. The differences between categories are statistically significant, and the effect is moderate: category explains part of the variation, but there is a lot of variation inside each category (see the width of the boxes).

![Concentration by category](../visualizations/06_boxplot_concentration_by_category.png)

### 5.4 Q3. US-led versus other-led websites

| Group | Sites | Median top-country share | Mean |
|---|---|---|---|
| US is the #1 audience | 768 | 33.7% | 39.1% |
| Another country is #1 | 230 | 22.4% | 30.5% |

Wilcoxon rank-sum test: W = 62,428.5, p < 0.001, rank-biserial correlation = -0.29 (size 0.29, a small-to-moderate effect). Websites led by the US depend more on their top country than websites led by other countries. The data cannot tell us why.

![US-led vs other-led](../visualizations/07_boxplot_us_vs_other_lead.png)

### 5.5 Q4. Websites that depend on one country

Ten websites (1.0%) get 90% or more of their traffic from one country:

| Website | Category | Top country | Share (%) |
|---|---|---|---|
| Gap.com | E-Commerce | United States | 97.4 |
| Citi.com | Finance | United States | 96.7 |
| Craigslist.org | E-Commerce | United States | 94.1 |
| Iqiyi.com | Streaming | China | 93.7 |
| Delta.com | Travel | United States | 92.5 |
| Rebrand.ly | Technology | Indonesia | 92.3 |
| Aa.com | Travel | United States | 90.7 |
| Cricbuzz.com | Sports | India | 90.6 |
| Expedia.com | Travel | United States | 90.5 |
| United.com | Travel | United States | 90.3 |

Seven are US-led and four are Travel sites. Most are services tied to one national market (airlines, a bank, a local streaming or sports site).

### 5.6 Q5. Which country leads each category?

The share of websites led by the US is highest in Publishing (91.7%, only 12 sites), Entertainment (90.7%), Education (86.2%) and Health (83.3%). It is lowest in Sports (33.3%, 21 sites) and Search Engines (41.7%, 12 sites). India leads 19.6% of Creativity sites and 14.3% of Sports sites. The UK leads 13% of News sites.

Chi-square test (US-led or not, by category): X-squared = 56.48, simulated p < 0.001, Cramer's V = 0.238 (a small-to-moderate association).

![Leading country by category](../visualizations/08_heatmap_lead_country_by_category.png)

### 5.7 Q6. Do the shares compete with each other?

The Spearman correlation between the first and second country's share is -0.37 (p < 0.001), and between the first and fifth it is -0.68. The more a site depends on its first country, the smaller the shares of the other four. Shares 2 to 5 are positively related to each other (0.35 to 0.85).

**Caution:** the five shares are parts of the same total, so if one is large the others must be smaller. Part of this negative correlation is therefore built in by arithmetic and should not be read as proof that a strong first market pushes out others. For this reason `top5_total_share_pct`, which is the sum of the five shares, was left out of the correlation analysis.

![Correlation of shares](../visualizations/09_correlation_shares.png)

---

## 6. Business Implications

These are suggestions based on the patterns above, not proven causal results.

- **Localise where the audience is concentrated.** News, Publishing, Travel and Health sites tend to depend on one home market, so market-specific content, language and advertising matter most there.
- **Think globally where audiences are spread out.** Technology, AI, Creativity, Hosting and Search Engine sites have audiences across many countries, which favours multilingual or multi-region approaches.
- **Treat India and the UK as the main secondary markets.** They appear in the top five of roughly six in ten websites.
- **Watch the dependence risk.** The 10 sites with 90% or more of traffic from one country are exposed to changes in that market (regulation, economy, competition).
- **Use the US-versus-rest difference carefully.** US-led sites are more concentrated, so a US-focused strategy and a global strategy need different measures of success.

---

## 7. Limitations

- **Unknown measurement.** The source does not say how shares were measured or what "traffic" means.
- **Partial view.** Only the top five countries are listed, so about 40% of traffic (median 41.8%) is unseen. A country outside the top five on a site is invisible.
- **Not a time series.** The data covers three months, but 874 of 998 websites (87.6%) are from October, against 89 in September and 35 in November. No trend over time can be analysed.
- **A sample, not the whole web.** The 1,000 websites are mostly well-known international sites. Results do not describe all websites.
- **Shares are relative.** Large and small websites are weighted equally, and the dataset has no information about site size.
- **Unbalanced categories.** Technology has 290 sites while several categories have 12 to 14, so percentages for small categories are less reliable.
- **Judgement calls in cleaning.** Removing id 190 and keeping two rows with a repeated country were decisions based on reasoning, not on information in the data. They affect only 3 of 1,000 rows.
- **Association is not causation.** Differences between categories or between US-led and other sites are descriptions, not explanations.

---

## 8. Conclusion

Website traffic in this dataset is strongly US-centred, but audience concentration varies a lot. A typical site draws about a third of its traffic from its top country, and that share depends moderately on the site's category and on whether the US is the leading market. A small group of sites, mostly US travel, retail and finance services, depends on one country for almost all of its traffic. The next step would be to bring in data on site size, language and measurement method, and to test whether these patterns hold over a longer period.

---

## 9. Reproducibility and References

All code is in the `scripts/` folder. Running `scripts/00_run_all.R` in R (version 4.3.3 was used) rebuilds the cleaned data, charts and saved results. Packages: tidyverse and psych.

**Data:** shinyfire. *Global 1000 Websites Traffic Distribution Dataset.* Kaggle. https://www.kaggle.com/datasets/shinyfire/global-1000-websites-traffic-distribution-dataset (MIT licence).
