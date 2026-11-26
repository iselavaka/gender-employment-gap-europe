# ============================================================
# PROJECT: Gender Employment Gap in Europe
# SCRIPT: 01_data_import.R
# PURPOSE: Download and prepare Eurostat employment data
# ============================================================

#Load packages
library(eurostat)
library(tidyverse)
library(janitor)
library(here)


#Define countries and years
countries <- c(
  "IT", #italy
  "DE", #germany
  "FR", #france
  "ES", #spain
  "SE", #sweden
  "NL", #netherlands
  "EU27_2020" #european union
)

years <- 2009:2025


#Download data from Eurostat
employment_raw <- get_eurostat(
  id = "lfsi_emp_a",
  filters = list(
    geo = countries,
    sex = c("M", "F"),
    age = "Y20-64",
    unit = "PC_POP",
    indic_em = "EMP_LFS",
    freq = "A",
    time = years
  ),
  time_format = "num"
)


#Inspect downloaded data
glimpse (employment_raw)
head(employment_raw)
summary(employment_raw)


#Clean column names
employment <- employment_raw %>%
  clean_names()


#Create project folders if they do not exist
dir.create(here("data", "raw"),
           recursive = TRUE,
           showWarnings = FALSE)

dir.create(here("data", "processed"),
           recursive = TRUE,
           showWarnings = FALSE)


#Save original and cleaned data
write.csv(
  employment_raw,
  here("data", "raw", "employment_raw.csv")
)

write.csv(
  employment,
  here("data", "processed", "employment_data.csv")
)


#Basic checks
cat("Number of observations: ", nrow(employment), "\n")
cat("Number of missing values: ", sum(is.na(employment$values)), "\n")

