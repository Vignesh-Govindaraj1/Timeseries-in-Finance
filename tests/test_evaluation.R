source("research/evaluation.R")

check <- function(name, body) {
  body()
  cat("PASS:", name, "\n")
}
expect_error <- function(expr) {
  failed <- tryCatch({ force(expr); FALSE }, error = function(e) TRUE)
  stopifnot(failed)
}
fixture <- synthetic_monthly()

check("deterministic fixture and calendar", function() {
  stopifnot(identical(fixture, synthetic_monthly()), nrow(fixture) == 180L)
  stopifnot(all(is.finite(fixture$return_pct)))
  stopifnot(identical(fixture$month,
                      seq(as.Date("2010-01-01"), by = "month", length.out = 180L)))
})

check("release lag alignment", function() {
  design <- build_design(fixture)
  stopifnot(nrow(design) == 177L)
  stopifnot(design$target_month[1] == fixture$month[4],
            design$origin_month[1] == fixture$month[3],
            design$interest_reference[1] == fixture$month[3],
            design$inflation_reference[1] == fixture$month[2],
            design$gdp_reference[1] == fixture$month[1],
            design$interest[1] == fixture$interest_pct[3],
            design$inflation[1] == fixture$inflation_pct[2],
            design$gdp[1] == fixture$gdp_growth_pct[1])
})

check("fold boundaries and counts", function() {
  forecasts <- walk_forward(fixture)
  stopifnot(nrow(forecasts) == 81L,
            all(forecasts$train_end == forecasts$origin_month),
            all(forecasts$origin_month < forecasts$target_month),
            identical(forecasts$training_rows, 96:176))
})

check("future data cannot affect a prior prediction", function() {
  original <- walk_forward(fixture)
  changed <- fixture
  # First forecast targets row 100. All later rows are unknown at its origin.
  changed[100:180, -1] <- changed[100:180, -1] + 100
  revised <- walk_forward(changed)
  models <- c("mean_baseline", "ar1", "macro_ar")
  stopifnot(isTRUE(all.equal(original[1, models], revised[1, models])))
})

check("unreleased macro revisions cannot affect first prediction", function() {
  original <- walk_forward(fixture)
  changed <- fixture
  # Origin row 99: inflation 99 and GDP 98/99 are not released at origin.
  changed$inflation_pct[99] <- 999
  changed$gdp_growth_pct[98:99] <- 999
  revised <- walk_forward(changed)
  stopifnot(isTRUE(all.equal(original$macro_ar[1], revised$macro_ar[1])))
})

check("invalid inputs rejected", function() {
  expect_error(build_design(fixture[c(2, 1, 3:180), ]))
  expect_error(build_design(fixture[-5, ]))
  bad <- fixture
  bad$inflation_pct[4] <- NA_real_
  expect_error(build_design(bad))
  expect_error(walk_forward(fixture, 177L))
  expect_error(walk_forward(fixture, 11L))
  constant <- fixture
  constant$interest_pct <- 4
  expect_error(walk_forward(constant))
})

check("metrics match known residuals", function() {
  sample <- data.frame(actual = c(1, -2), mean_baseline = c(0, 0),
                       ar1 = c(1, -2), macro_ar = c(2, 0))
  metrics <- score_forecasts(sample)
  stopifnot(all(metrics$observations == 2),
            isTRUE(all.equal(metrics$mae, c(1.5, 0, 1.5))),
            isTRUE(all.equal(metrics$rmse, c(sqrt(2.5), 0, sqrt(2.5)))))
})

check("complete evaluation is reproducible and finite", function() {
  p <- walk_forward(fixture)
  m <- score_forecasts(p)
  stopifnot(identical(p, walk_forward(synthetic_monthly())),
            all(m$observations == nrow(p)),
            all(is.finite(m$mae)), all(is.finite(m$rmse)), all(m$mae >= 0))
})
cat("8 checks passed\n")
