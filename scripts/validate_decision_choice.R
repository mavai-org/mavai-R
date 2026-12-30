# Check the canonical answer schema separately from the adapter's semantic
# obligations. Use the same YAML mapping reader as the full format corpus.
validate_decision_choice <- function() {
  formats <- "inst/formats"
  fixture <- function(name) file.path(formats, "corpus", "decision-choice", name)
  validate <- jsonvalidate::json_validator(
    file.path(formats, "schemas/mavai-decision-response-1.schema.json"), engine = "ajv")
  vectors <- jsonlite::fromJSON(fixture("normalisation.json"), simplifyVector = FALSE)
  for (case in vectors$cases) {
    if (!is.null(case$canonicalJson)) stopifnot(isTRUE(validate(case$canonicalJson)))
  }
  for (body in jsonlite::fromJSON(fixture("invalid-canonical.json"), simplifyVector = FALSE)) {
    stopifnot(!isTRUE(validate(jsonlite::toJSON(body, auto_unbox = TRUE, null = "null"))))
  }
  directory <- file.path(formats, "corpus")
  routing <- jsonlite::fromJSON(fixture("routing.json"), simplifyVector = FALSE)
  contract <- yaml::read_yaml(file.path(directory, "valid/contract-ticket-routing.yaml"))
  stopifnot(length(contract$inputs) == length(routing$rows))
  for (i in seq_along(routing$rows)) {
    row <- routing$rows[[i]]
    stopifnot(identical(row$input, contract$inputs[[i]]$input),
              identical(row$gold, contract$inputs[[i]]$values[["expected-team"]]))
    for (side in c("incumbent", "candidate")) {
      stopifnot(isTRUE(validate(jsonlite::toJSON(row[[side]]$canonical, auto_unbox = TRUE,
                                                null = "null", digits = NA))))
    }
  }
  load_service <- function(path) yaml::read_yaml(file.path(directory, path))$services[[1]]
  service <- load_service("valid/decision-router.yaml")
  merged <- function(base, delta) {
    base[names(delta)] <- delta
    base
  }
  validate_service <- jsonvalidate::json_validator(
    file.path(formats, "schemas/mavai-services-1.schema.json"), engine = "ajv")
  for (delta in list(service$explorations[[1]], service$optimizations[[1]]$initial)) {
    effective <- merged(service$configuration, delta)
    document <- list(format = "mavai-services/1", services = list(router =
      list(type = "decision-model", configuration = effective)))
    stopifnot(isTRUE(validate_service(jsonlite::toJSON(document, auto_unbox = TRUE))))
  }
  repeated <- load_service("invalid/decision-repeated-point.yaml")
  points <- lapply(repeated$explorations, function(delta) merged(repeated$configuration, delta))
  stopifnot(identical(points[[1]], points[[2]]))
  duplicate <- tryCatch({yaml::read_yaml(fixture("duplicate-label.yaml")); FALSE},
                        error = function(e) grepl("Duplicate map key", conditionMessage(e)))
  stopifnot(duplicate)
  input <- tempfile(fileext = ".json")
  on.exit(unlink(input))
  writeLines(read_yaml_as_json(file.path(directory, "valid/decision-router.yaml")), input)
  stopifnot(system2("python3", c("-I", "scripts/check_decision_choice.py", shQuote(input))) == 0L)
}
