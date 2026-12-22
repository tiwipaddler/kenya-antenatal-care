# Table 9.2 of the 2025-26 KMDHS report: women whose most recent live birth
# was in the last two years. "Don't know" counts as not having four visits.
published <- tribble(
  ~characteristic, ~group, ~published_percent,
  "total", "All women", 72.4,
  "home", "Urban", 80.1,
  "home", "Rural", 66.7,
  "education", "None", 52.3,
  "education", "Primary", 67.4,
  "education", "Secondary", 73.2,
  "education", "Higher", 86.2,
  "wealth", "Poorest", 58.5,
  "wealth", "Poorer", 66.2,
  "wealth", "Middle", 74.0,
  "wealth", "Richer", 77.4,
  "wealth", "Richest", 86.1,
  "age_at_birth", "Under 20", 66.6,
  "age_at_birth", "20 to 34", 74.6,
  "age_at_birth", "35 and over", 65.8
)

compare_with_report <- function(design) {
  design <- update(
    design,
    total = factor("All women"),
    four_or_more = as.integer(!is.na(visits) & visits >= 4)
  )
  recent <- subset(design, in_window)
  mine <- lapply(unique(published$characteristic), function(name) {
    shares <- svyby(~four_or_more, reformulate(name), recent, svymean)
    tibble(
      characteristic = name,
      group = as.character(shares[[name]]),
      my_percent = round(100 * shares$four_or_more, 1)
    )
  })
  published |>
    left_join(bind_rows(mine), by = c("characteristic", "group")) |>
    mutate(difference = round(my_percent - published_percent, 1))
}

stop_if_different <- function(comparison, tolerance = 1) {
  total <- comparison$difference[comparison$characteristic == "total"]
  if (is.na(total) || abs(total) > tolerance) {
    stop(
      "The national figure is ", total, " points away from the report. ",
      "See output/check_against_report.csv before going further",
      call. = FALSE
    )
  }
}
