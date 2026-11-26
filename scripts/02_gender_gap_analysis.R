# ============================================================
# PROJECT: Gender Employment Gap in Europe
# SCRIPT: 02_gender_gap_analysis.R
# PURPOSE: Calculate and explore the gender employment gap
# ============================================================

#Load packages
library(tidyverse)
library(here)


#Import processed data
employment <- read_csv(
  here("data", "processed", "employment_data.csv"),
  show_col_types = FALSE
)


#Check data
glimpse(employment)

#Check which sex categories are present
print(unique(employment$sex))

#Check for duplicate country-year-sex observations
duplicates <- employment %>%
  count(geo, time, sex, values) %>%
  filter(n>1)
print(duplicates)


#Reshape data: one row per country and year
employment_wide <- employment %>%
  select(geo, time, sex, values) %>%
  pivot_wider(
    names_from = sex,
    values_from = values,
    names_prefix = "sex_"
  )
print(employment_wide) 


#Calculate the gender employment gap
gender_gap <- employment_wide %>%
  mutate(
    gender_gap_pp = sex_M - sex_F
  ) %>%
  arrange(geo, time)
print(head(gender_gap, 10))


#Count missing values
missing_values <- gender_gap %>%
  summarise(
    missing_male = sum(is.na(sex_M)),
    missing_female = sum(is.na(sex_F)),
    missing_gap = sum(is.na(gender_gap_pp))
  )
print(missing_values)


#Calculate average gap by country
country_summary <- gender_gap %>%
  group_by(geo) %>%
  summarise(
    mean_gap_pp = mean(gender_gap_pp, na.rm = TRUE),
    min_gap_pp = min(gender_gap_pp, na.rm = TRUE),
    max_gap_pp = max(gender_gap_pp, na.rm = TRUE),
    observations = sum(!is.na(gender_gap_pp)),
    .groups = "drop"
  ) %>%
  arrange(desc(mean_gap_pp))
print(country_summary)


#Calculate the latest available gap by country
latest_gap <- gender_gap %>% 
  filter(!is.na(gender_gap_pp)) %>%
  group_by(geo) %>%
  filter(time == max(time)) %>%
  ungroup() %>%
  select(geo, time, sex_M, sex_F, gender_gap_pp)
print(latest_gap)


#Save results
write.csv(
  gender_gap,
  here("data", "processed", "gender_gap.csv")
)

write.csv(
  country_summary,
  here("data", "processed", "country_summary.csv")
)

write.csv(
  latest_gap,
  here("data", "processed", "latest_gap.csv")
)

