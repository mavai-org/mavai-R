#' Judged-criterion verdict: the both-ways rule
#'
#' A criterion with a judged postcondition counts three kinds of trial:
#' passed, failed and undecided, the last being a trial on which the
#' judge gave no verdict (`cannot-judge`, or no usable judgement
#' delivered). An undecided trial is evidence about the judge, never
#' about the service, so the criterion's own rule, unchanged, is applied
#' to two counts: the undecided trials counted as fails, and counted as
#' passes. Agreement is the verdict; disagreement is INCONCLUSIVE with
#' the cause `decided-by-judge-failures`.
#'
#' No decision rule is new and no rule's version changes: the existing
#' rule runs twice. An informational suite: it states what the ruled
#' rules give on the two counts, so that the three engines agree.
#'
#' For a regression criterion the baseline may hold undecided trials of
#' its own, so the two counts are the two extremes: most favourable to
#' the service (the baseline's undecided as fails, the test's as passes)
#' and least favourable (the baseline's as passes, the test's as fails).
#' The Fisher cutoff rises with the baseline's successes, so every other
#' assignment of the undecided trials lies between the two.
#'
#' @param mode `"compliance"`, `"regression"` or `"observational"`.
#' @param passed,failed,undecided Integer counts of the test's trials.
#' @param threshold The requirement, for `"compliance"`.
#' @param alpha The test size, for the two inferential modes.
#' @param baseline_passed,baseline_failed,baseline_undecided The
#'   baseline's three counts, for `"regression"`.
#' @return A list: `n_c`; the verdict and required count under each
#'   count; `verdict`; and `cause`, `"decided-by-judge-failures"` when
#'   the two disagree and `NULL` otherwise.
#' @export
judged_criterion_verdict <- function(mode, passed, failed, undecided,
                                     threshold = NULL, alpha = NULL,
                                     baseline_passed = NULL, baseline_failed = NULL,
                                     baseline_undecided = NULL) {
  mode <- match.arg(mode, c("compliance", "regression", "observational"))
  stopifnot(passed >= 0, failed >= 0, undecided >= 0)
  n_c <- as.integer(passed + failed + undecided)

  decide <- function(successes, required) {
    if (n_c == 0L || is.na(required)) "INCONCLUSIVE"
    else if (successes >= required) "PASS" else "FAIL"
  }

  if (mode == "compliance") {
    required_fails <- required_passes <-
      if (n_c == 0L) NA_integer_ else exact_binomial_k_min(threshold, n_c, alpha)
  } else if (mode == "regression") {
    n_b <- as.integer(baseline_passed + baseline_failed + baseline_undecided)
    cutoff <- function(baseline_successes) {
      if (n_c == 0L) NA_integer_
      else as.integer(fisher_cutoff(baseline_successes, n_b, n_c, alpha))
    }
    # Least favourable to the service: the baseline's undecided as passes.
    required_fails <- cutoff(baseline_passed + baseline_undecided)
    # Most favourable: the baseline's undecided as fails.
    required_passes <- cutoff(baseline_passed)
  } else {
    required_fails <- required_passes <- if (n_c == 0L) NA_integer_ else n_c
  }

  as_fails <- decide(passed, required_fails)
  as_passes <- decide(passed + undecided, required_passes)
  agree <- identical(as_fails, as_passes)

  out <- list(
    n_c = n_c,
    verdict_undecided_as_fails = as_fails,
    required_pass_undecided_as_fails = required_fails,
    verdict_undecided_as_passes = as_passes,
    required_pass_undecided_as_passes = required_passes,
    verdict = if (agree) as_fails else "INCONCLUSIVE"
  )
  out["cause"] <- list(if (agree) NULL else "decided-by-judge-failures")
  out
}

#' A trial's result for a criterion, from its checks in declared order
#'
#' Checks are evaluated in declared order. Every check is evaluated,
#' except that a judge is not asked once the trial has definitely
#' failed: a required check has failed, or the failed optional checks
#' exceed the slack. An undecided judge does not stop evaluation. The
#' trial is a fail if it has definitely failed, otherwise undecided if
#' any judge was undecided, otherwise a pass.
#'
#' @param checks A list of checks in declared order, each a list with
#'   `judge` (logical), `optional` (logical) and `outcome`: what the
#'   check gives when it is evaluated (`"pass"`, `"fail"`, or, for a
#'   judge only, `"undecided"`).
#' @param optional_slack How many optional checks may fail.
#' @return A list: `result` (`"pass"`, `"fail"`, `"undecided"`) and
#'   `standings`, each check's recorded outcome, `"skipped"` for a judge
#'   that was not asked.
#' @export
judged_trial_result <- function(checks, optional_slack = 0L) {
  definite <- FALSE
  optional_failed <- 0L
  any_undecided <- FALSE
  standings <- character(length(checks))
  for (i in seq_along(checks)) {
    check <- checks[[i]]
    if (isTRUE(check$judge) && definite) {
      standings[i] <- "skipped"
      next
    }
    standings[i] <- check$outcome
    if (check$outcome == "undecided") {
      stopifnot(isTRUE(check$judge))
      any_undecided <- TRUE
    } else if (check$outcome == "fail") {
      if (isTRUE(check$optional)) {
        optional_failed <- optional_failed + 1L
        if (optional_failed > optional_slack) definite <- TRUE
      } else {
        definite <- TRUE
      }
    }
  }
  list(
    result = if (definite) "fail" else if (any_undecided) "undecided" else "pass",
    standings = as.list(standings)
  )
}

#' Whether a run matches a baseline, where the contract names judges
#'
#' Each judge is one configuration covariate, `judge:<name>`, whose value
#' is the judge's fingerprint over what determines a judgement's
#' content. Matching is strict equality of the covariates. A judge's
#' `retry` and `pacing` are outside its fingerprint and are recorded in
#' provenance, so they take no part.
#'
#' @param baseline_covariates,run_covariates Named lists of covariate
#'   values.
#' @return A list: `match`, and `changed`, the covariate keys whose
#'   values differ.
#' @export
judged_identity_match <- function(baseline_covariates, run_covariates) {
  keys <- sort(union(names(baseline_covariates), names(run_covariates)))
  differs <- vapply(keys, function(k) {
    !identical(baseline_covariates[[k]], run_covariates[[k]])
  }, logical(1))
  list(match = !any(differs), changed = as.list(keys[differs]))
}

#' Generate judged-criterion verdict reference cases
#'
#' @return A list suitable for JSON serialisation.
#' @export
generate_judged_criterion_verdict_cases <- function() {
  verdict_case <- function(name, description, mode, passed, failed, undecided, ...) {
    args <- list(...)
    inputs <- c(list(kind = "verdict", mode = mode, passed = as.integer(passed),
                     failed = as.integer(failed), undecided = as.integer(undecided)),
                lapply(args, function(v) if (v == round(v) && v > 1) as.integer(v) else v))
    list(name = name, description = description, inputs = inputs,
         expected = do.call(judged_criterion_verdict,
                            c(list(mode = mode, passed = passed, failed = failed,
                                   undecided = undecided), args)))
  }
  trial_case <- function(name, description, checks, optional_slack = 0L) {
    list(name = name, description = description,
         inputs = list(kind = "trial-result", optional_slack = as.integer(optional_slack),
                       checks = checks),
         expected = judged_trial_result(checks, optional_slack))
  }
  match_case <- function(name, description, baseline, run, baseline_provenance, run_provenance) {
    list(name = name, description = description,
         inputs = list(kind = "matching", baseline_covariates = baseline,
                       run_covariates = run,
                       baseline_judge_provenance = baseline_provenance,
                       run_judge_provenance = run_provenance),
         expected = judged_identity_match(baseline, run))
  }
  det <- function(outcome, optional = FALSE) list(judge = FALSE, optional = optional, outcome = outcome)
  judge <- function(outcome, optional = FALSE) list(judge = TRUE, optional = optional, outcome = outcome)
  covariates <- function(judge_fingerprint) {
    list(model = "small-model", temperature = "0.7", `judge:safe-advice` = judge_fingerprint)
  }

  cases <- list(
    # ── Compliance: requirement 0.95, alpha 0.05, n = 200, k_min = 196 ──
    verdict_case("compliance_no_undecided_pass",
      "No undecided trial: the two counts coincide and the rule decides once.",
      "compliance", 198, 2, 0, threshold = 0.95, alpha = 0.05),
    verdict_case("compliance_undecided_both_pass",
      "197 passed, 3 undecided: 197 >= 196 already, so the undecided trials cannot change the verdict.",
      "compliance", 197, 0, 3, threshold = 0.95, alpha = 0.05),
    verdict_case("compliance_undecided_both_fail",
      "190 passed, 7 failed, 3 undecided: even counted as passes, 193 < 196.",
      "compliance", 190, 7, 3, threshold = 0.95, alpha = 0.05),
    verdict_case("compliance_undecided_disagree_inconclusive",
      "195 passed, 1 failed, 4 undecided: 195 < 196 as fails, 199 >= 196 as passes. INCONCLUSIVE, decided by judge failures.",
      "compliance", 195, 1, 4, threshold = 0.95, alpha = 0.05),
    verdict_case("compliance_boundary_one_undecided",
      "195 passed, 4 failed, 1 undecided: the single undecided trial is the difference between 195 and the required 196.",
      "compliance", 195, 4, 1, threshold = 0.95, alpha = 0.05),

    # ── Observational (zero failures) ──
    verdict_case("observational_no_undecided_pass",
      "Every trial judged a pass.", "observational", 200, 0, 0),
    verdict_case("observational_failed_trial_fails_both_ways",
      "A trial the judge failed is a FAIL under either count, whatever the undecided trials.",
      "observational", 196, 1, 3),
    verdict_case("observational_undecided_only_inconclusive",
      "No failed trial and 3 undecided: FAIL as fails, PASS as passes. INCONCLUSIVE.",
      "observational", 197, 0, 3),
    verdict_case("observational_zero_trials",
      "No trials: INCONCLUSIVE under both counts, with no cause from the judge.",
      "observational", 0, 0, 0),

    # ── Regression against a judged baseline: the two extremes ──
    verdict_case("regression_no_undecided_either_side",
      "Neither side has undecided trials: one cutoff, one count.",
      "regression", 188, 12, 0, alpha = 0.05,
      baseline_passed = 475, baseline_failed = 25, baseline_undecided = 0),
    verdict_case("regression_extremes_agree_pass",
      "Undecided trials on both sides; the test passes even against the baseline with its undecided counted as passes.",
      "regression", 192, 4, 4, alpha = 0.05,
      baseline_passed = 470, baseline_failed = 25, baseline_undecided = 5),
    verdict_case("regression_extremes_agree_fail",
      "The test fails even with its own undecided counted as passes and the baseline's as fails.",
      "regression", 160, 36, 4, alpha = 0.05,
      baseline_passed = 470, baseline_failed = 25, baseline_undecided = 5),
    verdict_case("regression_extremes_disagree_inconclusive",
      "The undecided trials on the two sides are enough to move the test across the cutoff: INCONCLUSIVE.",
      "regression", 178, 10, 12, alpha = 0.05,
      baseline_passed = 460, baseline_failed = 25, baseline_undecided = 15),
    verdict_case("regression_baseline_undecided_only",
      "Only the baseline has undecided trials: the cutoff differs between the extremes, the test's count does not.",
      "regression", 184, 16, 0, alpha = 0.05,
      baseline_passed = 440, baseline_failed = 20, baseline_undecided = 40),

    # ── A trial's result from its checks in declared order ──
    trial_case("trial_all_pass",
      "Every check passes.", list(det("pass"), judge("pass"))),
    trial_case("trial_definite_fail_skips_later_judge",
      "A required deterministic check fails first: the judge after it is not asked and counts skipped.",
      list(det("fail"), judge("pass"))),
    trial_case("trial_judge_before_cheap_check_is_asked",
      "The judge is listed first, so it is asked on every trial; the later failure still makes the trial a fail. Order changed what was spent, not the result.",
      list(judge("pass"), det("fail"))),
    trial_case("trial_undecided_then_definite_fail",
      "An undecided judge does not stop evaluation; the later definite failure beats undecided.",
      list(judge("undecided"), det("fail"))),
    trial_case("trial_undecided_only",
      "No definite failure and one undecided judge: the trial is undecided.",
      list(det("pass"), judge("undecided"), det("pass"))),
    trial_case("trial_second_judge_skipped_after_first_fails",
      "The first judge fails the trial; the second judge is not asked.",
      list(judge("fail"), judge("pass"))),
    trial_case("trial_optional_failure_within_slack",
      "One optional check fails within a slack of 1: not a definite failure, so the judge is asked and the trial passes.",
      list(det("fail", optional = TRUE), judge("pass")), optional_slack = 1L),
    trial_case("trial_optional_failures_beyond_slack",
      "Two optional checks fail against a slack of 1: a definite failure, so the judge after them is skipped.",
      list(det("fail", optional = TRUE), det("fail", optional = TRUE), judge("pass")),
      optional_slack = 1L),
    trial_case("trial_every_deterministic_check_is_evaluated",
      "A deterministic check after a definite failure is still evaluated, so its standing is counted; only a judge is spared.",
      list(det("fail"), det("pass"), judge("pass"), det("fail"))),

    # ── Matching: the judge as a covariate ──
    match_case("matching_same_judge",
      "The same judge fingerprint on both sides: a match.",
      covariates("9c1e4a70b2d5"), covariates("9c1e4a70b2d5"),
      list(retry = list(attempts = 3L)), list(retry = list(attempts = 3L))),
    match_case("matching_changed_judge_is_non_match",
      "The run's identity differs from the baseline's only in judge:safe-advice: a non-match, and the changed covariate names the judge.",
      covariates("9c1e4a70b2d5"), covariates("e07b55a1c3f9"),
      list(retry = list(attempts = 3L)), list(retry = list(attempts = 3L))),
    match_case("matching_changed_judge_retry_is_still_match",
      "Only the judge's retry differs. Retry is outside the judge's fingerprint and lives in provenance, so the covariates are equal: a match.",
      covariates("9c1e4a70b2d5"), covariates("9c1e4a70b2d5"),
      list(retry = list(attempts = 1L)), list(retry = list(attempts = 5L, `delay-ms` = 500L)))
  )

  list(
    suite = "judged_criterion_verdict",
    description = paste(
      "Judged-criterion cases (informational). Three kinds, told apart by",
      "inputs.kind. `verdict`: the both-ways rule, the criterion's own rule",
      "applied with the undecided trials counted as fails and as passes;",
      "agreement is the verdict, disagreement is INCONCLUSIVE with cause",
      "decided-by-judge-failures; a regression criterion is decided at the",
      "two extremes over the baseline's and the test's undecided trials.",
      "`trial-result`: a trial's result from its checks in declared order,",
      "a judge not asked once the trial has definitely failed.",
      "`matching`: a judge as one configuration covariate, its retry",
      "outside the fingerprint."
    ),
    method = paste(
      "compliance/exact-binomial (k_min) and regression/fisher (the cutoff)",
      "as published, each evaluated on two counts; the observational rule of",
      "§1.4.5 likewise. No rule is new and no rule's version changes."
    ),
    tolerance = 0,
    cases = cases
  )
}
