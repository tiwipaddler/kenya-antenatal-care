smallest_group <- 50

percent <- function(share) round(100 * share, 1)

# Estimates for small groups are left blank because they are unreliable.
coverage <- function(design, name) {
  women <- design$variables
  shares <- svyby(~under_four, reformulate(name), design, svyciprop, vartype = "ci")
  counts <- count(women, group = as.character(.data[[name]]), name = "women")
  missing_out <- women |>
    group_by(group = as.character(.data[[name]])) |>
    summarise(total = sum(weight * under_four)) |>
    mutate(share_of_all_under_four = percent(total / sum(total))) |>
    select(-total)

  tibble(
    group = as.character(shares[[name]]),
    under_four_percent = percent(shares$under_four),
    low = percent(shares$ci_l),
    high = percent(shares$ci_u)
  ) |>
    left_join(counts, by = "group") |>
    left_join(missing_out, by = "group") |>
    mutate(across(
      c(under_four_percent, low, high),
      \(value) if_else(women < smallest_group, NA, value)
    )) |>
    relocate(women, .after = group)
}

describe_groups <- function(design) {
  tables <- lapply(names(characteristics), \(name) {
    mutate(coverage(design, name), characteristic = characteristics[[name]], .before = 1)
  })
  bind_rows(tables)
}

describe_counties <- function(design) {
  design <- update(design, county = droplevels(county))
  rename(coverage(design, "county"), county = group)
}
