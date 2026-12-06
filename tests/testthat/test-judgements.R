# The judge artefacts under inst/judgements/: the judgement schema compiles,
# the stock registry names files that exist, and every golden request is
# consistent with its own stated rule.

judgements_dir <- function() {
  candidates <- c(
    file.path("..", "..", "inst", "judgements"),
    system.file("judgements", package = "mavai.r")
  )
  candidates[nzchar(candidates) & dir.exists(candidates)][1]
}

test_that("the judgement schema compiles and decides the three verdicts", {
  skip_if_not_installed("jsonvalidate")
  dir <- judgements_dir()
  validator <- jsonvalidate::json_validator(
    file.path(dir, "mavai-judgement-1.schema.json"), engine = "ajv"
  )
  expect_true(validator('{"reasoning": "r", "verdict": "pass"}'))
  expect_true(validator('{"reasoning": "r", "verdict": "fail"}'))
  expect_true(validator('{"reasoning": "r", "verdict": "cannot-judge"}'))
  expect_false(validator('{"reasoning": "r", "verdict": "maybe"}'))
  expect_false(validator('{"verdict": "pass"}'))
  expect_false(validator('{"reasoning": "r", "verdict": "pass", "score": 3}'))
})

test_that("the stock registry names existing texts and a rubric statement each", {
  skip_if_not_installed("yaml")
  dir <- judgements_dir()
  stock <- yaml::read_yaml(file.path(dir, "stock.yaml"))[["stock"]]
  ids <- vapply(stock, function(e) e[["id"]], "")
  expect_setequal(ids, c("judge/equivalent@1", "judge/answers-the-question@1",
                         "judge/refused@1"))
  for (entry in stock) {
    expect_true(file.exists(file.path(dir, entry[["file"]])), info = entry[["id"]])
    expect_true(entry[["rubric"]] %in% c("required", "none"), info = entry[["id"]])
    expect_match(entry[["id"]], "^judge/[a-z0-9]+(-[a-z0-9]+)*@[1-9][0-9]*$")
  }
})

test_that("every golden request is the fixed text and one object of strings", {
  dir <- judgements_dir()
  fixed <- sub("\n$", "", paste(readLines(
    file.path(dir, "request", "fixed-text-1.txt"), encoding = "UTF-8", warn = FALSE
  ), collapse = "\n"))
  golden <- jsonlite::fromJSON(
    file.path(dir, "request", "golden-requests-1.json"), simplifyVector = FALSE
  )
  expect_gte(length(golden[["cases"]]), 6L)
  for (case in golden[["cases"]]) {
    message_text <- case[["userMessage"]]
    prefix <- paste0(fixed, "\n\n")
    expect_true(startsWith(message_text, prefix), info = case[["name"]])
    object <- jsonlite::fromJSON(
      substring(message_text, nchar(prefix) + 1L), simplifyVector = FALSE
    )
    has_rubric <- !is.null(case[["rubric"]])
    expected_keys <- if (has_rubric) c("input", "response", "rubric") else c("input", "response")
    expect_identical(names(object), expected_keys, info = case[["name"]])
    for (key in expected_keys) {
      expect_true(is.character(object[[key]]) && length(object[[key]]) == 1L,
                  info = paste(case[["name"]], key))
      expect_identical(object[[key]], case[[key]], info = paste(case[["name"]], key))
    }
  }
})

test_that("every fingerprint case is the digest of its canonical text", {
  skip_if_not_installed("digest")
  dir <- judgements_dir()
  path <- file.path(dir, "fingerprints-1.json")
  cases <- jsonlite::fromJSON(path, simplifyVector = FALSE)[["cases"]]
  expect_gte(length(cases), 8L)
  never_members <- c("retry", "pacing", "budget")
  for (case in cases) {
    canonical <- enc2utf8(case[["canonical"]])
    digest <- digest::digest(canonical, algo = "sha256", serialize = FALSE)
    expect_identical(substr(digest, 1L, 12L), case[["fingerprint"]], info = case[["name"]])
    # The canonical text is the configuration: the same members, sorted, none null.
    parsed <- jsonlite::fromJSON(canonical, simplifyVector = FALSE)
    configuration <- case[["configuration"]]
    expect_identical(names(parsed), sort(names(configuration), method = "radix"),
                     info = case[["name"]])
    expect_false(any(never_members %in% names(parsed)), info = case[["name"]])
    expect_false(any(vapply(parsed, is.null, NA)), info = case[["name"]])
    expect_false(grepl("[ \n]\"[a-z-]+\":|: |, \"", sub("\"(request-template|system-prompt)\":\".*", "", canonical)),
                 info = case[["name"]])
    for (key in names(configuration)) {
      expect_equal(parsed[[key]], configuration[[key]], info = paste(case[["name"]], key))
    }
  }
  by_name <- stats::setNames(cases, vapply(cases, function(case) case[["name"]], ""))
  expect_identical(by_name[["temperature-zero-as-float"]][["fingerprint"]],
                   by_name[["temperature-zero-as-integer"]][["fingerprint"]])
  expect_false(identical(by_name[["every-key"]][["fingerprint"]],
                         by_name[["temperature-differs"]][["fingerprint"]]))
  stock <- paste0(paste(readLines(file.path(dir, "stock", "answers-the-question@1.md"),
                                  encoding = "UTF-8", warn = FALSE), collapse = "\n"), "\n")
  expect_identical(by_name[["stock-answers-the-question"]][["configuration"]][["system-prompt"]],
                   stock)
})

test_that("every templated request is what the oracle renders", {
  path <- file.path(judgements_dir(), "request", "templated-requests-1.json")
  templated <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  expect_gte(length(templated[["cases"]]), 10L)
  for (case in templated[["cases"]]) {
    expect_null(judge_request_template_refusal(case[["template"]]), info = case[["name"]])
    rendered <- judge_request_render(
      case[["template"]], case[["input"]], case[["response"]], case[["rubric"]]
    )
    expect_identical(enc2utf8(rendered), enc2utf8(case[["userMessage"]]), info = case[["name"]])
  }
  names <- vapply(templated[["cases"]], function(case) case[["name"]], character(1))
  by_name <- stats::setNames(templated[["cases"]], names)
  expect_false(grepl("Must not reveal", sub("RUBRIC: .*$", "", by_name[["one-pass"]][["userMessage"]])))
  expect_true(endsWith(by_name[["rubric-absent-is-empty"]][["userMessage"]], "Reference: "))
})

test_that("every refused template is refused for the reason named", {
  path <- file.path(judgements_dir(), "request", "templated-requests-1.json")
  templated <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  expect_gte(length(templated[["refused"]]), 6L)
  for (case in templated[["refused"]]) {
    expect_identical(
      judge_request_template_refusal(case[["template"]]), case[["refusal"]],
      info = case[["name"]]
    )
  }
})

test_that("a templated judge's fingerprint has the template and no layout", {
  path <- file.path(judgements_dir(), "fingerprints-1.json")
  cases <- jsonlite::fromJSON(path, simplifyVector = FALSE)[["cases"]]
  names <- vapply(cases, function(case) case[["name"]], character(1))
  by_name <- stats::setNames(cases, names)
  templated <- by_name[["request-template"]][["configuration"]]
  expect_true("request-template" %in% names(templated))
  expect_false("request-layout" %in% names(templated))
  expect_false(identical(by_name[["request-template"]][["fingerprint"]],
                         by_name[["request-template-differs"]][["fingerprint"]]))
})
