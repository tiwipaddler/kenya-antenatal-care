required_variables <- c(
  "v005", "v011", "v021", "v023", "v024", "v025", "v106", "v190", "v501",
  "b3_01", "b19_01", "bord_01", "m14_1"
)

# The first level of each is the comparison group in the model.
characteristics <- c(
  education = "Education",
  wealth = "Household wealth",
  home = "Home",
  age_at_birth = "Age at the birth",
  birth_order = "Birth order",
  marital_status = "Marital status"
)

prepare_women <- function(data) {
  absent <- setdiff(required_variables, names(data))
  if (length(absent) > 0) {
    stop(
      "Variables not found: ", paste(absent, collapse = ", "),
      ". Look for them with find_variables.R, then add them to R/read_women.R",
      call. = FALSE
    )
  }
  county <- haven::as_factor(data$v024)
  data <- haven::zap_labels(data[required_variables])
  age <- (data$b3_01 - data$v011) %/% 12

  tibble(
    weight = data$v005 / 1e6,
    cluster = data$v021,
    stratum = data$v023,
    county = county,
    education = factor(data$v106, 3:0, c("Higher", "Secondary", "Primary", "None")),
    wealth = factor(data$v190, 5:1, c("Richest", "Richer", "Middle", "Poorer", "Poorest")),
    home = factor(data$v025, 1:2, c("Urban", "Rural")),
    age_at_birth = factor(
      case_when(age < 20 ~ "Under 20", age < 35 ~ "20 to 34", age >= 35 ~ "35 and over"),
      c("20 to 34", "Under 20", "35 and over")
    ),
    birth_order = factor(
      case_when(
        data$bord_01 == 1 ~ "First",
        data$bord_01 <= 3 ~ "Second or third",
        data$bord_01 >= 4 ~ "Fourth or later"
      ),
      c("First", "Second or third", "Fourth or later")
    ),
    marital_status = factor(
      if_else(data$v501 %in% 1:2, "In a union", "Not in a union"),
      c("In a union", "Not in a union")
    ),
    months_since_birth = data$b19_01,
    in_window = !is.na(months_since_birth) & months_since_birth < 24,
    # 98 is "don't know" and 99 is missing.
    visits = if_else(data$m14_1 < 98, data$m14_1, NA),
    does_not_know = data$m14_1 %in% 98,
    under_four = as.integer(visits < 4)
  )
}

# Built on all women and narrowed later with subset(), because deleting rows
# first can give wrong standard errors.
make_design <- function(women) {
  svydesign(
    ids = ~cluster, strata = ~stratum, weights = ~weight,
    data = women, nest = TRUE
  )
}

count_exclusions <- function(women) {
  tibble(
    group = c(
      "Women interviewed",
      "Live birth in the last two years",
      "Does not know the number of visits",
      "Number of visits missing",
      "Included in the analysis"
    ),
    women = c(
      nrow(women),
      sum(women$in_window),
      sum(women$in_window & women$does_not_know),
      sum(women$in_window & is.na(women$visits) & !women$does_not_know),
      sum(women$in_window & !is.na(women$visits))
    )
  )
}
