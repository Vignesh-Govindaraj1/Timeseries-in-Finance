# Run from the repository root with Rscript research/run.R.
source("research/evaluation.R")
predictions <- walk_forward(synthetic_monthly())
metrics <- score_forecasts(predictions)
cat("Synthetic monthly expanding-window experiment\n")
cat("Forecasts:", nrow(predictions), "\n")
cat("First target:", format(min(predictions$target_month)),
    " Last target:", format(max(predictions$target_month)), "\n")
print(metrics, row.names = FALSE, digits = 6)
args <- commandArgs(trailingOnly = TRUE)
if (length(args) > 1L) stop("Usage: Rscript research/run.R [output-directory]")
if (length(args) == 1L) {
  dir.create(args[1], showWarnings = FALSE, recursive = TRUE)
  write.csv(predictions, file.path(args[1], "predictions.csv"), row.names = FALSE)
  write.csv(metrics, file.path(args[1], "metrics.csv"), row.names = FALSE)
}
