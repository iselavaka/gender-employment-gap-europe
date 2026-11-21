#------------------------------------------------------------
# PROJECT: Gender Employment Gap in Europe
# SCRIPT: 03_visualization.R
# PURPOSE: Visualize gender employment differences
#------------------------------------------------------------

#Load packages
library(tidyverse)
library(here)


#Import data
gender_gap <- read_csv(
  here("data", "processed", "gender_gap.csv"),
  show_col_types = FALSE
)

latest_gap <- read_csv(
  here("data", "processed", "latest_gap.csv"),
  show_col_types = FALSE
)


#Create output folder
dir.create(
  here("output", "figures"),
  recursive = TRUE,
  showWarnings = FALSE
)


#-------------------------------------------------------------
#GRAPH 1: Gender employment gap over time
#Italy vs European Union
#-------------------------------------------------------------
gap_italy_eu <- gender_gap %>%
  filter(geo%in% c("IT", "EU27_2020")) %>%
  mutate(
    country = recode(
      geo,
      "IT" = "Italy",
      "EU27_2020" = "European Union"
    )
  ) %>%
  filter(!is.na(gender_gap_pp))

plot_trend <- ggplot(
  gap_italy_eu,
  aes(
    x = time,
    y = gender_gap_pp,
    colour = country,
    group = country
  )
) +
  geom_line(linewidth = 1) +
  geom_point(size = 1.5) +
  labs(
    title = "Gender employment gap over time",
    subtitle = "Italy vs European Union, 2009-2025",
    x = "Year",
    y = "Gender gap (percentage points)",
    color = "Geographical area",
    caption = "Source: Eurostat, dataset lfsi_emp_a"
  ) + 
  scale_x_continuous(
    breaks = seq(2009, 2025, by = 2)
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"), 
    legend.position = "bottom"
  )

print(plot_trend) #display graph 1

#Save graph 1
ggsave(
  filename = here(
    "output", "figures", "gender_gap_italy_vs_eu.png"
  ),
  plot = plot_trend, 
  width = 10,
  height = 6,
  dpi = 300
)


#------------------------------------------------
# GRAPH 2: Latest gender gap by country
#------------------------------------------------

latest_gap_plot_data <- latest_gap %>%
  mutate(
    country = recode(
      geo,
      "IT" = "Italy",
      "DE" = "Germany",
      "FR" = "France",
      "ES" = "Spain",
      "SE" = "Sweden",
      "NL" = "Netherlands",
      "EU27_2020" = "European Union"
    )
  ) %>%
  filter(!is.na(gender_gap_pp)) %>%
  mutate(
    country = fct_reorder(country, gender_gap_pp)
  )

plot_countries <- ggplot(
  latest_gap_plot_data,
  aes(
    x = country,
    y = gender_gap_pp
  )
) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Gender employment gap by Country",
    subtitle = "Latest available year",
    x = "Country",
    y = "Gender gap (percentage points)",
    caption = "Source: Eurostat, dataset lfsi_emp_a"
  ) + 
  theme_minimal() + 
  theme(
    plot.title = element_text(face = "bold")
  )

print(plot_countries) #display graph 2


#Save graph 2
ggsave(
  filename = here(
    "output", "figures", "gender_gap_country_comparison.png"
  ),
  plot = plot_countries,
  width = 10,
  height = 6,
  dpi  = 300
)

