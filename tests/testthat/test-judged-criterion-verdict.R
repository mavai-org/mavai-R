test_that("no undecided trial: the two counts coincide", {
  v <- judged_criterion_verdict("compliance", 198, 2, 0, threshold = 0.95, alpha = 0.05)
  expect_identical(v$verdict, "PASS")
  expect_identical(v$verdict_undecided_as_fails, v$verdict_undecided_as_passes)
  expect_null(v$cause)
})

test_that("undecided trials that straddle the bar make the criterion INCONCLUSIVE", {
  v <- judged_criterion_verdict("compliance", 195, 1, 4, threshold = 0.95, alpha = 0.05)
  expect_identical(v$required_pass_undecided_as_fails, 196L)
  expect_identical(v$verdict_undecided_as_fails, "FAIL")
  expect_identical(v$verdict_undecided_as_passes, "PASS")
  expect_identical(v$verdict, "INCONCLUSIVE")
  expect_identical(v$cause, "decided-by-judge-failures")
})

test_that("an undecided trial never fails an observational criterion, and a failed one always does", {
  expect_identical(judged_criterion_verdict("observational", 197, 0, 3)$verdict, "INCONCLUSIVE")
  expect_identical(judged_criterion_verdict("observational", 196, 1, 3)$verdict, "FAIL")
  expect_null(judged_criterion_verdict("observational", 196, 1, 3)$cause)
})

test_that("the regression extremes bracket every other assignment of the undecided trials", {
  # The cutoff rises with the baseline's successes and the test's count
  # rises with its own, so the verdict over any assignment lies between
  # the two extremes: where they agree, every assignment agrees.
  passed <- 192; failed <- 4; undecided <- 4
  b_passed <- 470; b_failed <- 25; b_undecided <- 5
  v <- judged_criterion_verdict("regression", passed, failed, undecided, alpha = 0.05,
                                baseline_passed = b_passed, baseline_failed = b_failed,
                                baseline_undecided = b_undecided)
  expect_identical(v$verdict, "PASS")
  n_b <- b_passed + b_failed + b_undecided
  n_t <- passed + failed + undecided
  for (b in 0:b_undecided) for (t in 0:undecided) {
    cutoff <- fisher_cutoff(b_passed + b, n_b, n_t, 0.05)
    expect_true(passed + t >= cutoff, info = sprintf("baseline +%d, test +%d", b, t))
  }
  expect_gte(v$required_pass_undecided_as_fails, v$required_pass_undecided_as_passes)
})

test_that("a judge is not asked after a definite failure, and an undecided judge does not stop evaluation", {
  det <- function(outcome, optional = FALSE) list(judge = FALSE, optional = optional, outcome = outcome)
  judge <- function(outcome) list(judge = TRUE, optional = FALSE, outcome = outcome)
  r <- judged_trial_result(list(det("fail"), judge("pass")))
  expect_identical(r$result, "fail")
  expect_identical(unlist(r$standings), c("fail", "skipped"))
  r <- judged_trial_result(list(judge("undecided"), det("fail")))
  expect_identical(r$result, "fail")
  expect_identical(unlist(r$standings), c("undecided", "fail"))
  expect_identical(judged_trial_result(list(det("pass"), judge("undecided")))$result, "undecided")
})

test_that("order never changes a trial's result", {
  det <- function(outcome, optional = FALSE) list(judge = FALSE, optional = optional, outcome = outcome)
  judge <- function(outcome) list(judge = TRUE, optional = FALSE, outcome = outcome)
  checks <- list(det("pass"), judge("undecided"), det("fail", optional = TRUE), judge("fail"), det("pass"))
  first <- judged_trial_result(checks, optional_slack = 1L)$result
  set.seed(1)
  for (i in 1:50) {
    expect_identical(judged_trial_result(checks[sample(length(checks))], optional_slack = 1L)$result, first)
  }
})

test_that("a changed judge is a non-match and names itself; equal covariates match", {
  a <- list(model = "m", `judge:safe-advice` = "aaa")
  b <- list(model = "m", `judge:safe-advice` = "bbb")
  expect_true(judged_identity_match(a, a)$match)
  m <- judged_identity_match(a, b)
  expect_false(m$match)
  expect_identical(unlist(m$changed), "judge:safe-advice")
})

test_that("Generator output matches the committed fixture", {
  fixture <- jsonlite::fromJSON("../../inst/cases/judged_criterion_verdict.json",
                                simplifyVector = FALSE)
  generated <- generate_judged_criterion_verdict_cases()
  expect_identical(generated$suite, "judged_criterion_verdict")
  expect_equal(length(fixture$cases), length(generated$cases))
  for (i in seq_along(fixture$cases)) {
    expect_identical(fixture$cases[[i]]$name, generated$cases[[i]]$name)
    for (field in c("verdict", "result", "match")) {
      expect_identical(fixture$cases[[i]]$expected[[field]],
                       generated$cases[[i]]$expected[[field]],
                       info = generated$cases[[i]]$name)
    }
  }
})
