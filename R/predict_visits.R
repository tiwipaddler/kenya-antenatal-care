predictors <- c(
  "age_years", "births", "education", "wealth", "home", "county", "marital_status"
)

women_to_predict <- function(women) {
  women |>
    filter(in_window, !is.na(under_four)) |>
    filter(if_all(all_of(predictors), \(value) !is.na(value))) |>
    mutate(county = droplevels(county), weight = weight / mean(weight))
}

# Whole survey areas go into the same part, so a model is always tested on
# areas it has not seen.
split_areas <- function(cluster, parts = 10, seed = 1) {
  set.seed(seed)
  areas <- unique(cluster)
  part <- sample(rep_len(seq_len(parts), length(areas)))
  part[match(cluster, areas)]
}

predict_risk <- function(women) {
  part <- split_areas(women$cluster)
  formula <- reformulate(predictors, "under_four")
  women$logistic <- women$forest <- NA_real_
  for (i in unique(part)) {
    learn <- women[part != i, ]
    test <- part == i
    logistic <- glm(formula, quasibinomial(), learn, weights = weight)
    women$logistic[test] <- predict(logistic, women[test, ], type = "response")
    forest <- ranger::ranger(
      update(formula, factor(under_four) ~ .),
      data = learn, probability = TRUE, num.trees = 500, min.node.size = 20,
      case.weights = learn$weight, seed = 1
    )
    women$forest[test] <- predict(forest, women[test, ])$predictions[, "1"]
  }
  women
}

# Marks the highest-risk women until they make up the share that can be followed up.
highest_risk <- function(risk, weight, share = 0.2) {
  order <- order(risk, decreasing = TRUE)
  chosen <- logical(length(risk))
  chosen[order] <- cumsum(weight[order]) <= share * sum(weight)
  chosen
}

share_reached <- function(chosen, missed, weight) {
  sum(weight[chosen & missed == 1]) / sum(weight[missed == 1])
}

area_under_curve <- function(risk, missed, weight) {
  totals <- tapply(weight, list(risk, factor(missed, 0:1)), sum, default = 0)
  attended <- totals[, "0"]
  missing_out <- totals[, "1"]
  below <- cumsum(attended) - attended
  sum(missing_out * (below + attended / 2)) / (sum(attended) * sum(missing_out))
}

score <- function(women) {
  with(women, c(
    forest_reached = share_reached(highest_risk(forest, weight), under_four, weight),
    logistic_reached = share_reached(highest_risk(logistic, weight), under_four, weight),
    poorest_reached = share_reached(wealth == "Poorest", under_four, weight),
    poorest_followed_up = sum(weight[wealth == "Poorest"]) / sum(weight),
    forest_auc = area_under_curve(forest, under_four, weight),
    logistic_auc = area_under_curve(logistic, under_four, weight)
  ))
}

resample_areas <- function(women, times = 500, seed = 2) {
  set.seed(seed)
  rows <- split(seq_len(nrow(women)), women$cluster)
  replicate(times, score(women[unlist(sample(rows, replace = TRUE)), ]))
}

compare_models <- function(women) {
  found <- score(women)
  repeats <- resample_areas(women)
  found["forest_minus_logistic"] <- found["forest_reached"] - found["logistic_reached"]
  repeats <- rbind(
    repeats,
    forest_minus_logistic = repeats["forest_reached", ] - repeats["logistic_reached", ]
  )
  tibble(
    measure = names(found),
    value = round(unname(found), 3),
    low = round(apply(repeats, 1, quantile, 0.025), 3),
    high = round(apply(repeats, 1, quantile, 0.975), 3)
  )
}

# The rule was set in prediction_plan.md before the models were run.
preferred_model <- function(comparison, needed = 0.03) {
  gain <- comparison[comparison$measure == "forest_minus_logistic", ]
  if (gain$value >= needed && gain$low > 0) "forest" else "logistic"
}

check_fairness <- function(women, model) {
  women$risk <- women[[model]]
  women$chosen <- highest_risk(women$risk, women$weight)
  tables <- lapply(c("education", "wealth", "home", "age_at_birth"), \(name) {
    women |>
      group_by(group = as.character(.data[[name]])) |>
      summarise(
        women = n(),
        missed_out_percent = percent(weighted.mean(under_four, weight)),
        predicted_percent = percent(weighted.mean(risk, weight)),
        reached_percent = percent(share_reached(chosen, under_four, weight))
      ) |>
      mutate(characteristic = characteristics[[name]], .before = 1)
  })
  bind_rows(tables)
}
