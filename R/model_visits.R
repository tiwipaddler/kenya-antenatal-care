fit_model <- function(design, extra = NULL, outcome = "under_four") {
  svyglm(
    reformulate(c(names(characteristics), extra), outcome),
    design = design, family = quasibinomial()
  )
}

tidy_odds <- function(model) {
  interval <- confint(model)
  groups <- bind_rows(lapply(names(model$xlevels), \(name) {
    group <- model$xlevels[[name]]
    tibble(term = paste0(name, group), characteristic = unname(characteristics[name]), group)
  }))
  tibble(
    term = names(coef(model)),
    odds_ratio = round(exp(coef(model)), 2),
    low = round(exp(interval[, 1]), 2),
    high = round(exp(interval[, 2]), 2)
  ) |>
    inner_join(groups, by = "term") |>
    select(characteristic, group, odds_ratio, low, high)
}

# Each characteristic alone, beside the model with all of them.
odds_ratios <- function(design, model) {
  alone <- lapply(names(characteristics), \(name) {
    tidy_odds(svyglm(reformulate(name, "under_four"), design, family = quasibinomial()))
  })
  full_join(
    bind_rows(alone), tidy_odds(model),
    by = c("characteristic", "group"), suffix = c("_alone", "_adjusted")
  )
}

# The percentage with under four visits if every group had the same mix of the
# other characteristics.
adjusted_percentages <- function(design) {
  complete <- subset(design, complete.cases(design$variables[names(characteristics)]))
  tables <- lapply(names(characteristics), \(name) {
    others <- setdiff(names(characteristics), name)
    without <- svyglm(
      reformulate(others, "under_four"),
      design = complete, family = quasibinomial()
    )
    means <- svypredmeans(without, reformulate(name))
    interval <- confint(means)
    tibble(
      characteristic = characteristics[[name]],
      group = names(coef(means)),
      adjusted_percent = unname(percent(coef(means))),
      low = percent(interval[, 1]),
      high = percent(interval[, 2])
    ) |>
      arrange(match(group, levels(design$variables[[name]])))
  })
  bind_rows(tables)
}

test_interaction <- function(design) {
  model <- fit_model(design, extra = "education:home")
  test <- regTermTest(model, ~ education:home)
  tibble(
    question = "Does the education gap differ between urban and rural women?",
    f_statistic = round(c(test$Ftest), 2),
    p_value = round(c(test$p), 3)
  )
}

# Both cut-offs were set in analysis_plan.md before the data was opened.
find_priorities <- function(adjusted, described, gap = 10, share = 15) {
  adjusted |>
    group_by(characteristic) |>
    mutate(points_above_best = round(adjusted_percent - min(adjusted_percent), 1)) |>
    ungroup() |>
    left_join(
      select(described, characteristic, group, share_of_all_under_four),
      by = c("characteristic", "group")
    ) |>
    mutate(priority = points_above_best >= gap & share_of_all_under_four >= share) |>
    select(-low, -high)
}

# The main model again under different choices. A finding that changes here
# should be reported as uncertain.
check_robustness <- function(design) {
  design <- update(design, under_four_or_unknown = if_else(does_not_know, 1L, under_four))
  recent <- subset(design, in_window & !is.na(under_four))
  models <- list(
    "Main model" = fit_model(recent),
    "Don't know counted as under four" = fit_model(
      subset(design, in_window & !is.na(under_four_or_unknown)),
      outcome = "under_four_or_unknown"
    ),
    "County added" = fit_model(update(recent, county = droplevels(county)), extra = "county")
  )
  older <- with(design$variables, months_since_birth %in% 24:35 & !is.na(under_four))
  if (any(older)) {
    three_years <- subset(design, months_since_birth < 36 & !is.na(under_four))
    models[["Births in the last three years"]] <- fit_model(three_years)
  } else {
    message("Visits were not recorded for births over two years ago, so that check is skipped")
  }
  bind_rows(lapply(models, tidy_odds), .id = "version") |>
    filter(!is.na(characteristic))
}
