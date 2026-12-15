# Gender Employment Gap in Europe: A Statistical and Econometric Analysis

## Project Overview

This project investigates gender differences in employment rates across selected European countries between 2009 and 2025.

Using official Eurostat data, the analysis explores employment trends for men and women, compares gender employment gap across countries, and examines how these gaps have evolved over time.

The project applies statistical and econometric methods in R, combining data collection, data cleaning, exploratory analysis, visualization, regression modelling, and model diagnostics.

## Research Questions

- How has the employment rate evolved for men and women over time?
- How does the gender employment gap differ across European countries?
- Has the gender employment gap narrowed over time?
- Are there relevant differences in the evolution of the gap between Italy and the European Union?

## Dataset
The analysis uses the Eurostat dataset Employment and labour force by sex and age (lfsi_emp_a).

The dataset includes:
- Countries and aggregate: Italy, Germany, France, Spain,Sweden, Netherlands and EU27
- Period: 2009-2025
- Age group: 20-64 years
- Indicator: employment rate
- Sex: male and female

The employment gender gap is calculated as:
**Gender Employment Gap = Male Employment Rate - Female Employment Rate**

The gap is expressed in percentage points, a positive value indicates a higher employment rate among men.

**Data Source**: Eurostat - Employment and labour force by sex and age

## Methodology

The project follows a structured statistical workflow:

 1. **Data collection and preparation**
     - Retrieval of official Eurostat data.
     - Data import, cleaning and transformation using R.
 
 2. **Exploratory Data Analysis**
     - Calculation of gender employment gaps.
     - Comparison across countries.
     - Analysis of trends over time.

 3. **Data Visualization**
     - Comparison of Italy and EU employment gaps over time.
     - Cross-country comparison for the latest available year.
     
 4. **Regression Analysis**
     - Linear regression models to investigate time trends.
     - Quadratic regression models to explore potential non-linear patterns.
     - Comparison of model fit using R-squared and AIC.

 5. **Model Diagnostics**
     - Residual analysis and diagnostic plots.
     - Assessment of heteroscedasticity, residual distribution and autocorrelation.
     - Durbin-Watson tests and autocorrelation function (ACF) plots.
     - Newey-West heteroscedasticity and autocorrelation consistent standard errors.


## Preliminary Findings

- The gender employment gap shows a downward linear trend in both Italy and the EU over the period considered.
- For Italy, a quadratic specification provides a better fit than the linear model, suggesting a non-linear trend.
- For the EU aggregate, the linear specification is retained as the more parsimonious model.
- Residual autocorrelation remains an important issue in the selected models, motivating the use of Newey-West standard errors for statistical inference.

These findings are exploratory and should be interpreted with caution, particularly given the limited number of annual observations.


## Repository Structure

gender-employment-gap-europe/
│

├── data/

│   ├── raw/

│   └── processed/

│

├── scripts/

│   ├── 01_data_import.R

│   ├── 02_gender_gap_analysis.R

│   ├── 03_visualization.R

│   ├── 04_regression_models.R

│   └── 05_regression_diagnostics.R

│

├── output/

│   └── figures/

│

├── README.md

└── .gitignore


## How to Run the Project

To reproduce the analysis:
1. Clone or download this repository
2. Open the R project in RStudio
3. Run the scripts in numerical order, starting with 01_data_import.R
4. The scripts perform data retrieval, data preparation, statistical analysis, visualization and regression diagnostics

The data retrieval script requires an internet connection to access Eurostat.


## Tools and Technologies
- R and RStudio
- Tidyverse for data manipulation and visualization
- Git and GitHub for version control
- Linear and quadratic regression
- Econometric model diagnostics
- Newey-West standard errors


## Project Status

**In progress.**

Data collection, data preparation, exploratory analysis, visualizations, regression modelling and diagnostic analysis have been completed. Further work will focus on consolidating the findings and preparing the final report.
