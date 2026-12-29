# ==========================================================
# CodeAlpha Task 2 - EDA: Global 1000 Websites Traffic
# Script 03: Descriptive statistics, distributions, outliers
# Input : data/processed/traffic_clean_wide.csv
# ==========================================================

library(tidyverse)
library(psych)      # describe(): summary statistics including skewness

# ---- 1. Import the cleaned data ---------------------------
traffic <- read_csv("data/processed/traffic_clean_wide.csv",
                    show_col_types = FALSE)

# ---- 2. Reshape from wide to long -------------------------
# Wide: one row per website, 5 pairs of columns.
# Long: one row per website-country pair (5 rows per website).
# Long format makes country-level analysis and charts much easier.
traffic_long <- traffic %>%
  rename(share_1 = traffic_share_1_pct, share_2 = traffic_share_2_pct,
         share_3 = traffic_share_3_pct, share_4 = traffic_share_4_pct,
         share_5 = traffic_share_5_pct) %>%
  pivot_longer(cols = c(starts_with("country_"), starts_with("share_")),
               names_to = c(".value", "rank"),
               names_sep = "_") %>%
  mutate(rank = as.integer(rank))

cat("Long data: ", nrow(traffic_long), "rows (", nrow(traffic), "x 5 )\n")
print(head(select(traffic_long, id, website, category, rank, country, share), 8))

dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
write_csv(traffic_long, "data/processed/traffic_clean_long.csv")

# ---- 3. Descriptive statistics ----------------------------
numeric_vars <- traffic %>%
  select(traffic_share_1_pct, top5_total_share_pct, rest_of_world_pct)

desc_stats <- describe(numeric_vars) %>%
  as.data.frame() %>%
  rownames_to_column("variable") %>%
  select(variable, n, mean, sd, median, min, max, skew, kurtosis) %>%
  mutate(across(where(is.numeric), ~ round(.x, 2)))
print(desc_stats)

# Extra: quartiles and IQR for the three key variables
quartiles <- numeric_vars %>%
  pivot_longer(everything(), names_to = "variable", values_to = "value") %>%
  group_by(variable) %>%
  summarise(q1 = quantile(value, 0.25), median = median(value),
            q3 = quantile(value, 0.75), iqr = IQR(value), .groups = "drop") %>%
  mutate(across(where(is.numeric), ~ round(.x, 2)))
print(quartiles)

# ---- 4. Mean share for each country rank ------------------
rank_summary <- traffic_long %>%
  group_by(rank) %>%
  summarise(mean_share = round(mean(share), 2),
            median_share = round(median(share), 2),
            min_share = min(share), max_share = max(share), .groups = "drop")
print(rank_summary)

# ---- 5. Outliers (IQR rule) -------------------------------
# A value is an outlier if it is more than 1.5 x IQR above Q3
# or below Q1. This is the same rule a boxplot uses.
find_outliers <- function(data, column) {
  q1 <- quantile(data[[column]], 0.25)
  q3 <- quantile(data[[column]], 0.75)
  upper <- q3 + 1.5 * (q3 - q1)
  lower <- q1 - 1.5 * (q3 - q1)
  data %>% filter(.data[[column]] > upper | .data[[column]] < lower) %>%
    mutate(upper_limit = round(upper, 2), lower_limit = round(lower, 2))
}

out_top1 <- find_outliers(traffic, "traffic_share_1_pct")
out_total <- find_outliers(traffic, "top5_total_share_pct")
cat("\nOutliers in top-country share:", nrow(out_top1),
    "| upper limit:", unique(out_top1$upper_limit), "\n")
cat("Outliers in top-5 total share:", nrow(out_total), "\n")

out_top1 %>%
  select(website, category, country_1, traffic_share_1_pct) %>%
  arrange(desc(traffic_share_1_pct)) %>% print(n = 20)

# Outliers in the 2nd-country share (long data, rank 2)
out_rank2 <- find_outliers(filter(traffic_long, rank == 2), "share")
cat("\nOutliers in 2nd-country share:", nrow(out_rank2), "\n")
out_rank2 %>% select(website, category, country, share) %>%
  arrange(desc(share)) %>% print(n = 10)

# ---- 5b. How many websites depend heavily on one country? ----
traffic %>%
  summarise(
    share_over_50 = sum(traffic_share_1_pct >= 50),
    pct_over_50   = round(100 * mean(traffic_share_1_pct >= 50), 1),
    share_over_75 = sum(traffic_share_1_pct >= 75),
    pct_over_75   = round(100 * mean(traffic_share_1_pct >= 75), 1),
    share_under_25 = sum(traffic_share_1_pct < 25),
    pct_under_25   = round(100 * mean(traffic_share_1_pct < 25), 1)
  ) %>% print()

# Number of outliers for every country rank (IQR rule)
traffic_long %>%
  group_by(rank) %>%
  summarise(upper_limit = round(quantile(share, 0.75) +
                                  1.5 * IQR(share), 2),
            n_outliers = sum(share > quantile(share, 0.75) + 1.5 * IQR(share)),
            .groups = "drop") %>% print()

# ---- 6. Visualizations ------------------------------------
dir.create("visualizations", showWarnings = FALSE)

# 6a. Histogram: share of the top country
p1 <- ggplot(traffic, aes(x = traffic_share_1_pct)) +
  geom_histogram(binwidth = 5, fill = "#2C7FB8", colour = "white") +
  geom_vline(aes(xintercept = median(traffic_share_1_pct)),
             colour = "#D95F0E", linewidth = 1) +
  geom_vline(aes(xintercept = mean(traffic_share_1_pct)),
             colour = "#31A354", linewidth = 1, linetype = "dashed") +
  annotate("text", x = median(traffic$traffic_share_1_pct) - 1, y = 125,
           label = "Median", colour = "#D95F0E", hjust = 1, size = 3.5) +
  annotate("text", x = mean(traffic$traffic_share_1_pct) + 1, y = 125,
           label = "Mean", colour = "#31A354", hjust = 0, size = 3.5) +
  labs(title = "A typical website gets about a third of its traffic from one country",
       subtitle = "Distribution of the top country's share of traffic (998 websites)",
       x = "Traffic share of the top country (%)", y = "Number of websites") +
  theme_minimal(base_size = 12)
ggsave("visualizations/01_hist_top_country_share.png", p1,
       width = 8, height = 5, dpi = 150)

# 6b. Histogram: combined share of the top 5 countries
p2 <- ggplot(traffic, aes(x = top5_total_share_pct)) +
  geom_histogram(binwidth = 5, fill = "#756BB1", colour = "white") +
  labs(title = "The top 5 countries account for about 60% of traffic on a typical website",
       subtitle = "Distribution of the combined top-5 share (998 websites)",
       x = "Combined traffic share of the top 5 countries (%)",
       y = "Number of websites") +
  theme_minimal(base_size = 12)
ggsave("visualizations/02_hist_top5_total_share.png", p2,
       width = 8, height = 5, dpi = 150)

# 6c. Boxplot of the share for each country rank
p3 <- ggplot(traffic_long, aes(x = factor(rank), y = share)) +
  geom_boxplot(fill = "#9ECAE1", outlier.colour = "#D95F0E", outlier.alpha = 0.6) +
  labs(title = "Traffic share falls quickly after the first country",
       subtitle = "Share of traffic by country rank (1 = largest audience)",
       x = "Country rank within each website", y = "Traffic share (%)") +
  theme_minimal(base_size = 12)
ggsave("visualizations/03_boxplot_share_by_rank.png", p3,
       width = 8, height = 5, dpi = 150)

cat("\nCharts saved in visualizations/\n")
