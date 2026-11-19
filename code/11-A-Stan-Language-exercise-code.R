#### Stan language exercise


# Load packages
require(librarian, quietly = TRUE)
shelf(
  tidyverse,
  cmdstanr,
  bayesplot,
  tidybayes,
  quiet = TRUE,
  lib = tempdir()
)

set.seed(123)

# Load ice data
seaice <- 
  read.csv("https://raw.githubusercontent.com/ourcodingclub/CC-Stan-intro/refs/heads/master/seaice.csv") %>%
  mutate(Decade = as.integer(factor(floor(year / 10) * 10)))

### Challenge #1: 

# Create data for Stan. Stan requires a named list of all data you'll use! Look
# through the Stan model below and decide what data you need to create.

# Simple linear regression model
write("// Stan model for simple linear regression

data {
 int < lower = 1 > N; // Sample size
 vector[N] YEAR; // Predictor
 vector[N] y; // Outcome
}

parameters {
 real alpha; // Intercept
 real beta; // Slope (regression coefficients)
 real < lower = 0 > sigma; // Error SD
}

model {
 y ~ normal(alpha + YEAR * beta , sigma);
}

generated quantities {
} // The posterior predictive distribution",

"stan_model1.stan")

# Check model
stanc("stan_model1.stan")

# Path
stan_model1 <- "~/stan_model1.stan"

# Compile the model
mod <- cmdstan_model(stan_model1)

# Fit the model
fit <- 
  mod$sample(data = stan_data, 
             iter_warmup = 500,
             iter_sampling = 500,
             seed = 112,
             chains = 3, 
             parallel_chains = 3,
             refresh = 100,
             thin = 1)

# Check summary
fit

#=============================================================================
## Linear mixed model with Stan 

### Challenge #2: 

# Write a Stan model using the same data but for a linear mixed model (only
# random intercept). Create a "Decade" variable from 'year' and let it be your
# grouping variable.



