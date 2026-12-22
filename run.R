# Runs the whole analysis on one data source:
#   Rscript run.R practice
#   Rscript run.R kenada
#   Rscript run.R dhs

suppressPackageStartupMessages({
  library(dplyr)
  library(survey)
  library(ggplot2)
})
for (file in list.files("R", full.names = TRUE)) source(file)

# Strata left with one cluster are compared with the overall mean, so they
# still add to the standard error.
options(survey.lonely.psu = "adjust")

data_source <- commandArgs(trailingOnly = TRUE)
if (length(data_source) != 1 || !data_source %in% sources) {
  stop("Choose one data source: ", paste(sources, collapse = ", "), call. = FALSE)
}
practice <- data_source == "practice"
output <- if (practice) "output/practice" else "output"
dir.create(output, recursive = TRUE, showWarnings = FALSE)
save_table <- function(table, name) {
  write.csv(table, file.path(output, paste0(name, ".csv")), row.names = FALSE)
}

if (practice) write_practice_data()
women <- prepare_women(read_women(data_source))
design <- make_design(women)

report_check <- compare_with_report(design)
save_table(report_check, "check_against_report")
if (!practice) stop_if_different(report_check)

main <- subset(design, in_window & !is.na(under_four))
save_table(count_exclusions(women), "exclusions")
save_table(describe_groups(main), "coverage_by_group")
save_table(describe_counties(main), "coverage_by_county")

model <- fit_model(main)
adjusted <- adjusted_percentages(main)
save_table(odds_ratios(main, model), "odds_ratios")
save_table(adjusted, "adjusted_percentages")
save_table(test_interaction(main), "education_by_home_test")
save_table(find_priorities(adjusted, describe_groups(main)), "priority_groups")
save_table(check_robustness(design), "robustness")
save_figure(adjusted, file.path(output, "adjusted_percentages.png"), practice)

writeLines(paste("Data source:", data_source), file.path(output, "data_source.txt"))
message("Finished. Results are in ", output)
