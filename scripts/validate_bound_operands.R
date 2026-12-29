# Cross-check the hand-authored execution and identity labels against the
# source inputs. Reader conformance (warning emission, sampling and dispatch)
# is downstream; this check runs during ordinary offline format validation.
validate_bound_operands <- function() {
  root <- "inst/formats/corpus"
  read_case <- function(name) yaml::read_yaml(file.path(root, "valid", name))
  labels <- yaml::read_yaml(file.path(root, "bindings/trials.yaml"))
  valid <- function(x) ifelse(x, "pass", "fail")
  retrieval <- labels$retrieval
  for (name in retrieval$contracts) {
    doc <- read_case(name)
    scores <- vapply(retrieval$observations, function(obs) {
      entry <- doc$inputs[[obs$inputIndex + 1L]]
      form <- doc$criteria[[1]]$postconditions[[1]]
      stopifnot(identical(form$parses, "ids"))
      expected <- if (is.null(entry$expected)) {
        ref <- doc$criteria[[1]]$postconditions[[2]][["equals-set"]]
        entry$values[[ref[["from-input"]]]]
      } else entry$expected[["equals-set"]]
      selected <- jsonlite::fromJSON(retrieval$serviceResponse)
      score <- valid(if (is.null(entry$expected)) setequal(expected, selected)
                     else identical(sort(unlist(expected)), sort(selected)))
      stopifnot(score == obs[["equals-set"]], score == obs[["expected-passages"]])
      score
    }, "")
    warnings <- as.integer(any(vapply(doc$inputs, function(x) !is.null(x$expected), TRUE)))
    stopifnot(sum(scores == "pass") == retrieval$criterionCounts$pass,
              sum(scores == "fail") == retrieval$criterionCounts$fail,
              warnings == retrieval$warningsPerLoad[[match(name, retrieval$contracts)]])
  }

  validate_set_equality(file.path(root, "bindings/set-equality.json"))

  mixed <- labels$mixed
  doc <- read_case(mixed$contract)
  for (obs in mixed$observations) {
    entry <- doc$inputs[[obs$inputIndex + 1L]]
    criterion <- doc$criteria[[1]]
    held <- grepl(entry$values[[criterion$contains[["from-input"]]]],
                  mixed$serviceResponse, fixed = TRUE)
    optional <- entry$expected
    if (!is.null(optional)) stopifnot(isTRUE(optional$optional))
    legacy <- if (is.null(optional)) "skipped" else
      valid(grepl(optional$contains, mixed$serviceResponse, fixed = TRUE))
    stopifnot(valid(held) == obs$criterionCheck, legacy == obs$legacyOptionalCheck,
              valid(held && as.integer(legacy == "fail") <= criterion[["optional-slack"]]) == obs$correct)
  }
  sparse <- read_case(labels$legacyJudge$contract)
  calls <- vapply(sparse$inputs, function(entry) {
    if (!is.list(entry) || is.null(entry$expected)) return(0L)
    forms <- entry$expected
    if (!is.null(names(forms))) forms <- list(forms)
    sum(vapply(forms, function(f) identical(f$judge, "equivalent"), TRUE))
  }, 0L)
  stopifnot(identical(unname(calls), labels$legacyJudge$equivalentCallsByInput))

  identity <- jsonlite::fromJSON(file.path(root, "bindings/identity.json"), simplifyVector = FALSE)
  hashes <- vapply(identity$vectors, function(v) {
    rows <- lapply(v$resolvedEntries, function(pair) {
      check <- if (v$kind == "set") {
        members <- lapply(sort(unique(unlist(pair[[2]])), method = "radix"),
                          function(item) list("string", item))
        list("expected-passages", 1L, "equals-set", "ids", "$[*]", NULL, FALSE, NULL, members)
      } else {
        list("equivalent", 0L, "judge", "raw", NULL, "equivalent", FALSE, NULL, pair[[2]])
      }
      first <- if (v$kind == "set") {
        list("expected-passages", 0L, "parses", "raw", NULL, NULL, FALSE, NULL, "ids")
      } else {
        list("answered", 0L, "judge", "raw", NULL, "answered", FALSE, NULL, NULL)
      }
      list(pair[[1]], list(first, check))
    })
    keys <- vapply(rows, function(r) as.character(jsonlite::toJSON(r, auto_unbox = TRUE, null = "null")), "")
    canonical <- list(identity$covariate, rows[order(keys, method = "radix")])
    stopifnot(identical(jsonlite::fromJSON(v$preimage, simplifyVector = FALSE), canonical),
              identical(digest::digest(v$preimage, algo = "sha256", serialize = FALSE), v$digest))
    v$digest
  }, "")
  names(hashes) <- vapply(identity$vectors, function(v) v$name, "")
  groups <- lapply(identity$matchGroups, unlist)
  stopifnot(setequal(unlist(groups), names(hashes)))
  representatives <- vapply(groups, function(g) {
    values <- unique(hashes[g])
    stopifnot(length(values) == 1L)
    unname(values)
  }, "")
  stopifnot(!anyDuplicated(representatives))
  # A worked baseline is also a resolver input. Check its actual byte digest.
  example <- function(mode) yaml::read_yaml(sprintf("inst/interchange/%s-bound-passages.yaml", mode))
  baseline <- example("baseline")
  baseline_lines <- readLines("inst/interchange/baseline-bound-passages.yaml")
  body <- paste0(paste(baseline_lines[!startsWith(baseline_lines, "contentFingerprint:")], collapse = "\n"), "\n")
  stopifnot(identical(baseline$contentFingerprint,
                      paste0("sha256:", digest::digest(body, algo = "sha256", serialize = FALSE))),
            identical(baseline$covariateProfile[[identity$covariate]], unname(hashes["retrieval"])))
  measured <- baseline$criteria[["expected-passages"]]
  checks <- measured$standings$rows
  stopifnot(measured$successes == retrieval$criterionCounts$pass,
            measured$trials - measured$successes == retrieval$criterionCounts$fail)
  for (statistics in list(example("explore")$statistics, example("optimize")$iterations[[1]]$statistics)) {
    criterion <- statistics$criteria[["expected-passages"]]
    stopifnot(identical(checks, criterion$standings$rows),
              criterion$pass == measured$successes, criterion$fail == measured$trials - measured$successes)
  }
  failed <- Filter(function(r) r$failed > 0L, checks)
  stopifnot(length(failed) == 1L, failed[[1]]$inputIndex == 1L,
            setequal(jsonlite::fromJSON(failed[[1]]$expected), c("tickets", "hours")),
            identical(jsonlite::fromJSON(failed[[1]]$observed[[1]]$excerpt), "hours"))
  cat("ok    bound retrieval, sparse legacy scoring and assessment identity vectors\n")
}

validate_set_equality <- function(path) {
  cases <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  # Keep the type of each JSON scalar, including null, when comparing occurrences.
  scalar_key <- function(x) as.character(jsonlite::toJSON(x, auto_unbox = TRUE, null = "null"))
  for (case in cases$scoring) {
    expected <- sort(vapply(case$expected, scalar_key, ""), method = "radix")
    selected <- sort(vapply(case$selected, scalar_key, ""), method = "radix")
    stopifnot(identical(setequal(expected, selected), case$bound),
              identical(identical(expected, selected), case$literal),
              identical(case$literal, case$legacy))
  }
  # Identity vectors contain arrays and scalar leaves only.
  encode <- function(x) {
    if (!is.list(x)) return(scalar_key(x))
    paste0("[", paste(vapply(x, encode, ""), collapse = ", "), "]")
  }
  for (case in cases$identity) {
    values <- sort(unlist(case$expected), method = "radix")
    counted <- case$comparison == "multiset" ||
      (case$comparison == "occurrences" && anyDuplicated(values) > 0L)
    pairs <- lapply(if (counted) values else unique(values), function(x) list("string", x))
    operand <- if (counted) list("multiset", pairs) else pairs
    first <- list("correct", 0L, "contains", "raw", NULL, NULL, FALSE, NULL, "a")
    second <- list("correct", 1L, case$operator, "ids", "$[*]", NULL, FALSE, NULL, operand)
    preimage <- encode(list("mavai:assessment/1", list(list("question", list(first, second)))))
    stopifnot(identical(operand, case$effectiveOperand),
              identical(digest::digest(preimage, algo = "sha256", serialize = FALSE), case$digest))
  }
}
