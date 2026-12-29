# ==========================================================
# CodeAlpha Task 2 - EDA: Global 1000 Websites Traffic
# Script 05: Highly concentrated sites, category x country,
#            correlations and hypothesis checks
# Questions answered here:
#   Q4. Which websites depend almost entirely on one country?
#   Q5. Do website categories differ in which country leads them?
#   Q6. Does a strong first country leave less room for the others?
# ==========================================================

library(tidyverse)

traffic      <- read_csv("data/processed/traffic_clean_wide.csv", show_col_types = FALSE)
traffic_long <- read_csv("data/processed/traffic_clean_long.csv", show_col_types = FALSE)
dir.create("visualizations", showWarnings = FALSE)

# ==========================================================
# Q4. Websites with 90% or more of traffic from one country
# ==========================================================
very_concentrated <- traffic %>%
  filter(traffic_share_1_pct >= 90) %>%
  arrange(desc(traffic_share_1_pct)) %>%
  select(website, category, country_1, traffic_share_1_pct)
cat("\n--- Q4: Sites with a top-country share >= 90% ---\n")
cat("Number of sites:", nrow(very_concentrated), "\n")
print(very_concentrated, n = 20)
cat("\nBy country:\n");  print(count(very_concentrated, country_1, sort = TRUE))
cat("\nBy category:\n"); print(count(very_concentrated, category, sort = TRUE))

# ==========================================================
# Q5. Which country leads each category?
# ==========================================================
# Keep the 6 most common #1 countries; group the rest as "Other countries"
top_countries <- traffic %>% count(country_1, sort = TRUE) %>%
  slice_head(n = 5) %>% pull(country_1)

lead_by_cat <- traffic %>%
  mutate(lead_country = if_else(country_1 %in% top_countries,
                                country_1, "Other countries")) %>%
  count(category_grouped, lead_country) %>%
  group_by(category_grouped) %>%
  mutate(n_cat = sum(n), pct = round(100 * n / n_cat, 1)) %>%
  ungroup()

# Table: % of sites led by the US, by category
us_by_cat <- lead_by_cat %>% filter(lead_country == "United States") %>%
  select(category_grouped, n_cat, pct_us_led = pct) %>% arrange(desc(pct_us_led))
cat("\n--- Q5: % of websites led by the US, by category ---\n")
print(us_by_cat, n = 25)

# Table: % of sites led by India, by category
india_by_cat <- lead_by_cat %>% filter(lead_country == "India") %>%
  select(category_grouped, n_cat, pct_india_led = pct) %>% arrange(desc(pct_india_led))
cat("\n--- % of websites led by India, by category (top 6) ---\n")
print(head(india_by_cat), n = 6)

# Chi-square test of independence:
# H0: whether a site is US-led is independent of its category.
# Some groups are small, so we use a simulated p-value (more reliable).
set.seed(123)
tab <- table(traffic$category_grouped, traffic$country_1 == "United States")
chi <- chisq.test(tab, simulate.p.value = TRUE, B = 10000)
cramers_v <- sqrt(unname(chi$statistic) / (sum(tab) * (min(dim(tab)) - 1)))
cat("\nChi-square: X2 =", round(unname(chi$statistic), 2),
    "| simulated p-value =", format.pval(chi$p.value, digits = 3),
    "| Cramer's V =", round(cramers_v, 3), "\n")

# Heatmap: % of sites in each category led by each country
# Order categories by their % of US-led sites (highest at the top)
cat_order <- us_by_cat %>% arrange(pct_us_led) %>% pull(category_grouped)
heat_data <- lead_by_cat %>%
  mutate(lead_country = factor(lead_country,
                               levels = c(top_countries, "Other countries")),
         category_grouped = factor(category_grouped, levels = cat_order))
p_heat <- ggplot(heat_data, aes(x = lead_country, y = category_grouped, fill = pct)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = round(pct)), size = 3) +
  scale_fill_gradient(low = "#F7FBFF", high = "#08519C", name = "% of sites") +
  labs(title = "Which country leads each website category",
       subtitle = "Percentage of websites in each category whose #1 audience is the country shown",
       x = "Country with the largest share of traffic", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
ggsave("visualizations/08_heatmap_lead_country_by_category.png", p_heat,
       width = 9, height = 7, dpi = 150)

# ==========================================================
# Q6. Correlations between country shares
# ==========================================================
# Spearman correlation is used because the shares are skewed.
# We do NOT include top5_total_share_pct because it is the sum of the
# five shares, so its correlation with them is built in by definition.
shares <- traffic %>%
  select(`Share 1` = traffic_share_1_pct, `Share 2` = traffic_share_2_pct,
         `Share 3` = traffic_share_3_pct, `Share 4` = traffic_share_4_pct,
         `Share 5` = traffic_share_5_pct)
cor_matrix <- round(cor(shares, method = "spearman"), 2)
cat("\n--- Q6: Spearman correlation matrix ---\n")
print(cor_matrix)

ct <- cor.test(traffic$traffic_share_1_pct, traffic$traffic_share_2_pct,
               method = "spearman", exact = FALSE)
cat("\nShare 1 vs Share 2: rho =", round(unname(ct$estimate), 2),
    "| p-value =", format.pval(ct$p.value, digits = 3), "\n")

cor_long <- as.data.frame(as.table(cor_matrix))
p_cor <- ggplot(cor_long, aes(x = Var1, y = Var2, fill = Freq)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = Freq), size = 4) +
  scale_fill_gradient2(low = "#B2182B", mid = "white", high = "#2166AC",
                       midpoint = 0, limits = c(-1, 1), name = "Spearman\ncorrelation") +
  labs(title = "Correlation between the traffic shares of the five countries",
       subtitle = "Spearman correlation across 998 websites",
       x = NULL, y = NULL) +
  theme_minimal(base_size = 12)
ggsave("visualizations/09_correlation_shares.png", p_cor,
       width = 7, height = 5.5, dpi = 150)

cat("\nCharts saved in visualizations/\n")
