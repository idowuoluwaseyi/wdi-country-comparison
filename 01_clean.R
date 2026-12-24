# ==============================================================================
# Script : 01_clean_data.R
# Project: Inequality, Unemployment and Homicide: A Four-Country Comparison
# Purpose: Clean and reshape a World Bank data export into analysis-ready files
#
# Data   : World Development Indicators, World Bank (CC BY 4.0)
#          Export marked "Last Updated: 12/16/2026"
# Scope  : Nigeria, Norway, South Africa, Sweden; 1980-2025
#
# Input  : data/raw/P_Data_Extract_From_World_Development_Indicators.xlsx
# Output : data/clean/wdi_clean.csv       (one row per country and year)
#          data/clean/missing_report.csv  (data coverage per indicator)
#
# How to run: open the project folder in RStudio (.Rproj file), then click Source
# Packages  : install.packages(c("readxl", "dplyr", "tidyr", "readr", "stringr"))
# ==============================================================================


# 0. Setup ---------------------------------------------------------------------

library(readxl)   # read Excel files
library(dplyr)    # filter, transform and summarise data
library(tidyr)    # reshape data
library(readr)    # write CSV files
library(stringr)  # work with text



# A window opens: select the World Bank Excel file
# (P_Data_Extract_From_World_Development_Indicators.xlsx)
input_file <- file.choose()



# Confirm which file was selected
basename(input_file)

# See the sheet names in the file
excel_sheets(input_file)


# ------------------------------------------------------------------------------
# Step 2: Import the data
# ------------------------------------------------------------------------------

# The World Bank uses ".." for missing values, so we read them as NA
raw <- read_excel(input_file, sheet = "Data", na = c("", ".."))

# Check the size: rows, then columns
dim(raw)

# Look at the first four columns, including the bottom rows
print(raw[, 1:4], n = Inf)

# Open the full table in a viewer
View(raw)



# ------------------------------------------------------------------------------
# Step 3: Remove empty rows and source notes
# ------------------------------------------------------------------------------

library(dplyr)

data_rows <- raw %>%
  filter(!is.na(`Series Code`))

dim(data_rows)


# Real data rows have a series code; empty rows and footer notes do not
data_rows <- raw %>%
  filter(!is.na(`Series Code`))

# Check the new size
dim(data_rows)

# Confirm the countries and indicators that remain
unique(data_rows$`Country Name`)
unique(data_rows$`Series Name`)




# ------------------------------------------------------------------------------
# Step 4: Reshape from wide format to long format
# ------------------------------------------------------------------------------

long <- data_rows %>%
  pivot_longer(
    cols      = matches("\\[YR\\d{4}\\]"),  # all year columns
    names_to  = "year",
    values_to = "value"
  ) %>%
  mutate(
    year  = as.integer(str_sub(year, 1, 4)),  # "1980 [YR1980]" becomes 1980
    value = as.numeric(value)                 # make sure values are numbers
  )

# Check the result
dim(long)
head(long)
range(long$year)


# ------------------------------------------------------------------------------
# Step 5: Rename indicators and columns
# ------------------------------------------------------------------------------

long <- long %>%
  mutate(
    # Replace World Bank codes with short, readable names
    indicator = recode(`Series Code`,
                       "SI.POV.GINI"    = "gini_index",        # 0 = equality, 100 = inequality
                       "VC.IHR.PSRC.P5" = "homicide_rate",     # per 100,000 people
                       "SL.UEM.TOTL.ZS" = "unemployment_rate"  # % of labour force (ILO estimate)
    )
  ) %>%
  # Keep only the columns we need, with simpler names
  select(country      = `Country Name`,
         country_code = `Country Code`,
         year, indicator, value)

# Check the result
head(long)
count(long, indicator)


# ------------------------------------------------------------------------------
# Step 6: Arrange into one row per country and year
# ------------------------------------------------------------------------------

clean <- long %>%
  pivot_wider(names_from = indicator, values_from = value) %>%
  arrange(country, year)  # sort by country, then by year

# Check the result
dim(clean)
head(clean)
View(clean)


# ------------------------------------------------------------------------------
# Step 7: Quality checks
# ------------------------------------------------------------------------------

# R stops with an error if any of these conditions is false
stopifnot(
  # each country and year appears only once
  nrow(distinct(clean, country, year)) == nrow(clean),
  # values fall within possible ranges
  all(between(clean$gini_index, 0, 100), na.rm = TRUE),
  all(between(clean$unemployment_rate, 0, 100), na.rm = TRUE),
  all(clean$homicide_rate >= 0, na.rm = TRUE)
)
message("All quality checks passed")

# Lowest and highest values, to spot anything unusual
summary(clean[, c("gini_index", "homicide_rate", "unemployment_rate")])


getwd()


# ------------------------------------------------------------------------------
# Step 8: Report missing data and save the clean files
# ------------------------------------------------------------------------------

# How many years of data each country has for each indicator
missing_report <- long %>%
  group_by(country, indicator) %>%
  summarise(
    years_available = sum(!is.na(value)),
    years_missing   = sum(is.na(value)),
    first_year      = min(year[!is.na(value)]),
    last_year       = max(year[!is.na(value)]),
    .groups         = "drop"
  )

print(missing_report, n = Inf)

# Create the output folder and save both tables
dir.create("data/clean", recursive = TRUE, showWarnings = FALSE)
write_csv(clean, "data/clean/wdi_clean.csv")
write_csv(missing_report, "data/clean/missing_report.csv")

list.files("data/clean")


































