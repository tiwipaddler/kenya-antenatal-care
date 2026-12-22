# Tests whether women who will miss out can be identified early:
#   Rscript predict.R practice
#   Rscript predict.R dhs

suppressPackageStartupMessages({
  library(dplyr)
  library(survey)
})
for (file in list.files("R", full.names = TRUE)) source(file)

data_source <- commandArgs(trailingOnly = TRUE)
if (length(data_source) != 1 || !data_source %in% sources) {
  stop("Choose one data source: ", paste(sources, collapse = ", "), call. = FALSE)
}
practice <- data_source == "practice"
output <- if (practice) "output/practice" else "output"
dir.create(output, recursive = TRUE, showWarnings = FALSE)

if (practice) write_practice_data()
women <- predict_risk(women_to_predict(prepare_women(read_women(data_source))))
comparison <- compare_models(women)
model <- preferred_model(comparison)
fairness <- check_fairness(women, model)

write.csv(comparison, file.path(output, "prediction_comparison.csv"), row.names = FALSE)
write.csv(fairness, file.path(output, "prediction_fairness.csv"), row.names = FALSE)

print(as.data.frame(comparison), row.names = FALSE)
message("\nPreferred model: ", model, " (", nrow(women), " women)\n")
print(as.data.frame(fairness), row.names = FALSE)
