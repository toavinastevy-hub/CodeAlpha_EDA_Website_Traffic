# ==========================================================
# CodeAlpha Task 2 - EDA: Global 1000 Websites Traffic
# Script 02: Clean the data
# Input : data/raw/Global_1000_websites_traffic_wide.csv
# Output: data/processed/traffic_clean_wide.csv
# ==========================================================

library(tidyverse)

# ---- 1. Import the raw data (the raw file is never changed) ----
traffic_raw <- read_csv("data/raw/Global_1000_websites_traffic_wide.csv",
                        show_col_types = FALSE)
cat("Rows in raw data:", nrow(traffic_raw), "\n")

# ---- 2. Remove the exact duplicate (Trip.com, ids 608 and 803) ----
# distinct() keeps the first row of any repeated set of values.
# We ignore 'id' because every id is different.
traffic_clean <- traffic_raw %>%
  distinct(across(-id), .keep_all = TRUE)
cat("Rows after removing duplicates:", nrow(traffic_clean), "\n")

# ---- 3. Fix a spelling mistake in a website name ----
# We keep the original name in 'website_original' for transparency.
traffic_clean <- traffic_clean %>%
  mutate(
    website_original = website,
    website = if_else(website == "Whatsaap.com", "Whatsapp.com", website)
  )

# ---- 3b. Remove a conflicting entry for the same website ----
# "Pschologytoday.com" (id 190) is a misspelling of "Psychologytoday.com"
# (id 912). The two rows describe the SAME site but show different data:
# different category (Education vs Health), different top countries, and
# id 190 is the only row whose top-5 shares add up to exactly 100%.
# One website cannot have two different traffic profiles at once, so we keep
# the correctly spelled row (id 912) and remove id 190.
# This is a judgement call and is documented in the report.
traffic_clean <- traffic_clean %>%
  filter(id != 190)

# ---- 4. Convert 'date' from text to a real date ----
# "2026-10" has no day, so we add "-01" (first of the month).
traffic_clean <- traffic_clean %>%
  mutate(date = as.Date(paste0(date, "-01")))

# ---- 5. Flag rows with a possible data problem (we keep them) ----
# The same country listed twice in one row (we keep these rows but flag them)
traffic_clean <- traffic_clean %>%
  rowwise() %>%
  mutate(repeated_country_flag =
           n_distinct(c_across(starts_with("country_"))) < 5) %>%
  ungroup()

# ---- 6. Create new columns we will need for the analysis ----
# rest_of_world_pct : traffic that comes from countries outside the top 5
# category_grouped  : categories with fewer than 10 websites are combined,
#                     because very small groups cannot be compared fairly
traffic_clean <- traffic_clean %>%
  mutate(rest_of_world_pct = round(100 - top5_total_share_pct, 2)) %>%
  add_count(category, name = "category_n") %>%
  mutate(category_grouped = if_else(category_n < 10,
                                    "Other (small categories)",
                                    category)) %>%
  select(-category_n)

# ---- 7. Checks after cleaning ----
cat("\n--- CHECKS ---\n")
cat("Rows:", nrow(traffic_clean), "\n")
cat("Duplicate websites:", sum(duplicated(traffic_clean$website)), "\n")
cat("Missing values:", sum(is.na(traffic_clean)), "\n")
cat("Rows flagged repeated country:", sum(traffic_clean$repeated_country_flag), "\n")
cat("Date range:", format(min(traffic_clean$date)), "to",
    format(max(traffic_clean$date)), "\n")
cat("Negative rest_of_world values:", sum(traffic_clean$rest_of_world_pct < 0), "\n")

traffic_clean %>% count(category_grouped, sort = TRUE) %>% print(n = 30)

# ---- 8. Save the cleaned file ----
write_csv(traffic_clean, "data/processed/traffic_clean_wide.csv")
cat("\nSaved: data/processed/traffic_clean_wide.csv\n")
glimpse(traffic_clean)
