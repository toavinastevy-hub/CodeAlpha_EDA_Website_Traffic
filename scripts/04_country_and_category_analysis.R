# ==========================================================
# CodeAlpha Task 2 - EDA: Global 1000 Websites Traffic
# Script 04: Country patterns and category comparisons
# Questions answered here:
#   Q1. Which countries dominate website traffic?
#   Q2. Does audience concentration differ across categories?
#   Q3. Do sites led by the US differ from sites led by other countries?
# ==========================================================

library(tidyverse)

traffic      <- read_csv("data/processed/traffic_clean_wide.csv", show_col_types = FALSE)
traffic_long <- read_csv("data/processed/traffic_clean_long.csv", show_col_types = FALSE)
dir.create("visualizations", showWarnings = FALSE)

# ==========================================================
# Q1. Which countries dominate?
# ==========================================================
n_sites <- nrow(traffic)

# (a) How often is each country the #1 audience of a website?
top_audience <- traffic %>%
  count(country_1, sort = TRUE, name = "n_sites_first") %>%
  mutate(pct_of_sites = round(100 * n_sites_first / n_sites, 1))
cat("\n--- Q1a: Countries that are the #1 audience ---\n")
print(head(top_audience, 10))

# (b) In how many websites does each country appear in the top 5?
# n_distinct(id) counts a website once, even if a country was listed twice.
appearances <- traffic_long %>%
  group_by(country) %>%
  summarise(n_sites_top5 = n_distinct(id),
            mean_share_when_present = round(mean(share), 1),
            .groups = "drop") %>%
  mutate(pct_of_sites = round(100 * n_sites_top5 / n_sites, 1)) %>%
  arrange(desc(n_sites_top5))
cat("\n--- Q1b: Countries appearing in the top 5 ---\n")
print(head(appearances, 12))

# (c) Chart: top 10 countries as the #1 audience
p_first <- top_audience %>% slice_head(n = 10) %>%
  ggplot(aes(x = reorder(country_1, n_sites_first), y = n_sites_first)) +
  geom_col(fill = "#2C7FB8") +
  geom_text(aes(label = paste0(n_sites_first, " (", pct_of_sites, "%)")),
            hjust = -0.1, size = 3.5) +
  coord_flip(ylim = c(0, max(top_audience$n_sites_first) * 1.18)) +
  labs(title = "The United States is the largest audience for about 77% of websites",
       subtitle = "Number of websites for which each country is the #1 source of traffic",
       x = NULL, y = "Number of websites") +
  theme_minimal(base_size = 12)
ggsave("visualizations/04_bar_top_audience_country.png", p_first,
       width = 8, height = 5, dpi = 150)

# (d) Chart: countries that appear most often in the top 5
p_app <- appearances %>% slice_head(n = 12) %>%
  ggplot(aes(x = reorder(country, n_sites_top5), y = pct_of_sites)) +
  geom_col(fill = "#756BB1") +
  geom_text(aes(label = paste0(pct_of_sites, "%")), hjust = -0.1, size = 3.5) +
  coord_flip(ylim = c(0, 105)) +
  labs(title = "After the US, India and the UK appear in the top 5 of about 6 in 10 websites",
       subtitle = "Percentage of websites in which each country is one of the top 5 sources",
       x = NULL, y = "% of websites") +
  theme_minimal(base_size = 12)
ggsave("visualizations/05_bar_top5_appearances.png", p_app,
       width = 8, height = 5.5, dpi = 150)

# ==========================================================
# Q2. Does audience concentration differ across categories?
# Concentration = share of the top country (traffic_share_1_pct)
# ==========================================================
cat_summary <- traffic %>%
  group_by(category_grouped) %>%
  summarise(n = n(),
            median_top1 = round(median(traffic_share_1_pct), 1),
            mean_top1   = round(mean(traffic_share_1_pct), 1),
            q1 = round(quantile(traffic_share_1_pct, 0.25), 1),
            q3 = round(quantile(traffic_share_1_pct, 0.75), 1),
            .groups = "drop") %>%
  arrange(desc(median_top1))
cat("\n--- Q2: Top-country share by category ---\n")
print(cat_summary, n = 25)

# Kruskal-Wallis test:
# H0: the top-country share has the same distribution in every category.
# We use it instead of ANOVA because the data is skewed and group sizes differ.
kw <- kruskal.test(traffic_share_1_pct ~ category_grouped, data = traffic)
H  <- unname(kw$statistic)
epsilon_sq <- H / (n_sites - 1)     # effect size: 0 = none, 1 = maximum
cat("\nKruskal-Wallis: H =", round(H, 2), "| df =", kw$parameter,
    "| p-value =", format.pval(kw$p.value, digits = 3),
    "| epsilon-squared =", round(epsilon_sq, 3), "\n")

# Boxplot, categories ordered by median
p_cat <- traffic %>%
  mutate(category_grouped = fct_reorder(category_grouped, traffic_share_1_pct, median)) %>%
  ggplot(aes(x = category_grouped, y = traffic_share_1_pct)) +
  geom_boxplot(fill = "#9ECAE1", outlier.alpha = 0.5) +
  coord_flip() +
  labs(title = "Audience concentration varies widely between website categories",
       subtitle = "Share of traffic from the top country, by category (ordered by median)",
       x = NULL, y = "Traffic share of the top country (%)",
       caption = "Categories with fewer than 10 sites are grouped as 'Other'.") +
  theme_minimal(base_size = 12)
ggsave("visualizations/06_boxplot_concentration_by_category.png", p_cat,
       width = 9, height = 6.5, dpi = 150)

# ==========================================================
# Q3. US-led websites vs websites led by other countries
# ==========================================================
traffic <- traffic %>%
  mutate(lead_group = if_else(country_1 == "United States",
                              "US is #1 audience", "Another country is #1"))

lead_summary <- traffic %>%
  group_by(lead_group) %>%
  summarise(n = n(),
            median_top1 = round(median(traffic_share_1_pct), 1),
            mean_top1   = round(mean(traffic_share_1_pct), 1),
            median_top5_total = round(median(top5_total_share_pct), 1),
            .groups = "drop")
cat("\n--- Q3: US-led vs other-led ---\n")
print(lead_summary)

# Wilcoxon rank-sum (Mann-Whitney) test: two independent groups, skewed data
wt <- wilcox.test(traffic_share_1_pct ~ lead_group, data = traffic,
                  exact = FALSE, conf.int = TRUE)
us   <- traffic %>% filter(lead_group == "US is #1 audience") %>% pull(traffic_share_1_pct)
oth  <- traffic %>% filter(lead_group == "Another country is #1") %>% pull(traffic_share_1_pct)
# Rank-biserial correlation: effect size from -1 to 1 (0 = no difference)
rbc <- 2 * unname(wt$statistic) / (length(us) * length(oth)) - 1
cat("\nWilcoxon: W =", unname(wt$statistic),
    "| p-value =", format.pval(wt$p.value, digits = 3),
    "| rank-biserial =", round(rbc, 2), "\n")
cat("Median top-country share: US-led =", median(us),
    "| other-led =", median(oth), "\n")

p_lead <- ggplot(traffic, aes(x = lead_group, y = traffic_share_1_pct, fill = lead_group)) +
  geom_boxplot(show.legend = FALSE, outlier.alpha = 0.5) +
  scale_fill_manual(values = c("#9ECAE1", "#FDAE6B")) +
  labs(title = "Websites led by the US depend more on their top country than other sites",
       subtitle = "Share of traffic from the top country",
       x = NULL, y = "Traffic share of the top country (%)") +
  theme_minimal(base_size = 12)
ggsave("visualizations/07_boxplot_us_vs_other_lead.png", p_lead,
       width = 8, height = 5, dpi = 150)

cat("\nCharts saved in visualizations/\n")
