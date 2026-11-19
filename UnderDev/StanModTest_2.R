require(librarian, quietly = TRUE)

shelf(
  tidyverse,
  rstanarm,
  rstan,
  cmdstanr,
  bayesplot,
  tidybayes,
  broom.mixed,
  quiet = TRUE,
  lib = tempdir()
)

set.seed(123)

seaice <- 
  read.csv("https://raw.githubusercontent.com/ourcodingclub/CC-Stan-intro/refs/heads/master/seaice.csv") %>%
  mutate(Decade = as.integer(factor(floor(year / 10) * 10)))

YEAR <- I(seaice$year - 1978)
Decade <- as.integer(factor(floor(seaice$year / 10) * 10))
extS <- seaice$extent_south
y <- seaice$extent_north
N <- length(seaice$year)

stan_data <- list(N = N, 
                  YEAR = YEAR, 
                  Decade = Decade,
                  D = length(unique(Decade)),
                  extS = extS,
                  y = y)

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

stanc("stan_model1.stan")

stan_model1 <- "~/stan_model1.stan"

mod <- cmdstan_model(stan_model1)


fit <- 
  mod$sample(data = stan_data, 
             iter_warmup = 500,
             iter_sampling = 500,
             seed = 112,
             chains = 3, 
             parallel_chains = 3,
             refresh = 100,
             thin = 1)
fit


write("// Stan model for linear mixed model

data {
 int < lower = 1 > N; // Sample size
 vector[N] YEAR; // Predictor
 int < lower = 1 > D; // Number of decades
 array[N] int < lower = 1, upper = D > Decade; // Decade ID
 vector[N] y; // Outcome
}

parameters {
 real alpha; // Intercept
 real beta; // Slope (regression coefficients)
 vector[D] d; // Decade intercepts
 real < lower = 0 > sigma; // Error SD
 real < lower = 0 > sigma_d; // Decade SD
}

model {

 real mu;
 
 // priors 
 d ~ normal(0, sigma_d);
 
 for ( i in 1:N) {
 
  mu = alpha + d[Decade[i]] + beta * YEAR[i];
  y[i] ~ normal(mu , sigma);
 
 }
}

generated quantities {

  array[N] real y_rep;
  
  for ( n in 1:N) {
  
    y_rep[n] = normal_rng(alpha + d[Decade[n]] + beta * YEAR[n], sigma);
  
  }
 
 } // The posterior predictive distribution",

"stan_model2.stan")

stanc("stan_model2.stan")

stan_model2 <- "~/stan_model2.stan"

mod2 <- cmdstan_model(stan_model2)


fit2 <- 
  mod2$sample(data = stan_data, 
             iter_warmup = 500,
             iter_sampling = 500,
             seed = 112,
             chains = 3, 
             parallel_chains = 3,
             refresh = 100,
             thin = 1)
fit2

pp_check(fit2)
