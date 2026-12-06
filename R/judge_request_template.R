#' A judge's request template: the oracle for its rendering rules.
#'
#' A judge that declares `request-template` (services format SII.3,
#' amendment 2026-12-06) is sent the template as its whole user message,
#' with each placeholder replaced. These functions state the rules
#' independently of any framework, so the conformance cases in
#' `inst/judgements/request/templated-requests-1.json` can be checked here
#' and asserted by the readers.
#'
#' The rules:
#'
#'   1. the placeholders are `{{input}}`, `{{response}}` and `{{rubric}}`,
#'      with optional spaces or tabs inside the braces;
#'   2. a backslash directly before two opening braces writes the braces
#'      literally, and the backslash is not sent;
#'   3. any other two opening braces are refused (`unknown-placeholder`);
#'   4. a template with no `{{response}}` is refused (`response-missing`);
#'   5. the template is read once from left to right, and a replaced value
#'      is never read again;
#'   6. a value is inserted exactly as given; an absent rubric is the empty
#'      string.
#'
#' @name judge_request_template
NULL

# One token: an escaped pair of braces, a placeholder, or a bare pair.
JUDGE_REQUEST_TEMPLATE_TOKEN <- "\\\\\\{\\{|\\{\\{[ \\t]*[a-z]*[ \\t]*\\}\\}|\\{\\{"

judge_request_template_tokens <- function(template) {
  stopifnot(is.character(template), length(template) == 1L, !is.na(template))
  found <- gregexpr(JUDGE_REQUEST_TEMPLATE_TOKEN, template, perl = TRUE)[[1L]]
  if (found[[1L]] == -1L) {
    return(list(start = integer(0), text = character(0), name = character(0)))
  }
  text <- regmatches(template, list(found))[[1L]]
  name <- ifelse(
    grepl("^\\{\\{.*\\}\\}$", text, perl = TRUE),
    gsub("^\\{\\{[ \\t]*|[ \\t]*\\}\\}$", "", text, perl = TRUE),
    NA_character_
  )
  list(start = as.integer(found), length = attr(found, "match.length"), text = text, name = name)
}

#' Why a request template is refused
#'
#' @param template The template's resolved text, a single string.
#' @return `NULL` for a template a reader accepts; otherwise
#'   `"unknown-placeholder"` or `"response-missing"`.
#' @export
judge_request_template_refusal <- function(template) {
  tokens <- judge_request_template_tokens(template)
  escaped <- tokens$text == "\\{{"
  known <- !is.na(tokens$name) & tokens$name %in% c("input", "response", "rubric")
  if (any(!escaped & !known)) {
    return("unknown-placeholder")
  }
  if (!any(known & tokens$name == "response")) {
    return("response-missing")
  }
  NULL
}

#' Render a judge's request template
#'
#' @param template The template's resolved text, a single string.
#' @param input,response What the default layout would put in the fields
#'   of those names, each a single string.
#' @param rubric The input's rubric, or `NULL` when it has none.
#' @return The user message, a single string.
#' @export
judge_request_render <- function(template, input, response, rubric = NULL) {
  refusal <- judge_request_template_refusal(template)
  if (!is.null(refusal)) {
    stop("request template refused: ", refusal, call. = FALSE)
  }
  values <- c(input = input, response = response, rubric = if (is.null(rubric)) "" else rubric)
  tokens <- judge_request_template_tokens(template)
  out <- character(0)
  at <- 1L
  for (i in seq_along(tokens$start)) {
    out <- c(out, substr(template, at, tokens$start[[i]] - 1L))
    out <- c(out, if (tokens$text[[i]] == "\\{{") "{{" else values[[tokens$name[[i]]]])
    at <- tokens$start[[i]] + tokens$length[[i]]
  }
  paste0(c(out, substr(template, at, nchar(template))), collapse = "")
}
