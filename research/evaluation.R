# Independent synthetic experiment; all returns and indicators are fictitious.

synthetic_monthly <- function(n = 180L, seed = 42L) {
  stopifnot(length(n) == 1L, is.finite(n), n == as.integer(n), n >= 4L)
  set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion",
           sample.kind = "Rejection")
  interest <- inflation <- gdp <- returns <- numeric(n)
  interest[1] <- 4
  inflation[1] <- 3
  gdp[1] <- 2
  for (i in 2:n) {
    interest[i] <- 4 + 0.8 * (interest[i - 1] - 4) + rnorm(1, sd = 0.3)
    inflation[i] <- 3 + 0.7 * (inflation[i - 1] - 3) + rnorm(1, sd = 0.5)
    gdp[i] <- 2 + 0.6 * (gdp[i - 1] - 2) + rnorm(1, sd = 0.7)
  }
  returns[1:3] <- rnorm(3, sd = 1.5)
  for (i in 4:n) {
    # The simulated signal depends only on previously available macro data.
    returns[i] <- 0.3 + 0.25 * returns[i - 1] -
      0.5 * (interest[i - 1] - 4) - 0.7 * (inflation[i - 2] - 3) +
      0.6 * (gdp[i - 3] - 2) + rnorm(1, sd = 1.5)
  }
  data.frame(month = seq(as.Date("2010-01-01"), by = "month", length.out = n),
             return_pct = returns, interest_pct = interest,
             inflation_pct = inflation, gdp_growth_pct = gdp)
}

build_design <- function(data) {
  required <- c("month", "return_pct", "interest_pct", "inflation_pct",
                "gdp_growth_pct")
  if (!is.data.frame(data) || !all(required %in% names(data)) ||
      nrow(data) < 4L || !inherits(data$month, "Date") ||
      anyNA(data$month)) {
    stop("Expected at least four complete monthly observations")
  }
  expected <- seq(data$month[1], by = "month", length.out = nrow(data))
  if (any(format(data$month, "%d") != "01") || !identical(data$month, expected)) {
    stop("Months must be consecutive, unique, ordered first-of-month dates")
  }
  for (column in required[-1]) {
    if (!is.numeric(data[[column]]) || any(!is.finite(data[[column]]))) {
      stop(paste("Non-finite or non-numeric column:", column))
    }
  }

  target <- 4:nrow(data)
  origin <- target - 1L
  # Forecast at the end of the origin month. The synthetic release assumptions
  # are interest: same month, inflation: one month, GDP growth: two months.
  data.frame(
    target_month = data$month[target],
    origin_month = data$month[origin],
    interest_reference = data$month[origin],
    inflation_reference = data$month[origin - 1L],
    gdp_reference = data$month[origin - 2L],
    actual = data$return_pct[target],
    lag_return = data$return_pct[origin],
    interest = data$interest_pct[origin],
    inflation = data$inflation_pct[origin - 1L],
    gdp = data$gdp_growth_pct[origin - 2L]
  )
}

walk_forward <- function(data, min_train = 96L) {
  design <- build_design(data)
  if (length(min_train) != 1L || !is.numeric(min_train) ||
      !is.finite(min_train) || min_train != floor(min_train) ||
      min_train < 12L || min_train >= nrow(design)) {
    stop("min_train must be an integer >= 12 leaving at least one test row")
  }
  predictions <- vector("list", nrow(design) - min_train)
  for (i in seq.int(min_train + 1L, nrow(design))) {
    training <- design[seq_len(i - 1L), , drop = FALSE]
    next_row <- design[i, , drop = FALSE]
    # Fit anew per origin. Neither the target nor later macro releases enter fit.
    simple <- lm(actual ~ lag_return, data = training)
    macro <- lm(actual ~ lag_return + interest + inflation + gdp,
                data = training)
    if (simple$rank != 2L || macro$rank != 5L) {
      stop("Rank-deficient training fold; macro or return regressors are collinear")
    }
    predictions[[i - min_train]] <- data.frame(
      target_month = next_row$target_month,
      origin_month = next_row$origin_month,
      train_end = tail(training$target_month, 1),
      training_rows = nrow(training),
      actual = next_row$actual,
      mean_baseline = mean(training$actual),
      ar1 = as.numeric(predict(simple, newdata = next_row)),
      macro_ar = as.numeric(predict(macro, newdata = next_row))
    )
  }
  do.call(rbind, predictions)
}

score_forecasts <- function(predictions) {
  models <- c("mean_baseline", "ar1", "macro_ar")
  if (!nrow(predictions) ||
      !all(c("actual", models) %in% names(predictions))) {
    stop("Expected non-empty forecast table")
  }
  do.call(rbind, lapply(models, function(model) {
    error <- predictions[[model]] - predictions$actual
    if (any(!is.finite(error))) stop("Forecast errors must be finite")
    data.frame(model = model, observations = length(error),
               mae = mean(abs(error)), rmse = sqrt(mean(error^2)))
  }))
}
