# The interchange schemas and worked examples are published artefacts
# (interchange-vX.Y.Z.zip); this test is the build step that refuses to let
# an invalid schema or a drifted example ship. The validation logic lives in
# scripts/validate_interchange.R (single source, also run by release CI);
# the negative cases here prove the validator refuses, not just accepts.

skip_if_not_installed("jsonvalidate")
skip_if_not_installed("yaml")

repo_root <- normalizePath(file.path(testthat::test_path(), "..", ".."))

test_that("interchange schemas compile and all worked examples validate", {
  old_wd <- setwd(repo_root)
  on.exit(setwd(old_wd), add = TRUE)
  result <- suppressWarnings(system2(
    "Rscript", file.path("scripts", "validate_interchange.R"),
    stdout = TRUE, stderr = TRUE
  ))
  status <- attr(result, "status")
  expect_true(is.null(status) || status == 0L,
              info = paste(result, collapse = "\n"))
})

test_that("the explore validator refuses a mapping-shaped failureDistribution", {
  # The withdrawn pre-amendment shape (failure counts keyed by check name)
  # must no longer validate: keys derived from input content are what made
  # emitted artefacts exceed YAML's implicit-key limit.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  doc$statistics$failureDistribution <- list(`valid-json` = 2L)
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the explore validator refuses an entry without a condition", {
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  doc$statistics$failureDistribution <- list(list(count = 2L))
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the explore validator refuses an over-bound condition identity", {
  # 256 characters is the key-discipline bound; emitters truncate above it.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  doc$statistics$failureDistribution <- list(
    list(condition = strrep("x", 257L), count = 2L)
  )
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the explore validator refuses a standings row without the optional flag", {
  # Every standings row states whether its check is optional — explicitly,
  # so consumers can flag partial credit without reading the contract.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  doc$statistics$criteria$`valid-json`$standings$rows[[1]]$optional <- NULL
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the explore validator refuses a bare-fraction optional slack", {
  # The declared budget travels verbatim: digits, or digits + %. A bare
  # fraction ("0.2") is refused at authoring time by the contract format and
  # must not appear in an artefact either.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  doc$statistics$criteria$`valid-json`$standings$optionalSlack <- "0.2"
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the verdict-1.3 XSD refuses a standings row without the optional flag", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.3.xsd"))
  body <- readLines(
    file.path(repo_root, "inst", "interchange", "verdict-1.3-typical.xml")
  )
  mutated <- sub(' optional="false" passed="20" failed="0" skipped="0" observed-fraction="1.0" />',
                 ' passed="20" failed="0" skipped="0" observed-fraction="1.0" />',
                 body)
  expect_false(isTRUE(xml2::xml_validate(
    xml2::read_xml(paste(mutated, collapse = "\n")), xsd
  )))
})

test_that("a verdict-1.3 record without the standings element remains valid", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.3.xsd"))
  doc <- xml2::read_xml(
    file.path(repo_root, "inst", "interchange", "verdict-1.3-typical.xml")
  )
  standings <- xml2::xml_find_first(
    doc, ".//d1:postcondition-standings", xml2::xml_ns(doc)
  )
  xml2::xml_remove(standings)
  expect_true(isTRUE(xml2::xml_validate(doc, xsd)))
})

test_that("the explore validator refuses an exemplar without its held flag", {
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  rows <- doc$statistics$criteria$`valid-json`$standings$rows
  structured <- which(vapply(rows, function(r) !is.null(r$observed), logical(1)))[1]
  row <- rows[[structured]]
  obs <- lapply(row$observed, as.list)
  obs[[1]][["held"]] <- NULL
  row["observed"] <- list(obs)
  doc$statistics$criteria$`valid-json`$standings$rows[[structured]] <- row
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the explore validator refuses an over-bound obtained excerpt", {
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  rows <- doc$statistics$criteria$`valid-json`$standings$rows
  structured <- which(vapply(rows, function(r) !is.null(r$observed), logical(1)))[1]
  row <- rows[[structured]]
  obs <- lapply(row$observed, as.list)
  obs[[1]][["excerpt"]] <- strrep("x", 257L)
  row["observed"] <- list(obs)
  doc$statistics$criteria$`valid-json`$standings$rows[[structured]] <- row
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("a verdict-1.4 record with unstructured rows remains valid", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.4.xsd"))
  # The 1.3 worked example, restamped 1.4: every row unstructured — valid.
  body <- readLines(
    file.path(repo_root, "inst", "interchange", "verdict-1.3-typical.xml")
  )
  restamped <- sub('version="1.3"', 'version="1.4"', body)
  expect_true(isTRUE(xml2::xml_validate(
    xml2::read_xml(paste(restamped, collapse = "\n")), xsd
  )))
})

test_that("the explore validator refuses an empty configuration name", {
  # The name is stated only when authored. An empty string is neither
  # authored nor absent — it is a name a consumer would faithfully show a
  # reader, who would learn nothing. Absence is how an author says nothing.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  doc$configurationName <- ""
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))

  # Prose is bounded, like every other displayable value in the format.
  doc$configurationName <- strrep("x", 257)
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))

  # Absent is valid: an emitter that has not adopted the field, or an author
  # who named nothing, still emits conformant documents.
  doc$configurationName <- NULL
  expect_true(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("a configuration name is not identity — two documents may share one", {
  # Prose carries no uniqueness guarantee. Two configurations stating the
  # same name stay two configurations, distinguished by `configuration`.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  sibling <- doc
  sibling$configuration <- "small-model_t0.9"
  expect_true(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
  expect_true(validator(jsonlite::toJSON(sibling, auto_unbox = TRUE, digits = NA)))
})

test_that("the explore validator refuses a negated base-configuration marker", {
  # The marker is stated only on the base, and only ever as true: `false`
  # would invite consumers to read absence as a stated "not the base",
  # when absence means the emitter said nothing at all.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  doc$baseConfiguration <- FALSE
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))

  # Absent is valid: an emitter that has not adopted the field still emits
  # conformant documents.
  doc$baseConfiguration <- NULL
  expect_true(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the explore validator refuses an unknown failure kind", {
  # The discriminator is closed: `delivery` or `evaluated`. A third value
  # invented by an emitter is a distinction no consumer knows how to render,
  # and would arrive as one that reads plausibly rather than as a refusal.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-mixed-delivery.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  doc$statistics$failureDistribution[[1]]$kind <- "partial"
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the explore validator refuses a free-text delivery cause", {
  # The whole point of the amendment: a delivery entry's condition is drawn
  # from the closed cause vocabulary. The message below is what the emitters
  # used to put there — unbounded, ungroupable, and carrying an endpoint.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-nothing-delivered.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  doc$statistics$failureDistribution[[1]]$condition <-
    "service unreachable at https://gateway.example/v1/chat/completions: timed out"
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))

  # And a cause from the vocabulary is accepted in its place.
  doc$statistics$failureDistribution[[1]]$condition <- "peer-timeout"
  expect_true(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("an ordinary condition is unconstrained where no kind is stated", {
  # The vocabulary binds delivery entries only. A pre-amendment document —
  # every entry a declared condition, no kind anywhere — is still valid, and
  # a consumer reads that absence as "not stated", never as "evaluated".
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-explore-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "explore-typical.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  expect_null(doc$statistics$failureDistribution[[1]]$kind)
  expect_true(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))

  # An evaluated-kind entry states its condition as before: naming the kind
  # constrains nothing that was not already constrained.
  doc$statistics$failureDistribution[[1]]$kind <- "evaluated"
  expect_true(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the optimize and baseline validators carry the same rule", {
  # One entry shape across the family: an amendment that reached only the
  # format a report happens to read is how the last one went unnoticed.
  for (format in c("mavai-optimize-1", "mavai-baseline-1")) {
    validator <- jsonvalidate::json_validator(
      file.path(repo_root, "schema", paste0(format, ".schema.json")),
      engine = "ajv"
    )
    example <- if (format == "mavai-optimize-1") "optimize-typical.yaml" else "baseline-typical.yaml"
    doc <- yaml::read_yaml(
      file.path(repo_root, "inst", "interchange", example),
      handlers = list(seq = function(x) as.list(x), "null" = function(x) NA)
    )
    entry <- list(condition = "unreachable", kind = "delivery", count = 1L)
    if (format == "mavai-optimize-1") {
      doc$iterations[[1]]$statistics$failureDistribution <- list(entry)
    } else {
      doc$criteria[[1]]$failureDistribution <- list(entry)
    }
    expect_true(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA, na = "null")),
                info = format)

    entry$condition <- "the gateway said no"
    if (format == "mavai-optimize-1") {
      doc$iterations[[1]]$statistics$failureDistribution <- list(entry)
    } else {
      doc$criteria[[1]]$failureDistribution <- list(entry)
    }
    expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA, na = "null")),
                 info = format)
  }
})

test_that("the verdict-1.5 XSD refuses an unknown failure kind", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.5.xsd"))
  body <- readLines(
    file.path(repo_root, "inst", "interchange", "verdict-1.5-typical.xml")
  )
  mutated <- sub('kind="delivery"', 'kind="partial"', body, fixed = TRUE)
  expect_false(isTRUE(xml2::xml_validate(
    xml2::read_xml(paste(mutated, collapse = "\n")), xsd
  )))
})

test_that("a 1.4-shaped check is a valid 1.5 check", {
  # The attribute is optional, so an emitter that has not adopted the kind
  # still writes conformant 1.5 records.
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.5.xsd"))
  body <- readLines(
    file.path(repo_root, "inst", "interchange", "verdict-1.5-typical.xml")
  )
  mutated <- gsub(' kind="delivery"| kind="evaluated"', "", body)
  expect_true(isTRUE(xml2::xml_validate(
    xml2::read_xml(paste(mutated, collapse = "\n")), xsd
  )))
})

test_that("the verdict-1.6 XSD refuses an unknown postcondition provenance", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.6.xsd"))
  body <- readLines(
    file.path(repo_root, "inst", "interchange", "verdict-1.6-typical.xml")
  )
  mutated <- sub('provenance="input"', 'provenance="reviewer"', body, fixed = TRUE)
  expect_false(isTRUE(xml2::xml_validate(
    xml2::read_xml(paste(mutated, collapse = "\n")), xsd
  )))
})

test_that("a 1.5-shaped record is a valid 1.6 record", {
  # Both 1.6 additions are optional, so an emitter that has adopted
  # neither still writes conformant 1.6 records: a row without the
  # provenance means "criterion", and a record without the inputs block
  # names its inputs structurally, as it always did.
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.6.xsd"))
  body <- readLines(
    file.path(repo_root, "inst", "interchange", "verdict-1.6-typical.xml")
  )
  mutated <- gsub(' provenance="criterion"| provenance="input"', "", body)
  mutated <- mutated[!grepl("<inputs>|<input index=|</inputs>", mutated)]
  expect_true(isTRUE(xml2::xml_validate(
    xml2::read_xml(paste(mutated, collapse = "\n")), xsd
  )))
})

test_that("the verdict-1.6 XSD requires an input's index and excerpt", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.6.xsd"))
  body <- readLines(
    file.path(repo_root, "inst", "interchange", "verdict-1.6-typical.xml")
  )
  mutated <- sub(
    '<input index="0" excerpt="offer-letter-standard.pdf" />',
    '<input index="0" />',
    body,
    fixed = TRUE
  )
  expect_false(isTRUE(xml2::xml_validate(
    xml2::read_xml(paste(mutated, collapse = "\n")), xsd
  )))
})

test_that("the verdict-1.7 XSD requires the methodology version", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.7.xsd"))
  body <- readLines(file.path(repo_root, "inst", "interchange", "verdict-1.7-typical.xml"))
  mutated <- sub(' methodology-version="1.5.0"', "", body, fixed = TRUE)
  expect_false(isTRUE(xml2::xml_validate(xml2::read_xml(paste(mutated, collapse = "\n")), xsd)))
})

test_that("the verdict-1.7 XSD refuses an unknown decision rule or configuration error", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.7.xsd"))
  typical <- readLines(file.path(repo_root, "inst", "interchange", "verdict-1.7-typical.xml"))
  mutated <- gsub('decision-rule="regression/fisher"', 'decision-rule="regression/score-cc"', typical, fixed = TRUE)
  expect_false(isTRUE(xml2::xml_validate(xml2::read_xml(paste(mutated, collapse = "\n")), xsd)))
  refused <- readLines(file.path(repo_root, "inst", "interchange", "verdict-1.7-refused.xml"))
  mutated <- sub('configuration-error="TEST_LARGER_THAN_BASELINE COMPLIANCE_INFEASIBLE"',
                 'configuration-error="TEST_LARGER_THAN_BASELINE TOO_SMALL"', refused, fixed = TRUE)
  expect_false(isTRUE(xml2::xml_validate(xml2::read_xml(paste(mutated, collapse = "\n")), xsd)))
  mutated <- sub('configuration-error="TEST_LARGER_THAN_BASELINE COMPLIANCE_INFEASIBLE"',
                 'configuration-error=""', refused, fixed = TRUE)
  expect_false(isTRUE(xml2::xml_validate(xml2::read_xml(paste(mutated, collapse = "\n")), xsd)))
})

test_that("the verdict-1.7 XSD has no bar element: two criteria carry the two questions", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.7.xsd"))
  two <- readLines(file.path(repo_root, "inst", "interchange", "verdict-1.7-two-criteria.xml"))
  expect_true(isTRUE(xml2::xml_validate(xml2::read_xml(paste(two, collapse = "\n")), xsd)))
  mutated <- sub('required-pass="97" />', 'required-pass="97"><bar kind="normative" /></criterion>', two, fixed = TRUE)
  expect_false(identical(mutated, two))
  expect_false(isTRUE(xml2::xml_validate(xml2::read_xml(paste(mutated, collapse = "\n")), xsd)))
})

test_that("a 1.6-shaped record is not a 1.7 record, and 1.6 still validates its own", {
  skip_if_not_installed("xml2")
  xsd17 <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.7.xsd"))
  body <- readLines(file.path(repo_root, "inst", "interchange", "verdict-1.6-typical.xml"))
  restamped <- sub('version="1.6"', 'version="1.7"', body, fixed = TRUE)
  expect_false(isTRUE(xml2::xml_validate(xml2::read_xml(paste(restamped, collapse = "\n")), xsd17)))
  xsd16 <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.6.xsd"))
  expect_true(isTRUE(xml2::xml_validate(xml2::read_xml(paste(body, collapse = "\n")), xsd16)))
})

test_that("verdict-1.7 carries the latency dimension's verdict beside the functional composite", {
  skip_if_not_installed("xml2")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.7.xsd"))
  lf <- readLines(file.path(repo_root, "inst", "interchange", "verdict-1.7-latency-fail.xml"))
  doc <- xml2::read_xml(paste(lf, collapse = "\n"))
  expect_true(isTRUE(xml2::xml_validate(doc, xsd)))
  ns <- xml2::xml_ns(doc)
  expect_identical(xml2::xml_attr(xml2::xml_find_first(doc, "//d1:latency", ns), "verdict"), "FAIL")
  expect_identical(xml2::xml_attr(xml2::xml_find_first(doc, "//d1:composite", ns), "value"), "PASS")
  expect_identical(xml2::xml_attr(xml2::xml_find_first(doc, "/d1:verdict-record/d1:verdict", ns), "value"), "FAIL")
  mutated <- sub('verdict="FAIL">', 'verdict="MAYBE">', lf, fixed = TRUE)
  expect_false(isTRUE(xml2::xml_validate(xml2::read_xml(paste(mutated, collapse = "\n")), xsd)))
})

test_that("a verdict-1.7 or 1.8 latency evaluation has a threshold unless it is saturated", {
  # XSD 1.0 cannot state this co-constraint, so the worked examples carry it
  # here: threshold-ms is absent exactly when status is SATURATED, and a
  # saturated evaluation is baseline-derived with no baseline rank.
  skip_if_not_installed("xml2")
  repo_root <- testthat::test_path("..", "..")
  examples <- Sys.glob(file.path(repo_root, "inst", "interchange", "verdict-1.[78]-*.xml"))
  expect_gt(length(examples), 0L)
  saw_saturated <- FALSE
  for (f in examples) {
    doc <- xml2::read_xml(f)
    for (e in xml2::xml_find_all(doc, "//*[local-name()='evaluation']")) {
      saturated <- identical(xml2::xml_attr(e, "status"), "SATURATED")
      saw_saturated <- saw_saturated || saturated
      expect_identical(is.na(xml2::xml_attr(e, "threshold-ms")), saturated, info = basename(f))
      if (saturated) {
        expect_identical(xml2::xml_attr(e, "provenance"), "baseline-derived", info = basename(f))
        expect_true(is.na(xml2::xml_attr(e, "baseline-rank")), info = basename(f))
      }
    }
  }
  expect_true(saw_saturated)
})

test_that("a verdict-1.7 or 1.8 criterion decided by a pass-rate rule states the count it needed", {
  # 0.11.2: every criterion row decided by regression/fisher or
  # compliance/exact-binomial carries required-pass, its verdict agrees with
  # pass >= required-pass, and a regression row's count is the oracle's Fisher
  # cutoff for the record's baseline and test size. (A compliance row's alpha
  # is not in the record, so its count is checked for consistency only.)
  skip_if_not_installed("xml2")
  repo_root <- testthat::test_path("..", "..")
  examples <- Sys.glob(file.path(repo_root, "inst", "interchange", "verdict-1.[78]-*.xml"))
  rules <- c("regression/fisher", "compliance/exact-binomial")
  seen <- character()
  for (f in examples) {
    doc <- xml2::read_xml(f)
    baseline <- xml2::xml_find_first(doc, "//*[local-name()='baseline']")
    execution <- xml2::xml_find_first(doc, "//*[local-name()='execution']")
    for (row in xml2::xml_find_all(doc, "//*[local-name()='criterion']")) {
      rule <- xml2::xml_attr(row, "decision-rule")
      if (is.na(rule) || !rule %in% rules) next
      seen <- c(seen, rule)
      required <- as.integer(xml2::xml_attr(row, "required-pass"))
      expect_false(is.na(required), info = basename(f))
      passed <- as.integer(xml2::xml_attr(row, "pass")) >= required
      expect_identical(xml2::xml_attr(row, "verdict"), if (passed) "PASS" else "FAIL", info = basename(f))
      if (rule == "regression/fisher") {
        n_b <- as.integer(xml2::xml_attr(baseline, "samples"))
        k_b <- as.integer(round(as.numeric(xml2::xml_attr(baseline, "baseline-rate")) * n_b))
        alpha <- 1 - as.numeric(xml2::xml_attr(execution, "confidence"))
        n_t <- as.integer(xml2::xml_attr(row, "total"))
        expect_identical(required, as.integer(fisher_cutoff(k_b, n_b, n_t, alpha)), info = basename(f))
      }
    }
  }
  expect_setequal(unique(seen), rules)
})

test_that("the verdict-1.7 XSD refuses a negative or fractional required count", {
  skip_if_not_installed("xml2")
  repo_root <- testthat::test_path("..", "..")
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.7.xsd"))
  two <- readLines(file.path(repo_root, "inst", "interchange", "verdict-1.7-two-criteria.xml"))
  expect_true(isTRUE(xml2::xml_validate(xml2::read_xml(paste(two, collapse = "\n")), xsd)))
  for (bad in c('required-pass="-1"', 'required-pass="96.5"')) {
    mutated <- sub('required-pass="97"', bad, two, fixed = TRUE)
    expect_false(isTRUE(xml2::xml_validate(xml2::read_xml(paste(mutated, collapse = "\n")), xsd)))
  }
})

# ── verdict-1.8: every assertion enforced by default, advisory by switch ──

verdict_18 <- function(name) {
  readLines(file.path(repo_root, "inst", "interchange", paste0("verdict-1.8-", name, ".xml")))
}
valid_18 <- function(lines) {
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.8.xsd"))
  isTRUE(xml2::xml_validate(xml2::read_xml(paste(lines, collapse = "\n")), xsd))
}

test_that("a 1.7-shaped record is not a 1.8 record, and 1.7 still validates its own", {
  skip_if_not_installed("xml2")
  body <- readLines(file.path(repo_root, "inst", "interchange", "verdict-1.7-typical.xml"))
  expect_false(valid_18(sub('version="1.7"', 'version="1.8"', body, fixed = TRUE)))
  xsd17 <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.7.xsd"))
  expect_true(isTRUE(xml2::xml_validate(xml2::read_xml(paste(body, collapse = "\n")), xsd17)))
})

test_that("the verdict-1.8 XSD refuses the withdrawn advisory vocabulary", {
  skip_if_not_installed("xml2")
  lf <- verdict_18("latency-fail")
  expect_true(valid_18(lf))
  # the raw advisory warning and the strict-only fail are gone
  expect_false(valid_18(sub('status="FAIL"', 'status="ADVISORY_WARN"', lf, fixed = TRUE)))
  expect_false(valid_18(sub('status="FAIL"', 'status="STRICT_FAIL"', lf, fixed = TRUE)))
  # the mode is the dimension's, never an evaluation's, and is enforced or advisory
  expect_false(valid_18(sub('provenance="explicit"', 'provenance="explicit" mode="enforced"', lf, fixed = TRUE)))
  expect_false(valid_18(sub('mode="enforced">', 'mode="strict">', lf, fixed = TRUE)))
  # the violation counts are withdrawn
  expect_false(valid_18(sub('successful-samples="93"', 'successful-samples="93" strict-violations="1"', lf, fixed = TRUE)))
  # every evaluation states the rule that decided it
  expect_false(valid_18(sub(' decision-rule="latency/compliance-exact-binomial"', "", lf, fixed = TRUE)))
  # the functional dimension states its mode
  expect_false(valid_18(sub(' mode="enforced" />', " />", lf, fixed = TRUE)))
  expect_false(valid_18(sub('<composite value="PASS" mode="enforced" />', '<composite value="PASS" mode="environment" />', lf, fixed = TRUE)))
})

test_that("a verdict-1.8 record's test verdict composes its enforced dimensions only", {
  # XSD 1.0 cannot state these rules, so the worked examples carry them:
  # <latency>/@mode is present exactly when <latency>/@verdict is; the
  # latency verdict is the composite of every evaluation by its rule,
  # whatever the mode; an explicit evaluation's status agrees with its
  # counts; and <verdict>/@value is test_verdict() over the dimensions
  # whose mode is enforced (PASS when none is).
  skip_if_not_installed("xml2")
  examples <- Sys.glob(file.path(repo_root, "inst", "interchange", "verdict-1.8-*.xml"))
  expect_gte(length(examples), 8L)
  status_verdict <- c(PASS = "PASS", FAIL = "FAIL", INFEASIBLE = "INCONCLUSIVE", SATURATED = "INCONCLUSIVE")
  seen <- character()
  for (f in examples) {
    doc <- xml2::read_xml(f)
    at <- function(xpath, attr) xml2::xml_attr(xml2::xml_find_first(doc, xpath), attr)
    value <- at("/*[local-name()='verdict-record']/*[local-name()='verdict']", "value")
    if (is.na(value)) next  # a refused record has no verdict and no dimension
    latency <- xml2::xml_find_first(doc, "//*[local-name()='latency']")
    criteria <- list()
    advisory <- character()
    composite <- xml2::xml_find_first(doc, "//*[local-name()='composite']")
    if (!inherits(composite, "xml_missing")) {
      rows <- xml2::xml_find_all(doc, "//*[local-name()='criterion' and @decision-rule]")
      criteria <- lapply(rows, function(r) list(criterion_id = xml2::xml_attr(r, "id"),
                                                verdict = xml2::xml_attr(r, "verdict")))
      expect_identical(xml2::xml_attr(composite, "value"),
                       structural_composite(vapply(criteria, `[[`, "", "verdict")), info = basename(f))
      if (xml2::xml_attr(composite, "mode") == "advisory") advisory <- c(advisory, "functional")
    }
    constraints <- list()
    if (!inherits(latency, "xml_missing")) {
      expect_identical(is.na(xml2::xml_attr(latency, "mode")), is.na(xml2::xml_attr(latency, "verdict")),
                       info = basename(f))
      evals <- xml2::xml_find_all(latency, ".//*[local-name()='evaluation']")
      for (e in evals) {
        status <- xml2::xml_attr(e, "status")
        constraints[[length(constraints) + 1]] <- list(constraint_id = xml2::xml_attr(e, "percentile"),
                                                        verdict = status_verdict[[status]])
        if (!is.na(xml2::xml_attr(e, "required-within"))) {
          passed <- as.integer(xml2::xml_attr(e, "within-threshold")) >= as.integer(xml2::xml_attr(e, "required-within"))
          expect_identical(status, if (passed) "PASS" else "FAIL", info = basename(f))
        }
      }
      if (length(evals)) {
        expect_identical(xml2::xml_attr(latency, "verdict"),
                         structural_composite(vapply(constraints, `[[`, "", "verdict")), info = basename(f))
        if (xml2::xml_attr(latency, "mode") == "advisory") advisory <- c(advisory, "latency")
      }
    }
    tv <- test_verdict(criteria, constraints, advisory)
    expect_identical(value, tv$test_verdict, info = basename(f))
    seen <- c(seen, if (length(advisory)) paste(advisory, collapse = "+") else "none")
  }
  expect_true(all(c("none", "functional", "latency", "functional+latency") %in% seen))
})

# ── verdict-1.9: the budget's exhaustion behaviour, the declared pacing ──

verdict_19 <- function(name) {
  readLines(file.path(repo_root, "inst", "interchange", paste0("verdict-1.9-", name, ".xml")))
}
valid_19 <- function(lines) {
  xsd <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.9.xsd"))
  isTRUE(xml2::xml_validate(xml2::read_xml(paste(lines, collapse = "\n")), xsd))
}

test_that("verdict-1.9 is additive: a 1.8 record relabelled 1.9 validates", {
  skip_if_not_installed("xml2")
  for (name in c("typical", "two-criteria", "refused", "latency-fail")) {
    body <- readLines(file.path(repo_root, "inst", "interchange", paste0("verdict-1.8-", name, ".xml")))
    expect_true(valid_19(sub('version="1.8"', 'version="1.9"', body, fixed = TRUE)), info = name)
  }
})

test_that("the verdict-1.9 XSD bounds the exhaustion vocabulary and the pacing record", {
  skip_if_not_installed("xml2")
  dp <- verdict_19("budget-determinacy-pass")
  expect_true(valid_19(dp))
  # the withdrawn truncated-n behaviour has no spelling
  expect_false(valid_19(sub('on-exhausted="EVALUATE_PARTIAL"', 'on-exhausted="PASS_INCOMPLETE"', dp, fixed = TRUE)))
  # a declared pacing may state one key; its effective delay is required
  expect_false(valid_19(sub(' effective-min-delay-ms="1200"', "", dp, fixed = TRUE)))
  expect_true(valid_19(sub('max-rpm="50"', 'min-ms-per-sample="1200"', dp, fixed = TRUE)))
})

test_that("a verdict-1.9 record's exhaustion behaviour decides as stated", {
  # XSD 1.0 cannot state these rules, so the worked examples carry them:
  # @on-exhausted is present exactly when the termination reason is a
  # budget exhaustion; INCONCLUSIVE leaves every criterion and the verdict
  # INCONCLUSIVE; FAIL fails the verdict by policy; EVALUATE_PARTIAL decides
  # each criterion by determinacy at the planned n - PASS once its passes
  # reach @required-pass, FAIL once they plus the samples not run cannot,
  # INCONCLUSIVE otherwise - and the verdict is the composite.
  skip_if_not_installed("xml2")
  examples <- Sys.glob(file.path(repo_root, "inst", "interchange", "verdict-1.9-*.xml"))
  expect_gte(length(examples), 4L)
  seen <- character()
  for (f in examples) {
    doc <- xml2::read_xml(f)
    node <- function(name) xml2::xml_find_first(doc, sprintf("//*[local-name()='%s']", name))
    reason <- xml2::xml_attr(node("termination"), "reason")
    behaviour <- xml2::xml_attr(node("termination"), "on-exhausted")
    expect_identical(!is.na(behaviour), reason %in% c("TIME_BUDGET_EXHAUSTED", "TOKEN_BUDGET_EXHAUSTED"), info = basename(f))
    if (is.na(behaviour)) next
    seen <- c(seen, behaviour)
    planned <- as.integer(xml2::xml_attr(node("execution"), "planned-samples"))
    executed <- as.integer(xml2::xml_attr(node("execution"), "samples-executed"))
    expect_lt(executed, planned, label = basename(f))
    rows <- xml2::xml_find_all(doc, "//*[local-name()='criterion' and @decision-rule]")
    verdicts <- vapply(rows, function(r) {
      passes <- as.integer(xml2::xml_attr(r, "pass"))
      needed <- as.integer(xml2::xml_attr(r, "required-pass"))
      expected <- if (behaviour != "EVALUATE_PARTIAL") "INCONCLUSIVE"
                  else if (passes >= needed) "PASS"
                  else if (passes + (planned - executed) < needed) "FAIL"
                  else "INCONCLUSIVE"
      expect_identical(xml2::xml_attr(r, "verdict"), expected, info = basename(f))
      xml2::xml_attr(r, "verdict")
    }, "")
    composite <- structural_composite(verdicts)
    expect_identical(xml2::xml_attr(node("composite"), "value"), composite, info = basename(f))
    value <- xml2::xml_attr(xml2::xml_find_first(doc, "/*[local-name()='verdict-record']/*[local-name()='verdict']"), "value")
    expect_identical(value, if (behaviour == "FAIL") "FAIL" else composite, info = basename(f))
  }
  expect_setequal(unique(seen), c("INCONCLUSIVE", "FAIL", "EVALUATE_PARTIAL"))
})

test_that("an optimize artefact's convergence.selection is additive and bounded", {
  # A selecting stepper's optimum (built-in steppers, 0.13.0): optional,
  # so every earlier artefact still validates; when present, it carries its
  # pooled evidence and why the stepper stopped.
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-optimize-1.schema.json"),
    engine = "ajv"
  )
  read <- function(example) yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", example),
    handlers = list(seq = function(x) as.list(x), "null" = function(x) NA)
  )
  as_json <- function(doc) jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA, na = "null")
  doc <- read("optimize-selection.yaml")
  expect_true(validator(as_json(doc)))
  doc$convergence$selection <- NULL
  expect_true(validator(as_json(doc)))

  doc <- read("optimize-selection.yaml")
  doc$convergence$selection$stoppingReason <- NULL
  expect_false(validator(as_json(doc)))

  doc <- read("optimize-selection.yaml")
  doc$convergence$selection$rate <- 1.5
  expect_false(validator(as_json(doc)))

  doc <- read("optimize-selection.yaml")
  doc$convergence$selection$finalists[[2]]$trials <- 0L
  expect_false(validator(as_json(doc)))
})

test_that("verdict-1.10 admits the SMOKE rules and verdict-1.9 does not", {
  skip_if_not_installed("xml2")
  example <- xml2::read_xml(file.path(repo_root, "inst", "interchange", "verdict-1.10-smoke-pass.xml"))
  expect_true(isTRUE(xml2::xml_validate(example,
    xml2::read_xml(file.path(repo_root, "schema", "verdict-1.10.xsd")))))
  expect_false(isTRUE(xml2::xml_validate(example,
    xml2::read_xml(file.path(repo_root, "schema", "verdict-1.9.xsd")))))
})

test_that("verdict-1.11 admits an observational criterion row and verdict-1.10 does not", {
  skip_if_not_installed("xml2")
  xsd_11 <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.11.xsd"))
  xsd_10 <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.10.xsd"))
  for (name in c("verdict-1.11-zero-failures-pass.xml",
                 "verdict-1.11-zero-failures-fail.xml",
                 "verdict-1.11-mixed.xml")) {
    example <- xml2::read_xml(file.path(repo_root, "inst", "interchange", name))
    expect_true(isTRUE(xml2::xml_validate(example, xsd_11)), info = name)
    expect_false(isTRUE(xml2::xml_validate(example, xsd_10)), info = name)
  }
})

test_that("an observational row in the 1.11 examples states its counts alone", {
  skip_if_not_installed("xml2")
  carried <- c("observed-rate", "threshold", "decision-rule",
               "decision-rule-version", "required-pass")
  for (name in c("verdict-1.11-zero-failures-pass.xml",
                 "verdict-1.11-zero-failures-fail.xml",
                 "verdict-1.11-mixed.xml")) {
    doc <- xml2::read_xml(file.path(repo_root, "inst", "interchange", name))
    ns <- c(v = "http://mavai.org/verdict/1.0")
    rows <- xml2::xml_find_all(doc, "//v:criterion[@mode='observational']", ns)
    expect_gt(length(rows), 0)
    for (row in rows) {
      expect_false(any(carried %in% names(xml2::xml_attrs(row))), info = name)
    }
    all_observational <- length(rows) ==
      length(xml2::xml_find_all(doc, "//v:criterion", ns))
    if (all_observational) {
      expect_length(xml2::xml_find_all(doc, "//v:statistics", ns), 0)
      keys <- xml2::xml_attr(xml2::xml_find_all(doc, "//v:environment/v:entry", ns), "key")
      expect_false(any(c("sizing-approach", "sizing-declared-min-pass-rate") %in% keys),
                   info = name)
    }
  }
})

test_that("verdict-1.11 refuses an unknown criterion mode", {
  skip_if_not_installed("xml2")
  doc <- xml2::read_xml(file.path(repo_root, "inst", "interchange",
                                  "verdict-1.11-zero-failures-pass.xml"))
  ns <- c(v = "http://mavai.org/verdict/1.0")
  row <- xml2::xml_find_first(doc, "//v:criterion", ns)
  xml2::xml_attr(row, "mode") <- "zero-failures"
  expect_false(isTRUE(xml2::xml_validate(doc,
    xml2::read_xml(file.path(repo_root, "schema", "verdict-1.11.xsd")))))
})

test_that("every schema that lists the delivery causes lists the same ones", {
  # The vocabulary is written out in each schema; nothing but this test
  # holds the copies together. A cause added in one place and not the
  # others fails the build.
  causes <- lapply(
    c("mavai-baseline-1", "mavai-explore-1", "mavai-optimize-1"),
    function(name) {
      schema <- jsonlite::fromJSON(
        file.path(repo_root, "schema", paste0(name, ".schema.json")),
        simplifyVector = FALSE
      )
      unlist(schema[["$defs"]][["deliveryCause"]][["enum"]])
    }
  )
  expect_true(length(causes[[1]]) > 0L)
  expect_identical(causes[[2]], causes[[1]])
  expect_identical(causes[[3]], causes[[1]])
  expect_true("rate-limited" %in% causes[[1]])
})

test_that("a token row states a split or an unsplit total, and a known kind", {
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-baseline-1.schema.json"),
    engine = "ajv"
  )
  read <- function() yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "baseline-judged.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  as_json <- function(doc) jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)
  expect_true(validator(as_json(read())))

  doc <- read()
  doc$cost$tokens[[1]]$input <- NULL
  doc$cost$tokens[[1]]$output <- NULL
  expect_false(validator(as_json(doc)))

  doc <- read()
  doc$cost$tokens[[2]]$kind <- "guardrail"
  expect_false(validator(as_json(doc)))
})

test_that("a judged baseline's undecided count is broken down by the two causes only", {
  validator <- jsonvalidate::json_validator(
    file.path(repo_root, "schema", "mavai-baseline-1.schema.json"),
    engine = "ajv"
  )
  doc <- yaml::read_yaml(
    file.path(repo_root, "inst", "interchange", "baseline-judged.yaml"),
    handlers = list(seq = function(x) as.list(x))
  )
  safe <- doc$criteria$safe
  expect_identical(
    safe$undecidedByCause[["cannot-judge"]] + safe$undecidedByCause[["judge-undelivered"]],
    safe$undecided
  )
  failed <- sum(vapply(safe$failureDistribution, function(e) e$count, 1L))
  expect_identical(failed, safe$trials - safe$successes - safe$undecided)

  doc$criteria$safe$undecidedByCause[["judge-asleep"]] <- 1L
  expect_false(validator(jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA)))
})

test_that("the judged 1.12 examples validate against 1.12 and not against 1.11", {
  skip_if_not_installed("xml2")
  xsd_11 <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.11.xsd"))
  xsd_12 <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.12.xsd"))
  examples <- Sys.glob(file.path(repo_root, "inst", "interchange", "verdict-1.12-*.xml"))
  expect_gte(length(examples), 7L)
  for (f in examples) {
    doc <- xml2::read_xml(f)
    expect_true(xml2::xml_validate(doc, xsd_12), info = basename(f))
    expect_false(suppressWarnings(xml2::xml_validate(doc, xsd_11)), info = basename(f))
  }
})

test_that("a 1.11 record is a 1.12 record", {
  skip_if_not_installed("xml2")
  xsd_12 <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.12.xsd"))
  for (f in Sys.glob(file.path(repo_root, "inst", "interchange", "verdict-1.11-*.xml"))) {
    expect_true(xml2::xml_validate(xml2::read_xml(f), xsd_12), info = basename(f))
  }
})

test_that("verdict-1.12 refuses an unknown inconclusive cause and an unknown token kind", {
  skip_if_not_installed("xml2")
  xsd_12 <- xml2::read_xml(file.path(repo_root, "schema", "verdict-1.12.xsd"))
  ns <- c(v = "http://mavai.org/verdict/1.0")
  doc <- xml2::read_xml(file.path(repo_root, "inst", "interchange",
                                  "verdict-1.12-judged-inconclusive.xml"))
  xml2::xml_set_attr(xml2::xml_find_first(doc, "//v:criterion", ns), "cause", "judge-was-tired")
  expect_false(suppressWarnings(xml2::xml_validate(doc, xsd_12)))

  doc <- xml2::read_xml(file.path(repo_root, "inst", "interchange",
                                  "verdict-1.12-judged-pass.xml"))
  xml2::xml_set_attr(xml2::xml_find_first(doc, "//v:tokens", ns), "kind", "guardrail")
  expect_false(suppressWarnings(xml2::xml_validate(doc, xsd_12)))
})

test_that("the judged 1.12 examples keep their own arithmetic", {
  # Per judge: its five counts cover every trial of the row. Per row:
  # total = pass + fail + undecided, and undecided is the judge's
  # cannot-judge plus undelivered. An INCONCLUSIVE row decided by judge
  # failures is one whose bar lies between the two counts.
  skip_if_not_installed("xml2")
  ns <- c(v = "http://mavai.org/verdict/1.0")
  int_attr <- function(node, name, default = 0L) {
    value <- xml2::xml_attr(node, name)
    if (is.na(value)) default else as.integer(value)
  }
  for (f in Sys.glob(file.path(repo_root, "inst", "interchange", "verdict-1.12-*.xml"))) {
    doc <- xml2::read_xml(f)
    for (row in xml2::xml_find_all(doc, "//v:criterion[v:judge]", ns)) {
      pass <- int_attr(row, "pass"); fail <- int_attr(row, "fail")
      undecided <- int_attr(row, "undecided"); total <- int_attr(row, "total")
      expect_identical(pass + fail + undecided, total, info = basename(f))
      judges <- xml2::xml_find_all(row, "v:judge", ns)
      if (length(judges) == 1L) {
        j <- judges[[1]]
        expect_identical(int_attr(j, "passed"), pass, info = basename(f))
        expect_identical(int_attr(j, "failed"), fail, info = basename(f))
        expect_identical(int_attr(j, "cannot-judge") + int_attr(j, "undelivered"),
                         undecided, info = basename(f))
        by_cause <- sum(vapply(xml2::xml_find_all(j, "v:undelivered", ns),
                               function(u) int_attr(u, "count"), 1L))
        if (by_cause > 0L) {
          expect_identical(by_cause, int_attr(j, "undelivered"), info = basename(f))
        }
      }
      if (identical(xml2::xml_attr(row, "cause"), "decided-by-judge-failures")) {
        required <- int_attr(row, "required-pass")
        expect_lt(pass, required)
        expect_gte(pass + undecided, required)
        expect_identical(xml2::xml_attr(row, "verdict"), "INCONCLUSIVE")
      }
    }
  }
})

test_that("a record stopped on a judge defect carries no verdict value", {
  skip_if_not_installed("xml2")
  ns <- c(v = "http://mavai.org/verdict/1.0")
  doc <- xml2::read_xml(file.path(repo_root, "inst", "interchange",
                                  "verdict-1.12-judge-defect.xml"))
  expect_identical(xml2::xml_attr(xml2::xml_find_first(doc, "//v:termination", ns), "reason"),
                   "JUDGE_DEFECT")
  expect_true(is.na(xml2::xml_attr(xml2::xml_find_first(doc, "/v:verdict-record/v:verdict", ns), "value")))
})

test_that("verdict 1.13 extends the optional slack spelling and accepts 1.12 records", {
  skip_if_not_installed("xml2")
  root <- testthat::test_path("..", "..")
  schema <- function(v) xml2::read_xml(file.path(root, "schema", paste0("verdict-", v, ".xsd")))
  new <- schema("1.13")
  old <- schema("1.12")
  fixtures <- file.path(root, "inst", "interchange")
  for (path in Sys.glob(file.path(fixtures, "verdict-1.12-*.xml"))) {
    expect_true(as.logical(xml2::xml_validate(xml2::read_xml(path), new)))
  }
  doc <- xml2::read_xml(file.path(fixtures, "verdict-1.13-fractional-slack.xml"))
  row <- xml2::xml_find_first(doc, "//*[@optional-slack]")
  accepts <- function(xsd) as.logical(suppressWarnings(xml2::xml_validate(doc, xsd)))
  expect_false(accepts(old))
  for (value in c("0", "12%", "012.50%", "0.0001%")) {
    xml2::xml_set_attr(row, "optional-slack", value)
    expect_true(accepts(new))
  }
  for (value in c("1.5", "-1%", ".5%", "2.%", "1e2%")) {
    xml2::xml_set_attr(row, "optional-slack", value)
    expect_false(accepts(new))
  }
})
