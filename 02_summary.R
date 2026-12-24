# ==============================================================================
# Script : 02_summary.R
# Purpose: Summarise the cleaned World Bank data
# Input  : data/clean/wdi_clean.csv (created by 01_clean_data.R)
# ==============================================================================

# ------------------------------------------------------------------------------
# Step 1: Load packages and the clean data
# ------------------------------------------------------------------------------

library(readr)  # read and write CSV files
library(dplyr)  # summarise data
library(tidyr)  # reshape data

# A window opens: select wdi_clean.csv in the data/clean folder
clean_file <- file.choose()

clean <- read_csv(clean_file)

# Check that the data loaded correctly
dim(clean)
glimpse(clean)

# ------------------------------------------------------------------------------
# Step 2: Summary statistics for each country and indicator
# ------------------------------------------------------------------------------

summary_stats <- clean %>%
  # stack the three indicators so we can summarise them together
  pivot_longer(
    cols      = c(gini_index, homicide_rate, unemployment_rate),
    names_to  = "indicator",
    values_to = "value"
  ) %>%
  filter(!is.na(value)) %>%       # use only years that have data
  group_by(indicator, country) %>%
  summarise(
    years   = n(),                # number of years with data
    average = round(mean(value), 1),
    median  = round(median(value), 1),
    minimum = round(min(value), 1),
    maximum = round(max(value), 1),
    .groups = "drop"
  )

print(summary_stats, n = Inf)


# ------------------------------------------------------------------------------
# Step 3: Most recent value for each country and indicator
# ------------------------------------------------------------------------------

latest_values <- clean %>%
  pivot_longer(
    cols      = c(gini_index, homicide_rate, unemployment_rate),
    names_to  = "indicator",
    values_to = "value"
  ) %>%
  filter(!is.na(value)) %>%
  group_by(indicator, country) %>%
  slice_max(year, n = 1) %>%   # keep the newest year that has data
  ungroup() %>%
  select(indicator, country, year, value)

print(latest_values, n = Inf)

# Save both summary tables
dir.create("outputs", showWarnings = FALSE)
write_csv(summary_stats, "outputs/summary_stats.csv")
write_csv(latest_values, "outputs/latest_values.csv")

list.files("outputs")
















































































































