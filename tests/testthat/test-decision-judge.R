test_that("normative and empirical choice judgements use the existing oracle", {
  root <- normalizePath(testthat::test_path("../.."))
  cases <- jsonlite::read_json(file.path(root, "inst/cases/judged_criterion_verdict.json"))$cases
  scenarios <- jsonlite::read_json(file.path(root, "inst/formats/corpus/decision-judge/population.json"))
  for (v in cases) {
    if (!(v$name %in% scenarios$rules)) next
    args <- v$inputs
    kind <- args$kind
    args$kind <- NULL
    if (kind == "trial-result") {
      result <- do.call(judged_trial_result, args)
      expect_identical(result$result, v$expected$result, info = v$name)
      expect_equal(unlist(result$standings), unlist(v$expected$standings), info = v$name)
    } else {
      result <- do.call(judged_criterion_verdict, args)
      expect_identical(result$verdict, v$expected$verdict, info = v$name)
      expect_identical(result$verdict_undecided_as_fails, v$expected$verdict_undecided_as_fails)
      expect_identical(result$verdict_undecided_as_passes, v$expected$verdict_undecided_as_passes)
    }
  }
  expect_identical(judged_criterion_verdict("compliance", 8, 1, 1, 0.5, 0.05)$cause,
                   "decided-by-judge-failures")
  expect_identical(judged_criterion_verdict("observational", 0, 0, 10)$verdict, "INCONCLUSIVE")
})

test_that("choice XML admits historical reasoning and rejects incompatible evidence", {
  root <- normalizePath(testthat::test_path("../.."))
  interchange <- file.path(root, "inst/interchange")
  xsd <- xml2::read_xml(file.path(root, "schema/verdict-1.15.xsd"))
  for (p in Sys.glob(file.path(interchange, "verdict-1.12-judged-*.xml"))) {
    expect_true(xml2::xml_validate(xml2::read_xml(p), xsd))
  }
  doc <- xml2::read_xml(file.path(interchange, "verdict-1.15-museum-choice.xml"))
  selected <- xml2::xml_find_first(doc, "//*[local-name()='selected']")
  xml2::xml_set_attr(selected, "probability", "1.1")
  expect_false(suppressWarnings(xml2::xml_validate(doc, xsd)))
})

test_that("skipping and sparse input checks preserve independent criterion results", {
  cases <- jsonlite::read_json(testthat::test_path(
    "../../inst/formats/corpus/decision-judge/check-order.json"))
  for (v in cases) {
    for (criterion in v$criteria) {
      checks <- lapply(criterion$checks, function(x) list(
        judge = !is.null(x$judge), optional = x$optional, outcome = x$outcome))
      actual <- judged_trial_result(checks, optional_slack = v$slack)
      expect_identical(actual$result, criterion$result, info = v$id)
      expect_equal(unlist(actual$standings), unlist(criterion$outcomes))
      asked <- Filter(Negate(is.null), Map(function(x, s)
        if (s != "skipped") x$judge, criterion$checks, actual$standings))
      expect_equal(unlist(asked), unlist(criterion$calls))
    }
  }
})

test_that("the baseline records eligibility and keeps bounded evidence private", {
  root <- normalizePath(testthat::test_path("../.."))
  file <- file.path(root, "inst/interchange/baseline-museum-choice.yaml")
  doc <- yaml::read_yaml(file, handlers = list(seq = as.list))
  valid <- jsonvalidate::json_validator(file.path(root, "schema/mavai-baseline-1.schema.json"),
                                       engine = "ajv")
  accepts <- function(record) isTRUE(valid(jsonlite::toJSON(record, auto_unbox = TRUE, digits = NA)))
  expect_true(accepts(doc))
  doc$decisionJudgeIdentity[[1]] <- list(state = "unresolved")
  expect_true(accepts(doc))
  doc$decisionJudgeIdentity[[1]] <- list(state = "verified", deployment = "local")
  expect_false(accepts(doc))
  doc$decisionJudgeIdentity[[1]] <- list(state = "unresolved", revision = "unknown")
  expect_false(accepts(doc))
  doc$decisionJudgeIdentity <- NULL
  e <- doc$criteria$agrees$judgeEvidence[[1]]$examples
  doc$criteria$agrees$judgeEvidence[[1]]$examples <- c(e, e[1])
  expect_false(accepts(doc))
  e[[1]]$evidence$response <- "private exchange"
  doc$criteria$agrees$judgeEvidence[[1]]$examples <- e
  expect_false(accepts(doc))
})

test_that("duplicate verdict labels are rejected before mapping construction", {
  duplicate <- 'labels: {pass: ok, fail: wrong, cannot-judge: unsure, pass: again}'
  expect_error(yaml::yaml.load(duplicate), "Duplicate map key")
})
