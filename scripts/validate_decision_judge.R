# Independent schema, exchange-byte and judge-identity replay for released consumers.
validate_decision_judge <- function() {
  dir <- "inst/formats/corpus/decision-judge"
  read <- function(file) jsonlite::read_json(file.path(dir, file), simplifyVector = FALSE)
  compact <- function(value) as.character(jsonlite::toJSON(
    value, auto_unbox = TRUE, digits = NA, null = "null", pretty = FALSE))
  validator <- function(file) jsonvalidate::json_validator(file, engine = "ajv")
  formats <- "inst/formats/schemas"
  profile <- validator(file.path(formats, "mavai-decision-judge-profile-1.schema.json"))
  contract <- validator(file.path(formats, "mavai-contract-1.schema.json"))
  services <- validator(file.path(formats, "mavai-services-1.schema.json"))
  evidence <- validator("schema/mavai-decision-judge-evidence-1.schema.json")
  for (key in c("services", "contract", "qualification")) {
    path <- file.path("inst/formats/corpus/valid", paste0("museum-choice-", key, ".yaml"))
    actual <- jsonlite::fromJSON(read_yaml_as_json(path), simplifyVector = FALSE)
    stopifnot(identical(actual, read(paste0(key, ".json"))))
  }
  declarations <- read("services.json")
  museum <- read("contract.json")
  stopifnot(services(compact(declarations)), contract(compact(museum)),
            contract(compact(read("qualification.json"))))
  for (v in read("admission.json")) {
    doc <- declarations
    judge <- doc$services[["reference-checker"]]
    question <- judge$configuration$questions[[1]]
    binding <- museum$criteria[[1]]$rubric[["from-input"]]
    switch(v$change,
      "route-labels" = question$labels <- list(basket = "Basket", recipe = "Recipe"),
      "extra-label" = question$labels$extra <- "Unexpected",
      "missing-label" = question$labels$fail <- NULL,
      "wrong-type" = judge$type <- "fixture-desk",
      "unbound" = binding <- "absent")
    name <- if (v$change == "question-name") "other" else "agreement"
    judge$configuration$questions <- setNames(list(question), name)
    doc$services[["reference-checker"]] <- judge
    target <- if (v$change == "unresolved") NULL else judge
    admitted <- isTRUE(services(compact(doc))) && !is.null(target) &&
      (v$role == "subject" || isTRUE(profile(compact(target)))) &&
      binding %in% names(museum$inputs[[1]]$values)
    stopifnot(identical(admitted, v$valid))
  }
  for (v in read("requests.json")) {
    bytes <- compact(v$exchange[c("input", "response", intersect("rubric", names(v$exchange)))])
    config <- declarations$services[["reference-checker"]]$configuration
    question <- config$questions$agreement
    packet <- list(model = config$model, state = bytes, questions = list(agreement =
      list(type = question$type, instructions = question$instructions, criteria = question$labels)))
    stopifnot(digest::digest(compact(packet), algo = "sha256", serialize = FALSE) == v$requestSha256)
    stopifnot(bytes == v$state, digest::digest(bytes, algo = "sha256", serialize = FALSE) == v$stateSha256)
  }
  canonical <- function(x) {
    if (!is.list(x)) return(x)
    lapply(x[order(names(x), method = "radix")], canonical)
  }
  ids <- read("identity.json")
  for (v in ids$vectors) {
    x <- ids$effective
    k <- v$change
    if (k == "meaning") x$questions$agreement$labels$fail <- v$value
    if (k == "instructions") x$questions$agreement$instructions <- v$value
    if (k %in% names(x)) x[[k]] <- v$value
    if (is.null(x$revision) || is.null(x$deployment)) {
      stopifnot(is.null(v$fingerprint), !v$reuse)
    } else {
      bytes <- compact(canonical(x))
      stopifnot(bytes == v$canonical, substr(digest::digest(bytes, algo = "sha256",
                serialize = FALSE), 1, 12) == v$fingerprint)
    }
  }
  for (v in read("answers.json")) {
    encoded <- if (is.null(v$evidenceJson)) compact(v$evidence) else v$evidenceJson
    stopifnot(isTRUE(evidence(encoded)))
  }
  for (bad in c('{"kind":"choice","outcome":"undecided","cause":"tie","label":"pass"}',
                '{"kind":"choice","outcome":"pass","cause":"selected","label":"fail","probability":1}',
                '{"kind":"choice","outcome":"pass","cause":"selected","label":"pass","probability":1.2}',
                '{"kind":"language-model","outcome":"fail"}')) stopifnot(!isTRUE(evidence(bad)))
  arms <- jsonlite::read_json("schema/mavai-decision-judge-evidence-1.schema.json")$oneOf
  for (mode in c("baseline", "explore", "optimize")) {
    schema <- jsonlite::read_json(sprintf("schema/mavai-%s-1.schema.json", mode))
    group <- schema[["$defs"]]$judgeEvidenceGroup
    stopifnot(identical(arms, group$properties$examples$items$properties$evidence$oneOf))
  }
  pop <- read("population.json")
  counts <- table(unlist(pop$tickets))
  stopifnot(counts[["pass"]] == pop$counts$passed, counts[["fail"]] == pop$counts$failed,
            counts[["tie"]] == pop$counts$undecided)
  upstream <- jsonlite::read_json("inst/cases/judged_criterion_verdict.json")
  stopifnot(all(unlist(pop$rules) %in% vapply(upstream$cases, "[[", "", "name")))
  stopifnot(system2("python3", c("-E", "-B", "scripts/check_decision_judge.py")) == 0L)
}
