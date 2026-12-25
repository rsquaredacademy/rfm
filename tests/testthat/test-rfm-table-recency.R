# Days since last visit are 1, 10, 30, 90 and 200, one customer per quintile, so
# the documented rule (fewer days, higher score) gives recency scores 5 to 1.
analysis_date <- as.Date("2025-01-31")
days <- c(1, 10, 30, 90, 200)

customers <- data.frame(
  customer_id = c("A", "B", "C", "D", "E"),
  last_visit = analysis_date - days,
  orders = 5:1,
  revenue = c(500, 400, 300, 200, 100)
)

test_that("rfm_table_customer treats difftime recency as days", {
  customers$days_since <- analysis_date - customers$last_visit
  expect_s3_class(customers$days_since, "difftime")

  result <- rfm_table_customer(
    customers, customer_id, orders, days_since, revenue, analysis_date
  )

  expect_identical(result$rfm$recency_days, days)
  expect_equal(result$rfm$recency_score, 5:1)
  expect_equal(result$rfm$rfm_score, c(555, 444, 333, 222, 111))
  expect_equal(
    result$threshold$recency_upper,
    c(quantile(days, 1:4 / 5, names = FALSE), 200)
  )

  customers$days_since <- days
  numeric_result <- rfm_table_customer(
    customers, customer_id, orders, days_since, revenue, analysis_date
  )
  expect_equal(result, numeric_result)
})

test_that("difftime recency is converted to days from any unit", {
  customers$since <- as.difftime(days * 24, units = "hours")

  result <- rfm_table_customer(
    customers, customer_id, orders, since, revenue, analysis_date,
    recency_bins = c(5, 20, 60, 120)
  )

  expect_equal(result$rfm$recency_days, days)
  expect_equal(result$rfm$recency_score, 5:1)
})

test_that("an analysis_date column does not replace the argument", {
  expected <- rfm_table_customer(
    customers, customer_id, orders, last_visit, revenue, analysis_date
  )
  expect_equal(expected$rfm$recency_score, 5:1)

  # per-customer dates that would give 1, 4, 1, 0 and 0 days
  customers$analysis_date <- customers$last_visit + c(1, 4, 1, 0, 0)

  result <- rfm_table_customer(
    customers, customer_id, orders, last_visit, revenue,
    analysis_date = as.Date("2025-01-31")
  )
  expect_equal(result$rfm$recency_days, days)
  expect_equal(result$rfm$recency_score, 5:1)
  expect_equal(result$rfm$rfm_score, expected$rfm$rfm_score)
  expect_equal(result$rfm$analysis_date, customers$analysis_date)

  expect_warning(
    result_2 <- rfm_table_customer_2(
      customers, customer_id, orders, last_visit, revenue,
      analysis_date = as.Date("2025-01-31")
    ),
    "deprecated"
  )
  expect_equal(result_2$rfm$recency_days, days)
  expect_equal(result_2$rfm$recency_score, 5:1)
})

test_that("a constant analysis_date column does not affect custom thresholds", {
  customers$analysis_date <- as.Date("2024-12-31")

  result <- rfm_table_customer(
    customers, customer_id, orders, last_visit, revenue,
    analysis_date = as.Date("2025-01-31"), recency_bins = c(5, 20, 60, 120)
  )

  expect_equal(result$rfm$recency_days, days)
  expect_equal(result$rfm$recency_score, 5:1)
})
