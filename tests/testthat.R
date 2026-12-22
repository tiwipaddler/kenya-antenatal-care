# Run from the project folder: Rscript tests/testthat.R
suppressPackageStartupMessages({
  library(testthat)
  library(dplyr)
  library(survey)
  library(ggplot2)
})
for (file in list.files("R", full.names = TRUE)) source(file)
options(survey.lonely.psu = "adjust")
test_dir("tests/testthat", env = globalenv(), stop_on_failure = TRUE)
