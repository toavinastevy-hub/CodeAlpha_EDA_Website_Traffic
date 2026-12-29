# ==========================================================
# CodeAlpha Task 2 - EDA: Global 1000 Websites Traffic
# Script 01: Import and inspect the raw data
# ==========================================================

# ---- 1. Load packages -------------------------------------
library(tidyverse)   # readr (import), dplyr (data handling), ggplot2 (charts)

# ---- 2. Import the raw data --------------------------------
# The raw file is never edited. Cleaning happens later, on a copy.
traffic_raw <- read_csv("data/raw/Global_1000_websites_traffic_wide.csv")

# ---- 3. Size and structure ---------------------------------
dim(traffic_raw)        # rows and columns
glimpse(traffic_raw)    # column names, types, first values

# ---- 4. Missing values per column ---------------------------
colSums(is.na(traffic_raw))

# ---- 5. Duplicates -------------------------------------------
# 'id' is unique for every row, so we compare websites instead.
sum(duplicated(traffic_raw$website))
traffic_raw %>% filter(website %in% website[duplicated(website)])

# Are there fully identical rows if we ignore 'id'?
sum(duplicated(select(traffic_raw, -id)))

# ---- 6. Categorical variables -------------------------------
traffic_raw %>% count(category, sort = TRUE)
traffic_raw %>% count(date)

# ---- 7. Numeric summary ---------------------------------------
summary(select(traffic_raw, ends_with("_pct")))
