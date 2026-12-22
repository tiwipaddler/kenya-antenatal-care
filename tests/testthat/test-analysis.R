women <- prepare_women(make_practice_data())
design <- make_design(women)
main <- subset(design, in_window & !is.na(under_four))

test_that("coverage matches a weighted mean worked out by hand", {
  rural <- filter(women, in_window, !is.na(under_four), home == "Rural")
  expected <- percent(weighted.mean(rural$under_four, rural$weight))
  described <- describe_groups(main)
  expect_equal(described$under_four_percent[described$group == "Rural"], expected)
})

test_that("shares of all women who miss out add up to 100 for each characteristic", {
  totals <- describe_groups(main) |>
    group_by(characteristic) |>
    summarise(total = sum(share_of_all_under_four))
  expect_equal(totals$total, rep(100, length(characteristics)), tolerance = 0.003)
})

test_that("small groups have no estimate", {
  counties <- women |>
    mutate(county = factor(if_else(row_number() <= 100, "Small", "Large"))) |>
    make_design() |>
    subset(in_window & !is.na(under_four)) |>
    describe_counties()
  expect_equal(is.na(counties$under_four_percent), counties$county == "Small")
})

test_that("adjusted percentages match predictions averaged by hand", {
  model <- fit_model(main)
  everyone_rural <- mutate(main$variables, home = factor("Rural", c("Urban", "Rural")))
  predicted <- predict(model, everyone_rural, type = "response")
  expected <- 100 * weighted.mean(as.numeric(predicted), main$variables$weight)
  adjusted <- adjusted_percentages(main)
  expect_equal(adjusted$adjusted_percent[adjusted$group == "Rural"], expected, tolerance = 0.002)
})

test_that("a priority needs both a wide gap and many women", {
  adjusted <- tibble(
    characteristic = "Home", group = c("a", "b", "c"),
    adjusted_percent = c(20, 40, 40), low = 0, high = 0
  )
  described <- tibble(
    characteristic = "Home", group = c("a", "b", "c"),
    share_of_all_under_four = c(60, 30, 10)
  )
  expect_equal(find_priorities(adjusted, described)$priority, c(FALSE, TRUE, FALSE))
})

test_that("the analysis stops when the national figure is wrong", {
  comparison <- tibble(characteristic = "total", difference = c(1.1))
  expect_error(stop_if_different(comparison), "1.1 points")
  expect_no_error(stop_if_different(mutate(comparison, difference = -0.4)))
})
