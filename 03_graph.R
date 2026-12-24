# ==============================================================================
# Script : 03_charts.R
# Purpose: Visualise the cleaned World Bank data
# Input  : data/clean/wdi_clean.csv (created by 01_clean_data.R)
# ==============================================================================

# ------------------------------------------------------------------------------
# Step 1: Line chart of unemployment over time
# ------------------------------------------------------------------------------

library(readr)    # read CSV files
library(dplyr)    # filter data
library(ggplot2)  # draw charts

# A window opens: select wdi_clean.csv in the data/clean folder
clean <- read_csv(file.choose())

unemployment_chart <- clean %>%
  filter(!is.na(unemployment_rate)) %>%
  ggplot(aes(x = year, y = unemployment_rate, colour = country)) +
  geom_line(linewidth = 1) +
  labs(
    title   = "Unemployment rate, 1991-2025",
    x       = "Year",
    y       = "% of labour force",
    colour  = "Country",
    caption = "Source: World Bank, World Development Indicators (ILO modelled estimates)"
  ) +
  theme_minimal()

print(unemployment_chart)

# Save the chart as an image for GitHub
dir.create("outputs/charts", recursive = TRUE, showWarnings = FALSE)
ggsave("outputs/charts/unemployment_trend.png", unemployment_chart,
       width = 8, height = 5, dpi = 300, bg = "white")


# ------------------------------------------------------------------------------
# Step 2: Line chart of homicide rate over time
# ------------------------------------------------------------------------------

homicide_chart <- clean %>%
  filter(!is.na(homicide_rate)) %>%
  ggplot(aes(x = year, y = homicide_rate, colour = country)) +
  geom_line(linewidth = 1) +
  geom_point(size = 1.8) +  # dots show the years that really have data
  labs(
    title    = "Intentional homicide rate",
    subtitle = "Dots mark years with data; lines join them across any gaps",
    x        = "Year",
    y        = "Homicides per 100,000 people",
    colour   = "Country",
    caption  = "Source: World Bank, World Development Indicators (UNODC data)"
  ) +
  theme_minimal()

print(homicide_chart)

ggsave("outputs/charts/homicide_trend.png", homicide_chart,
       width = 8, height = 5, dpi = 300, bg = "white")



# ------------------------------------------------------------------------------
# Step 3: Line chart of income inequality (Gini index)
# ------------------------------------------------------------------------------

gini_chart <- clean %>%
  filter(!is.na(gini_index)) %>%
  ggplot(aes(x = year, y = gini_index, colour = country)) +
  geom_line(linewidth = 1) +
  geom_point(size = 1.8) +  # dots show survey years
  labs(
    title    = "Income inequality (Gini index)",
    subtitle = "0 = perfect equality, 100 = perfect inequality; dots mark years with data",
    x        = "Year",
    y        = "Gini index",
    colour   = "Country",
    caption  = "Source: World Bank, Poverty and Inequality Platform"
  ) +
  theme_minimal()

print(gini_chart)

ggsave("outputs/charts/gini_trend.png", gini_chart,
       width = 8, height = 5, dpi = 300, bg = "white")



# ------------------------------------------------------------------------------
# Step 4: Bar chart of the most recent value for each indicator
# ------------------------------------------------------------------------------

library(tidyr)  # reshape data

latest <- clean %>%
  pivot_longer(
    cols      = c(gini_index, homicide_rate, unemployment_rate),
    names_to  = "indicator",
    values_to = "value"
  ) %>%
  filter(!is.na(value)) %>%
  group_by(indicator, country) %>%
  slice_max(year, n = 1) %>%   # newest year with data
  ungroup()

latest_chart <- ggplot(latest, aes(x = country, y = value, fill = country)) +
  geom_col(show.legend = FALSE) +
  # label each bar with its value and year, because the years differ
  geom_text(aes(label = paste0(round(value, 1), "\n(", year, ")")),
            vjust = -0.2, size = 3) +
  # one panel per indicator, each with its own scale
  facet_wrap(~ indicator, scales = "free_y",
             labeller = as_labeller(c(
               gini_index        = "Gini index",
               homicide_rate     = "Homicides per 100,000",
               unemployment_rate = "Unemployment (%)"
             ))) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.2))) +  # room for labels
  labs(
    title   = "Latest available values by country",
    x       = NULL,
    y       = NULL,
    caption = "Source: World Bank, World Development Indicators"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(latest_chart)

ggsave("outputs/charts/latest_comparison.png", latest_chart,
       width = 10, height = 5, dpi = 300, bg = "white")










































































































