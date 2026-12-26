#!/usr/bin/env Rscript
# Validate the interchange schemas and their worked examples.
#
# Two checks per format:
#   1. The JSON Schema itself compiles under ajv (draft 2020-12) — a schema
#      that does not compile is refused before it can mis-validate anything.
#   2. Every worked example in inst/interchange/ validates against its schema.
#
# Run from the repository root: Rscript scripts/validate_interchange.R
# Exits non-zero on the first failing check, printing every error found.
# Requires: jsonvalidate, yaml, jsonlite (Suggests).

suppressPackageStartupMessages({
  library(jsonvalidate)
  library(jsonlite)
})

# YAML sequences must stay JSON arrays even at length 1 (e.g. a single-entry
# failureDistribution or a one-sample sortedPassingLatenciesMs); the default
# reader simplifies them to atomic vectors, which auto_unbox would then
# collapse to scalars.
# An explicit YAML null must survive as a JSON null. The default reader maps
# it to R NULL, which jsonlite renders as {} — so a STATED null (mavai-baseline-1
# uses one for wilsonLowerBound at zero trials, where "no evidence" must be
# distinguishable from "field absent") would fail validation as an object.
# Mapping it to NA and emitting with na = "null" preserves it.
read_yaml_as_json <- function(path) {
  doc <- yaml::read_yaml(
    path,
    handlers = list(seq = function(x) as.list(x), "null" = function(x) NA)
  )
  jsonlite::toJSON(doc, auto_unbox = TRUE, digits = NA, na = "null")
}

formats <- list(
  explore  = "schema/mavai-explore-1.schema.json",
  optimize = "schema/mavai-optimize-1.schema.json",
  baseline = "schema/mavai-baseline-1.schema.json"
)

failures <- 0L

for (name in names(formats)) {
  schema_path <- formats[[name]]

  validator <- tryCatch(
    jsonvalidate::json_validator(schema_path, engine = "ajv"),
    error = function(e) e
  )
  if (inherits(validator, "error")) {
    cat(sprintf("FAIL  %s does not compile: %s\n",
                schema_path, conditionMessage(validator)))
    failures <- failures + 1L
    next
  }
  cat(sprintf("ok    %s compiles (ajv, draft 2020-12)\n", schema_path))

  examples <- sort(Sys.glob(sprintf("inst/interchange/%s-*.yaml", name)))
  if (length(examples) == 0L) {
    cat(sprintf("FAIL  no worked examples found for %s\n", name))
    failures <- failures + 1L
    next
  }

  for (example in examples) {
    ok <- validator(read_yaml_as_json(example), verbose = TRUE)
    if (isTRUE(ok)) {
      cat(sprintf("ok    %s validates against %s\n", example, schema_path))
    } else {
      cat(sprintf("FAIL  %s does not validate against %s\n",
                  example, schema_path))
      print(attr(ok, "errors"))
      failures <- failures + 1L
    }
  }
}

# A legal contract percentage must survive as the verbatim standings value.
# Counts are strings on the wire; a bare decimal is neither a count nor a percentage.
contract_schema <- jsonlite::fromJSON("inst/formats/schemas/mavai-contract-1.schema.json", simplifyVector = FALSE)
contract_budget <- contract_schema[["$defs"]][["criterion"]][["properties"]][["optional-slack"]]
stopifnot(!is.null(contract_budget))
validates <- function(schema, value) {
  isTRUE(jsonvalidate::json_validate(jsonlite::toJSON(value, auto_unbox = TRUE),
    jsonlite::toJSON(schema, auto_unbox = TRUE), engine = "ajv"))
}
for (format in c("explore", "optimize")) {
  schema <- jsonlite::fromJSON(formats[[format]], simplifyVector = FALSE)
  budget <- schema[["$defs"]][["standings"]][["properties"]][["optionalSlack"]]
  for (value in c("0%", "20%", "12.5%", "012.500%", "0.001%", "12.5", "-1%", ".5%", "1.%")) {
    expected <- value %in% c("0%", "20%", "12.5%", "012.500%", "0.001%")
    stopifnot(validates(contract_budget, value) == expected,
              validates(budget, value) == expected)
  }
  stopifnot(validates(contract_budget, 2L), validates(budget, "2"))
}
cat("ok    contract and both standings formats preserve fractional percentages\n")

# The verdict XML interchange: every verdict-*.xml worked example validates
# against the XSD its filename names (verdict-1.3-typical.xml -> verdict-1.3.xsd).
# Requires xml2 (Suggests); the section is skipped with a notice when absent
# so environments without it still validate the YAML formats.
if (requireNamespace("xml2", quietly = TRUE)) {
  verdict_examples <- sort(Sys.glob("inst/interchange/verdict-*.xml"))
  for (example in verdict_examples) {
    revision <- sub("^verdict-([0-9]+\\.[0-9]+).*$", "\\1",
                    basename(example))
    xsd_path <- sprintf("schema/verdict-%s.xsd", revision)
    if (!file.exists(xsd_path)) {
      cat(sprintf("FAIL  %s names no published XSD (%s)\n", example, xsd_path))
      failures <- failures + 1L
      next
    }
    ok <- xml2::xml_validate(xml2::read_xml(example), xml2::read_xml(xsd_path))
    if (isTRUE(ok)) {
      cat(sprintf("ok    %s validates against %s\n", example, xsd_path))
    } else {
      cat(sprintf("FAIL  %s does not validate against %s\n", example, xsd_path))
      print(attr(ok, "errors"))
      failures <- failures + 1L
    }
  }
} else {
  cat("note  xml2 not installed; verdict XSD validation skipped\n")
}

# ── exploration filename stems ──────────────────────────────────────────────
#
# naming-explore-stem.yaml is a derivation case, not a document: given a stem
# or ordered factors, the expected stem (catalog EX05, whole-stem bound,
# amendment 2026-11-04). Every expected value is recomputed here by the
# oracle in R/explore_stem.R, independently of any emitter. Requires digest
# (Suggests).
stem_case_path <- "inst/interchange/naming-explore-stem.yaml"
if (requireNamespace("digest", quietly = TRUE)) {
  source("R/explore_stem.R", local = TRUE)
  stem_case <- yaml::read_yaml(stem_case_path)
  stem_checks <- 0L
  stem_fail <- function(message) {
    cat(sprintf("FAIL  %s: %s\n", stem_case_path, message))
    failures <<- failures + 1L
  }
  if (!identical(as.integer(stem_case$maxBytes), EXPLORE_STEM_MAX_BYTES) ||
      !identical(as.integer(stem_case$hashChars), EXPLORE_STEM_HASH_CHARS)) {
    stem_fail("maxBytes or hashChars differs from the oracle's bound")
  }
  for (entry in c(stem_case$bound, stem_case$stems)) {
    actual <- if (!is.null(entry$stem)) {
      explore_stem_bound(entry$stem)
    } else {
      explore_stem(entry$factors)
    }
    stem_checks <- stem_checks + 1L
    if (!identical(enc2utf8(actual), enc2utf8(entry$expected))) {
      stem_fail(sprintf("%s: expected %s, the oracle gives %s",
                        entry$id, entry$expected, actual))
    }
    if (nchar(entry$expected, type = "bytes") > EXPLORE_STEM_MAX_BYTES) {
      stem_fail(sprintf("%s: the expected stem exceeds %d bytes",
                        entry$id, EXPLORE_STEM_MAX_BYTES))
    }
  }
  expected <- vapply(c(stem_case$bound, stem_case$stems),
                     function(e) e$expected, character(1L))
  if (anyDuplicated(expected)) {
    stem_fail("two cases expect the same stem; distinct inputs must stay distinct")
  }
  cat(sprintf("ok    %s: %d stems recomputed by the oracle\n",
              stem_case_path, stem_checks))
} else {
  cat("note  digest not installed; exploration stem case skipped\n")
}

# ── the bundle carries what the directory holds ─────────────────────────────
#
# A third check, and the one that would have caught mavai-baseline-1 sitting
# outside its own release asset for four versions: every interchange schema
# under schema/ must be named by the step that packages the interchange
# bundle, and every name that step lists must exist. Nothing downstream fails
# when a schema is missing from the asset — consumers copy it out of the
# repository instead — so the omission is invisible until someone asks how a
# consumer would obtain an amendment.
#
# Globs in the packaging line (verdict-*.xsd) are expanded, so adding a
# revision covered by an existing pattern needs no workflow change, while
# adding a format does.
workflow_path <- ".github/workflows/release.yml"
if (file.exists(workflow_path)) {
  workflow <- readLines(workflow_path, warn = FALSE)
  packaging <- grep("interchange-.*\\.zip", workflow, value = TRUE)
  tokens <- unlist(strsplit(paste(packaging, collapse = " "), "[[:space:]]+"))
  named <- tokens[grepl("\\.(schema\\.json|xsd)$", tokens)]
  packaged <- unique(basename(unlist(lapply(
    named, function(token) Sys.glob(file.path("schema", token))
  ))))

  # cases.schema.json travels in the cases bundle, not this one.
  present <- setdiff(basename(Sys.glob("schema/*")), "cases.schema.json")

  unpackaged <- setdiff(present, packaged)
  for (schema in unpackaged) {
    cat(sprintf(
      "FAIL  schema/%s is published in the repository but not in the interchange bundle\n",
      schema
    ))
    failures <- failures + 1L
  }
  missing <- setdiff(
    basename(named[!grepl("[*?]", named)]),
    basename(Sys.glob("schema/*"))
  )
  for (schema in missing) {
    cat(sprintf("FAIL  the interchange bundle names schema/%s, which does not exist\n", schema))
    failures <- failures + 1L
  }
  if (length(unpackaged) == 0L && length(missing) == 0L) {
    cat(sprintf(
      "ok    the interchange bundle carries every schema in schema/ (%d)\n",
      length(present)
    ))
  }
} else {
  cat("note  no release workflow here; bundle-completeness check skipped\n")
}

if (failures > 0L) {
  cat(sprintf("\n%d interchange validation failure(s)\n", failures))
  quit(status = 1L)
}
cat("\nall interchange schemas and worked examples valid\n")
