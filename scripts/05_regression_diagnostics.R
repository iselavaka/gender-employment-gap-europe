#----------------------------------------------------------
# PROJECT: Gender Employment Gap in Europe
# SCRIPT: 05_regression_diagnostics.R 
#----------------------------------------------------------

#Load packages
library(tidyverse)
library(here)
library(lmtest)
library(sandwich)

#Import data
gender_gap <- read_csv(
  here("data", "processed", "gender_gap.csv"),
  show_col_types = FALSE
)


#Select Italy and European Union
diagnostic_data <- gender_gap %>%
  filter(geo%in% c("IT", "EU27_2020")) %>%
  mutate(year_centred = time - 2009)


#Estimate models
model_it <- lm(
  gender_gap_pp ~ year_centred,
  data = filter(diagnostic_data, geo == "IT")
)

model_eu <- lm(
  gender_gap_pp ~ year_centred,
  data = filter(diagnostic_data, geo == "EU27_2020")
)


#Diagnostic plots - Italy
png(
  filename = here("output", "figures", "diagnostics_italy.png"),
  width = 1200,
  height = 900,
  res = 150
)

par(mfrow = c(2, 2))
plot(model_it)

dev.off()


#Diagnostic plot - EU
png(
  filename = here("output", "figures", "diagnostics_eu.png"),
  width = 1200,
  height = 900,
  res = 150
)

par(mfrow = c(2, 2))
plot(model_eu)

dev.off()


#Reset plot layout
par(mfrow = c(1, 1))


#Model summaries
summary(model_it)      #for italy
summary(model_eu)      #for eu

#Save results
linear_model_res <- bind_rows(broom::glance(model_it)%>%
                                mutate(country = "Italy"),
                              broom::glance(model_eu)%>%
                                mutate(country = "EU"))
write_csv(linear_model_res, 
          here("data", "processed", "linear_model_results.csv"))


#Since the dataset consists of annual observations,consecutive regression errors 
#may be correlated over time. This would violate the independence assumption of 
#the classical linear regression model. 
#The Durbin-Watson test is used to investigate the presence of first-order 
#autocorrelation in the regression residuals.
#Residual plots over time are also examined to identify possible temporal patterns.

#Durbib-Watson test for Italy
dw_it <- dwtest(model_it)
print(dw_it)

#Durbin-Watson test for EU
dw_eu <- dwtest(model_eu)
print(dw_eu)

#Save Durbin-Watson test results
dw_results <- tibble(
  country = c("Italy", "EU"),
  statistic = c(unname(dw_it$statistic), unname(dw_eu$statistic)),
  p_value = c(dw_it$p.value, dw_eu$p.value)
)
  
write_csv(
  dw_results,
  here("data", "processed", "durbin_watson_results.csv")
)


#Residual over time for Italy
italy_residuals <- data.frame(
  year = filter(diagnostic_data, geo == "IT")$time,
  residuals = residuals(model_it)
)

plot_res_it <- ggplot(italy_residuals, aes(x=year, y=residuals ))+
  geom_line()+
  geom_point()+
  geom_hline(yintercept = 0, linetype = "dashed")+
  labs(
    title = "Regression residuals over time - Italy",
    x = "Year",
    y = "Residuals"
  )+
  theme_minimal()

ggsave(
  filename = here("output", "figures", "residuals_oves_time_italy.png"),
  plot = plot_res_it,
  width = 10,
  height = 6,
  dpi = 300
)


#Residuals over time for European Union
eu_residuals <- data.frame(
  year = filter(diagnostic_data, geo=="EU27_2020")$time,
  residuals = residuals(model_eu)
)

plot_res_eu <- ggplot(eu_residuals, aes(x=year, y=residuals))+
  geom_line()+
  geom_point()+
  geom_hline(yintercept = 0, linetype = "dashed")+
  labs(
    title = "Regression residuals over time - EU",
    x = "Year",
    y = "Residuals"
  )+
  theme_minimal()

ggsave(
  filename = here("output", "figures", "residuals_over_time_eu.png"),
  plot = plot_res_eu,
  width = 10,
  height = 6,
  dpi = 300
)


#The Durbin-Watson test indicated evidence of first-order autocorrelation in both models.
#The ACF plots are used to examine the correlation between residuals ad different time 
#lags and to investigate the temporal dependence structure.

#Autocorrelation function - Italy
png(
  here("output", "figures", "acf_italy.png"),
  width = 1000,
  height = 700
)
acf_it <-acf(residuals(model_it), main = "ACF of Residuals- Italy")
dev.off()

#Autocorrelation function - European Union
png(
  here("output", "figures", "acf_eu.png"),
  width = 1000,
  height = 700
)
acf_eu<- acf(residuals(model_eu), main = "ACF of Residuals - European Union")
dev.off()


#The ACF plots show significant positive autocorrelation at lag 1 for both Italy and EU.
#This finding is consistent with the Durbin-Watson test results and suggest temporal
#dependence in the regression residuals.
#Higher-order autocorrelations are interpreted cautiously due to the limited sample size.


#Newey-West, robust standard errors
#Italy
nw_ita <- coeftest(
  model_it, 
  vcov. = NeweyWest(model_it, lag=1, prewhite=FALSE, adjust=TRUE)
)
print(nw_ita)

#European Union
nw_eu <- coeftest(
  model_eu,
  vcov. = NeweyWest(model_eu, lag=1, prewhite=FALSE, adjust=TRUE)
)
print(nw_eu)

#Save Newey-West test results
nw_results <-data.frame(
  country = rep(c("Italy", "EU"), each = 2),
  term = c(rownames(nw_ita), rownames(nw_eu)),
  estimate = c(nw_ita[, 1], nw_eu[, 1]),
  std_error = c(nw_ita[, 2], nw_eu[, 2]),
  t_value = c(nw_ita[, 3], nw_eu[, 3]),
  p_value = c(nw_ita[, 4], nw_eu[, 4])
)

write_csv(nw_results, here("data", "processed", "newey_west_results.csv"))


#Quadratic trend model - italy
model_it_quad <- lm(
  gender_gap_pp ~ year_centred + 
    I(year_centred^2),
  data = filter(diagnostic_data, geo=="IT")
)

#Quadratic trend model - european union
model_eu_quad <- lm(
  gender_gap_pp ~ year_centred +
    I(year_centred^2),
  data = filter(diagnostic_data, geo=="EU27_2020")
)

#Model summaries
summary(model_it_quad)
summary(model_eu_quad)

#Save results for quadratic model
quadratic_model_res <- bind_rows(
  broom::glance(model_it_quad) %>%
    mutate(country = "Italy"),
  broom::glance(model_eu_quad)%>%
    mutate(country = "EU")
)
write_csv(quadratic_model_res,
          here("data", "processed", "quadratic_model_results.csv"))


#Diagnostic plot - Italy
png(
  filename = here("output", "figures", "diagnostics_quad_mod_it.png"),
  width = 1200,
  height = 900,
  res = 150
)
par(mfrow = c(2, 2))
plot(model_it_quad)
dev.off()

#Diagnostic plot - European Union
png(
  filename = here("output", "figures", "diagnostics_quad_mod_eu.png"),
  width = 1200,
  height = 900,
  res = 150
)
par(mfrow = c(2, 2))
plot(model_eu_quad)
dev.off()

par(mfrow = c(1, 1))


#Newey-West standard errors for quadratic models
#Italy
nw_ita_quad <- coeftest(
  model_it_quad, 
  vcov.= NeweyWest(model_it_quad, lag=1, prewhite = FALSE, adjust = TRUE)
)
print(nw_ita_quad)

#European Union
nw_eu_quad <- coeftest(
model_eu_quad, 
vcov.= NeweyWest(model_it_quad, lag=1, prewhite = FALSE, adjust = TRUE)
)
print(nw_eu_quad)

#Save Newey-West results
nw_results_quad <- data.frame(
  country = rep(c("Italy", "EU"), each=3),
  term = c(rownames(nw_ita_quad), rownames(nw_eu_quad)),
  estimate = c(nw_ita_quad[, 1], nw_eu_quad[, 1]),
  std_error = c(nw_ita_quad[, 2], nw_eu_quad[, 2]),
  t_value = c(nw_ita_quad[, 3], nw_eu_quad[, 3]),
  p_value = c(nw_ita_quad[, 4], nw_eu_quad[, 4])
)
write_csv(nw_results_quad, here("data", "processed", "newey_west_results_quadratic.csv"))

#Compare linear and quadratic models
#Italy
comparison_it <- tibble(
  model = c("Linear", "Quadratic"),
  R_squared = c(summary(model_it)$r.squared, summary(model_it_quad)$r.squared),
  Adjusted_R_squared = c(summary(model_it)$adj.r.squared, summary(model_it_quad)$adj.r.squared),
  AIC = c(AIC(model_it), AIC(model_it_quad))
)
print(comparison_it)

#European Union
comparison_eu <- tibble(
  model = c("Linear", "Quadratic"),
  R_squared = c(summary(model_eu)$r.squared, summary(model_eu_quad)$r.squared),
  Adjusted_R_squared = c(summary(model_eu)$adj.r.squared, summary(model_eu_quad)$adj.r.squared),
  AIC = c(AIC(model_eu), AIC(model_eu_quad))
)
print(comparison_eu)

#Save results of comparisons
write_csv(comparison_it, here("data", "processed", "model_comparison_italy.csv")) 
write_csv(comparison_eu, here("data", "processed", "model_comparison_eu.csv"))


#Durbin-Watson test are used to assess first-order autocorrelation in the residuals
#of the selected regression models.
#Quadratic model for Italy
dw_it_quad <- dwtest(model_it_quad)
print(dw_it_quad)

#Linear model for European Union, perviously estimated
print(dw_eu)

#Save Durbin-Watson test results for selected models 
dw_selected_results <- tibble(
  country=c("Italy", "EU"),
  model=c("Quadratic", "Linear"),
  statistic=c(unname(dw_it_quad$statistic), unname(dw_eu$statistic)),
  p_value=c(dw_it_quad$p.value, dw_eu$p.value)
)
write_csv(dw_selected_results,
          here("data", "processed", "durbin_watson_selected_models.csv"))

#Both selected models show significant positive first-order autocorrelation in the residuals,
#as indicated by the Durbin-Watson tests (p<0.05)

#ACF plots are used to examine the autocorrelation structure of the residuals of the selected
#regression models. The analysis focuses on the first-order autocorrelation and on whether
#significant autocorrelation remains.
#Autocorrelation function for quadratic model Italy
png(
  here("output", "figures", "acf_italy_quadratic.png"),
  width = 1000,
  height = 700
)
acf_it_quad <- acf(residuals(model_it_quad), main = "ACF of Residuals for quadratic model - Italy")
dev.off()

#The ACF plot shows significant positive autocorrelation at Lag1, indicating that first-order autocorrelation 
#persists in the residuals of quadratic model. This is consistent with the Durbin-Watson test results.
#The remaining autocorrelations are mostly within the approximate 95% confidence bounds.







