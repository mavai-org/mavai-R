#' Fixed-horizon paired binary comparison (Companion 2.0.0, section 3.7).
#'
#' Each group represents distinct iid pair occurrences with identical observed
#' arm states. The caller establishes the design and prespecifies one criterion.
#' Unattempted pairs are the difference between planned and supplied counts.
#' Missing denotes unknown observation; unassessable denotes known delivery.
#' @export
paired_mcnemar <- function(groups, planned, endpoint = "end_to_end", alpha = 0.05) {
  count_ok <- function(x) is.numeric(x) && length(x) == 1L && is.finite(x) &&
    x >= 0 && x == floor(x) && x <= .Machine$integer.max
  stopifnot(count_ok(planned), is.numeric(alpha), length(alpha) == 1L,
            is.finite(alpha), alpha > 0, alpha < 1, length(endpoint) == 1L,
            endpoint %in% c("end_to_end", "availability", "joint_correctness"))
  states <- c("pass", "fail", "non_delivery", "unassessable", "missing", "unattempted")
  cells <- c(a = 0, b = 0, c = 0, d = 0)
  partial_pair <- FALSE
  attempted <- eligible <- unresolved <- unknown <- only_a <- only_b <- neither <- 0
  for (g in groups) {
    x <- g$reference
    y <- g$candidate
    k <- g$count
    stopifnot(length(x) == 1L, length(y) == 1L, x %in% states, y %in% states,
              count_ok(k), k > 0)
    pair <- c(x, y)
    # Entirely unstarted pairs are represented by the unused plan capacity.
    stopifnot(!all(pair == "unattempted"))
    attempted <- attempted + k
    if (any(pair == "unattempted")) {
      partial_pair <- TRUE
      unknown <- unknown + k
      next
    }
    delivered <- pair %in% c("pass", "fail", "unassessable")
    absent <- pair == "non_delivery"
    if (delivered[1] && absent[2]) only_a <- only_a + k
    if (delivered[2] && absent[1]) only_b <- only_b + k
    if (all(absent)) neither <- neither + k
    if (endpoint == "joint_correctness" && any(absent)) next
    if (endpoint == "joint_correctness" && any(pair == "missing")) {
      unknown <- unknown + k
      next
    }
    eligible <- eligible + k
    if (any(pair == "missing") || (endpoint != "availability" && any(pair == "unassessable"))) {
      unresolved <- unresolved + k
      next
    }
    passed <- if (endpoint == "availability") delivered else pair == "pass"
    index <- 1L + 2L * as.integer(!passed[1]) + as.integer(!passed[2])
    cells[index] <- cells[index] + k
  }
  stopifnot(attempted <= planned)
  out <- c(list(planned = planned, attempted = attempted, eligible = eligible,
                only_a_delivered = only_a, only_b_delivered = only_b, neither_delivered = neither,
                unknown_eligibility = unknown, unresolved = unresolved), as.list(cells),
           list(discordant = cells[["b"]] + cells[["c"]],
                reference_pass = cells[["a"]] + cells[["b"]], candidate_pass = cells[["a"]] + cells[["c"]],
                status = "complete", estimate = NA_real_, lower = NA_real_, upper = NA_real_,
                p_value = NA_real_, log_p_value = NA_real_, verdict = NA_character_))
  if (partial_pair || attempted < planned) out$status <- "incomplete"
  else if (unknown + unresolved > 0) out$status <- "unresolved"
  else if (!eligible) out$status <- "empty"
  if (out$status != "complete") return(out)

  b <- cells[["b"]]
  wins <- cells[["c"]]
  d <- b + wins
  m <- min(b, wins)
  lp <- if (abs(b - wins) <= 1) 0 else log(2) + stats::pbinom(m, d, 0.5, log.p = TRUE)
  out$log_p_value <- lp
  p <- exp(lp)
  # A positive tail below representable range is available on the log scale.
  if (p > 0) out$p_value <- p
  reject <- lp < 0 && at_most_alpha(p, alpha, function(i) {
    numerator <- 2L * sum(gmp::chooseZ(d, 0:m))
    gmp::as.bigq(numerator, gmp::as.bigz(2)^d)
  })
  out$verdict <- if (!reject) "INCONCLUSIVE" else if (wins > b) "IMPROVED" else "DEGRADED"
  out$estimate <- (wins - b) / eligible
  bounds <- function(k, n) {
    log_tail <- log(alpha) - log(4)
    c(if (k == 0) 0 else stats::qbeta(log_tail, k, n-k+1, log.p = TRUE),
      if (k == n) 1 else stats::qbeta(log_tail, k+1, n-k, lower.tail = FALSE, log.p = TRUE))
  }
  r <- bounds(d, eligible)
  q <- if (d) bounds(wins, d) else c(0, 1)
  corners <- outer(r, 2*q - 1)
  out$lower <- min(corners)
  out$upper <- max(corners)
  out
}

#' Generate paired comparison fixtures.
#' @export
generate_paired_mcnemar_cases <- function() {
  group <- function(reference, candidate, count) list(reference=reference, candidate=candidate, count=count)
  binary <- function(a,b,c,d) {
    groups <- list(group("pass","pass",a), group("pass","fail",b),
                   group("fail","pass",c), group("fail","fail",d))
    Filter(function(g) g$count > 0, groups)
  }
  make <- function(name, groups, endpoint="end_to_end", alpha=.05,
                   planned=sum(vapply(groups, function(g) g$count, numeric(1)))) {
    inputs <- list(groups=groups, planned=planned, endpoint=endpoint, alpha=alpha)
    list(name=name, inputs=inputs, expected=do.call(paired_mcnemar, inputs))
  }
  deliveries <- list(group("pass","pass",5), group("pass","non_delivery",2),
                     group("non_delivery","fail",1), group("non_delivery","non_delivery",3))
  unassessed <- c(deliveries, list(group("pass","unassessable",1)))
  list(suite="paired_mcnemar", description="One prespecified binary criterion on fixed-horizon iid pairs.",
       method="Companion 2.0.0 section 3.7, central exact McNemar and projected simultaneous Clopper-Pearson; log_p_value is natural log.",
       tolerance=1e-12, cases=list(
         make("worked",binary(943,10,36,11)), make("swapped",binary(943,36,10,11)),
         make("same_margins_five",binary(7,0,5,8)), make("same_margins_fifteen",binary(2,5,10,3)),
         make("equality",binary(7,0,5,8),alpha=1/16),
         make("just_below",binary(7,0,5,8),alpha=1/16-2^-40),
         make("ci_crosses_zero",binary(0,0,6,0)), make("balanced",binary(0,8,8,0)),
         make("no_discordance",binary(10,0,0,10)), make("empty",list()),
         make("extreme_tail",binary(0,0,2000,0)), make("tiny_alpha",binary(0,0,1000,0),alpha=1e-200),
         make("end_to_end",deliveries), make("joint_delivery",deliveries,"joint_correctness"),
         make("no_joint_delivery",list(group("non_delivery","pass",4)),"joint_correctness"),
         make("unresolved_joint",unassessed,"joint_correctness"), make("availability",unassessed,"availability"),
         make("missing",list(group("pass","missing",2)),"joint_correctness"),
         make("partial_arm",list(group("non_delivery","unattempted",1)),"joint_correctness"),
         make("partial",deliveries,planned=12)))
}
