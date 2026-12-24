# Inequality, Unemployment and Homicide: A Four-Country Comparison in R

## Overview
This project cleans, summarises and visualises World Bank data for
Nigeria, Norway, South Africa and Sweden (1980-2025).

## Data
World Development Indicators, World Bank (CC BY 4.0), last updated 12/16/2026.
- Gini index (income inequality)
- Intentional homicides per 100,000 people
- Unemployment, % of labour force (ILO modelled estimate)

## Key findings
- South Africa has the highest latest values on all three indicators:
  Gini 54.1 (2022), homicide rate 43.7 (2022), unemployment 32.4% (2025).
- South Africa's homicide rate fell from 59.0 (1994) to a low of 29.3,
  then rose to 43.7 (2022).
- Norway and Sweden have much lower inequality and homicide rates than
  South Africa and Nigeria in the latest data.
- Sweden's latest unemployment (8.7%) is higher than Norway's (4.6%)
  and Nigeria's (3.1%).

![Unemployment](outputs/charts/unemployment_trend.png)
![Homicide rate](outputs/charts/homicide_trend.png)
![Gini index](outputs/charts/gini_trend.png)
![Latest values](outputs/charts/latest_comparison.png)

## Limitations
- Coverage differs widely: Nigeria has only 3 years of homicide data.
- Gini surveys measure income or consumption, so comparisons are approximate.
- Unemployment figures are modelled estimates. A low rate does not by itself
  mean good job quality.
- This is a descriptive comparison and does not show cause and effect.

## How to reproduce
1. Install R and RStudio.
2. Run `install.packages(c("readxl","dplyr","tidyr","readr","stringr","ggplot2"))`
3. Open the `.Rproj` file.
4. Run the scripts in `scripts/` in order (01, 02, 03).
5. When prompted, select:
   - script 01: the Excel file in `data/raw`
   - scripts 02 and 03: `data/clean/wdi_clean.csv`

## Tools
R, RStudio, dplyr, tidyr, readr, stringr, readxl, ggplot2

## Licence
Code: MIT. Data: World Bank, CC BY 4.0.


























































