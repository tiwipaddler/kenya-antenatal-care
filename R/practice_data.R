# Invented data with DHS variable names, so the code can be run and tested
# without the real survey. The patterns in it mean nothing.
make_practice_data <- function(women = 6000, seed = 1) {
  set.seed(seed)
  clusters <- 200
  cluster <- sample(clusters, women, replace = TRUE)
  county <- (cluster - 1) %% 10 + 1
  home <- if_else((cluster - 1) %/% 10 %% 2 == 0, 1, 2)
  wealth <- pmin(5, pmax(1, round(rnorm(women, 4.2 - home, 1.2))))
  education <- pmin(3, pmax(0, round(rnorm(women, 0.6 + 0.35 * wealth, 0.8))))
  interview <- 1512
  born <- interview - sample(15:49 * 12, women, replace = TRUE) - sample(0:11, women, TRUE)
  has_birth <- runif(women) < 0.45 & interview - born > 17 * 12
  months <- if_else(has_birth, sample(0:35, women, replace = TRUE), NA)
  lambda <- exp(1.1 + 0.08 * education + 0.05 * wealth + rnorm(clusters, 0, 0.1)[cluster])
  visits <- if_else(has_birth, pmin(rpois(women, lambda), 15), NA)
  visits[has_birth & runif(women) < 0.01] <- 98

  label <- function(values, ...) haven::labelled(as.numeric(values), c(...))
  tibble(
    v005 = round(runif(women, 0.4, 1.8) * 1e6),
    v011 = born,
    v021 = cluster,
    v023 = (county - 1) * 2 + home,
    v024 = label(county, setNames(1:10, paste("Practice county", 1:10))),
    v025 = label(home, urban = 1, rural = 2),
    v106 = label(education, "no education" = 0, primary = 1, secondary = 2, higher = 3),
    v190 = label(wealth, poorest = 1, poorer = 2, middle = 3, richer = 4, richest = 5),
    v501 = sample(0:5, women, replace = TRUE, prob = c(20, 55, 10, 3, 4, 8)),
    b3_01 = interview - months,
    b19_01 = months,
    bord_01 = if_else(has_birth, sample(1:7, women, TRUE, c(30, 25, 18, 12, 8, 4, 3)), NA),
    m14_1 = visits
  )
}

write_practice_data <- function() {
  dir.create("data/practice", recursive = TRUE, showWarnings = FALSE)
  haven::write_dta(make_practice_data(), "data/practice/practice_women.dta")
}
