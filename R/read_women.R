sources <- c("practice", "kenada", "dhs")

# If a source uses its own variable names, list them here against the DHS
# names, for example: kenada = c(m14_1 = "anc_visits")
renamed_variables <- list(
  practice = c(),
  kenada = c(),
  dhs = c()
)

read_women <- function(data_source) {
  folder <- file.path("data", data_source)
  files <- list.files(folder, "\\.(dta|sav)$", ignore.case = TRUE, full.names = TRUE)
  if (length(files) != 1) {
    stop(
      folder, " should hold one .dta or .sav file, but has ", length(files),
      call. = FALSE
    )
  }
  is_stata <- grepl("dta$", files, ignore.case = TRUE)
  women <- if (is_stata) haven::read_dta(files) else haven::read_sav(files)
  names(women) <- tolower(names(women))

  renames <- renamed_variables[[data_source]]
  names(women)[match(renames, names(women))] <- names(renames)
  women
}
