test_that("women from one survey area are never split between parts", {
  cluster <- rep(1:40, each = 5)
  part <- split_areas(cluster)
  expect_true(all(tapply(part, cluster, \(p) length(unique(p))) == 1))
  expect_equal(sort(unique(part)), 1:10)
})

test_that("follow-up stops at one woman in five and takes the highest risk", {
  risk <- (1:10) / 10
  expect_equal(which(highest_risk(risk, rep(1, 10))), 9:10)
})

test_that("the area under the curve is 1 when perfect and 0.5 when guessing", {
  missed <- c(0, 0, 1, 1)
  expect_equal(area_under_curve(c(0.1, 0.2, 0.8, 0.9), missed, rep(1, 4)), 1)
  expect_equal(area_under_curve(rep(0.5, 4), missed, rep(1, 4)), 0.5)
})

test_that("the forest must be clearly better to be preferred", {
  gain <- function(value, low) {
    tibble(measure = "forest_minus_logistic", value = value, low = low, high = 1)
  }
  expect_equal(preferred_model(gain(0.05, 0.01)), "forest")
  expect_equal(preferred_model(gain(0.05, -0.01)), "logistic")
  expect_equal(preferred_model(gain(0.01, 0.005)), "logistic")
})
