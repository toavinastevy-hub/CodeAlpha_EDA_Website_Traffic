# ==========================================================
# CodeAlpha Task 2 - EDA: Global 1000 Websites Traffic
# Script 00: Run the whole analysis from start to finish
# ----------------------------------------------------------
# HOW TO USE:
# 1. Open the RStudio project (the .Rproj file) so that the working
#    directory is the project's main folder.
# 2. Run this script (Source button). It runs scripts 01 to 05 in order
#    and saves the printed results in reports/results/.
# Required packages: tidyverse, psych
#   install.packages(c("tidyverse", "psych"))
# ==========================================================

if (!file.exists("data/raw/Global_1000_websites_traffic_wide.csv")) {
  stop("Raw data not found. Open the project folder as an RStudio Project ",
       "and check that data/raw/Global_1000_websites_traffic_wide.csv exists.")
}

dir.create("reports/results", showWarnings = FALSE, recursive = TRUE)
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
dir.create("visualizations", showWarnings = FALSE)

scripts <- c("01_import_and_inspect.R",
             "02_clean_data.R",
             "03_descriptive_stats.R",
             "04_country_and_category_analysis.R",
             "05_relationships_and_hypotheses.R")

for (s in scripts) {
  message("Running ", s, " ...")
  out_file <- file.path("reports/results",
                        paste0(tools::file_path_sans_ext(s), "_output.txt"))
  sink(out_file)                                   # send printed output to a file
  tryCatch(source(file.path("scripts", s), echo = FALSE, print.eval = TRUE),
           finally = sink())                       # always switch printing back on
}

# Save the R version and package versions for reproducibility
writeLines(capture.output(sessionInfo()), "reports/results/session_info.txt")
message("Done. Results are in reports/results/ and charts in visualizations/")
