#--------------------------------------------------------------------
# PROJECT: Gender Employment Gap in Europe
# SCRIPT: 04_regression_models.R
# PURPOSE: Estimate linear time trends in gender employment gaps
#------------------------------------------------------------------

#Load packages
library(tidyverse)
library(here)
library(broom)


#Import data produced by script 02
gender_gap <- read_csv(
  here("data", "processed", "gender_gap.csv"),
  show_col_types = FALSE
)


#Prepare data
regression_data <- gender_gap %>%
  filter(!is.na(gender_gap_pp)) %>%
  mutate(year_centred = time - 2009)


#Estimate a separate linear regression for each area
trend_results <- regression_data %>%
  group_by(geo) %>%
  group_modify(~ {
    model <- lm(
      gender_gap_pp  ~ year_centred,
      data = .x
    )
    broom::tidy(
      model, conf.int = TRUE
    ) %>%
      filter(term == "year_centred") %>%
      mutate(
        r_squared = summary(model)$r.squared,
        observations = nrow(.x)
      )
  }) %>%
  ungroup() %>%
  select(
    geo,
    estimate,
    std.error,
    statistic,
    p.value,
    conf.low,
    conf.high,
    r_squared,
    observations
  ) %>% 
  arrange(estimate)

#Regression results
print(trend_results)

#Add geographical names
trend_results <- trend_results %>%
  mutate(
    country = recode(
      geo,
      "IT"="Italy",
      "DE"="Germany",
      "FR"="France",
      "ES"="Spain",
      "SE"="Sweden",
      "NL"="Netherlands",
      "EU27_2020"="European Union"
    )
  )


#Save results
write_csv(
  trend_results,
  here("data", "processed", "regression_trend_results.csv")
  )


#Create a plot of estimated annual trends
plot_trends <- ggplot(
  trend_results,
  aes(
    x=reorder(country, estimate),
    y=estimate
  )
) +
  geom_col()+
  geom_hline(
    yintercept = 0,
    linetype = "dashed"
  ) + 
  coord_flip() +
  labs(
    title = "Estimated annual trend in gender employment gap",
    subtitle = "Country-specific linear regression, 2009-2025",
    x=NULL,
    y= "Estimated change per year (percentage points)",
    caption = "Source: Eurostat, dataset lfsi_emp_a"
  ) +
  theme_minimal()

#View the plot
print(plot_trends)

#Save regression plot
ggsave(
  filename = here("output", "figures", "gender_gap_regression.png"),
  plot = plot_trends,
  width = 10,
  height = 6,
  dpi = 300
  )

