one_woman <- function(...) {
  woman <- make_practice_data(women = 1)
  usual <- list(
    v011 = 1200, b3_01 = 1500, b19_01 = 12, bord_01 = 1, m14_1 = 4,
    v106 = 1, v190 = 1, v025 = 2, v501 = 1
  )
  prepare_women(mutate(woman, !!!modifyList(usual, list(...))))
}

test_that("four visits is enough and three is not", {
  expect_equal(one_woman(m14_1 = 4)$under_four, 0)
  expect_equal(one_woman(m14_1 = 3)$under_four, 1)
  expect_equal(one_woman(m14_1 = 0)$under_four, 1)
})

test_that("don't know is not treated as 98 visits", {
  woman <- one_woman(m14_1 = 98)
  expect_true(is.na(woman$under_four))
  expect_true(woman$does_not_know)
})

test_that("the window is births less than 24 months ago", {
  expect_true(one_woman(b19_01 = 23)$in_window)
  expect_false(one_woman(b19_01 = 24)$in_window)
  expect_false(one_woman(b19_01 = NA_real_)$in_window)
})

test_that("age is worked out at the birth, not the interview", {
  expect_equal(as.character(one_woman(b3_01 = 1200 + 19 * 12 + 11)$age_at_birth), "Under 20")
  expect_equal(as.character(one_woman(b3_01 = 1200 + 20 * 12)$age_at_birth), "20 to 34")
  expect_equal(as.character(one_woman(b3_01 = 1200 + 35 * 12)$age_at_birth), "35 and over")
})

test_that("a missing variable is named in the error", {
  expect_error(prepare_women(select(make_practice_data(10), -v190)), "v190")
})
