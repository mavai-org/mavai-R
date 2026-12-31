# Use the standard baseline YAML reader, the interchange JSON schemas and the
# exact same checked-in records a consumer obtains from the release archive.
validate_decision_comparison <- function() {
  directory <- tempfile()
  dir.create(directory)
  on.exit(unlink(directory, recursive = TRUE))
  root <- "inst/interchange/decision-comparison"
  for (cohort in c("routing", "repeated")) {
    for (side in c("incumbent", "candidate")) {
      path <- file.path(root, cohort, paste0(side, "-baseline.yaml"))
      writeLines(read_yaml_as_json(path), file.path(directory, paste0(cohort, "-", side, ".json")))
    }
  }
  status <- system2("python3", c("-E", "-B", "scripts/replay_decision_comparison.py", shQuote(directory)))
  stopifnot(status == 0L)
  schemas <- c(manifest = "mavai-decision-comparison-manifest-1",
               evidence = "mavai-decision-occurrences-1", comparison = "mavai-decision-comparison-1",
               baseline = "mavai-baseline-1")
  validators <- lapply(schemas, function(s) jsonvalidate::json_validator(
    file.path("schema", paste0(s, ".schema.json")), engine = "ajv"))
  # Keep exact JSON arrays and nulls when passing each document back to ajv.
  checks <- jsonlite::read_json(file.path(directory, "checks.json"), simplifyVector = FALSE)
  for (i in seq_along(checks)) {
    check <- checks[[i]]
    # jsonlite cannot distinguish an empty JSON object from an empty array
    # after decoding; use the original JSON text supplied by the replay driver.
    result <- validators[[check$schema]](check$document, verbose = TRUE)
    if (isTRUE(result) != check$valid) {
      print(attr(result, "errors"))
      stop(sprintf("comparison schema case %d (%s)", i, check$schema))
    }
  }
  cat(sprintf("ok    %d comparison schema checks\n", length(checks)))
}
