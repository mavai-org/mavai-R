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
