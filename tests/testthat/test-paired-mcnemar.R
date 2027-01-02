paired_table <- function(b, c, n, alpha=.05) {
  groups <- list(list(reference="pass", candidate="fail", count=b),
                 list(reference="fail", candidate="pass", count=c),
                 list(reference="pass", candidate="pass", count=n-b-c))
  paired_mcnemar(Filter(function(g) g$count > 0, groups), n, alpha=alpha)
}

test_that("paired direction, closed interval and inclusive threshold are independent", {
  x <- paired_table(10,36,1000)
  y <- paired_table(36,10,1000)
  expect_equal(x$p_value, 2751720633/17592186044416)
  expect_equal(c(x$lower,x$upper), c(.007488001916,.050716068065), tolerance=1e-9)
  expect_equal(c(y$lower,y$upper), -c(x$upper,x$lower))
  expect_identical(y$verdict, "DEGRADED")
  expect_identical(paired_table(0,5,20,1/16)$verdict, "IMPROVED")
  expect_identical(paired_table(0,5,20,1/16-2^-40)$verdict, "INCONCLUSIVE")
  expect_lt(paired_table(0,6,6)$lower, 0)
  expect_equal(paired_table(0,0,20)$upper, -expm1(log(.05/4)/20))
  expect_equal(paired_table(0,2000,2000)$log_p_value, -1999*log(2))
  expect_true(is.na(paired_table(0,2000,2000)$p_value))
})

test_that("invalid binary tables are refused and partial analyses have no inference", {
  expect_error(paired_mcnemar(list(list(reference="other", candidate="pass",count=1)),1))
  expect_error(paired_table(0,2,1))
  expect_error(paired_table(0,0,1,0))
  cases <- generate_paired_mcnemar_cases()$cases
  results <- setNames(lapply(cases, function(x) x$expected), vapply(cases, function(x) x$name, ""))
  expect_identical(results$availability$status, "complete")
  expect_equal(results$joint_delivery$eligible, 5)
  expect_equal(results$unresolved_joint$unresolved, 1)
  expect_equal(results$missing$unknown_eligibility, 2)
  for (name in c("empty","unresolved_joint","missing","partial","partial_arm","no_joint_delivery")) {
    x <- results[[name]]
    expect_true(all(is.na(unlist(x[c("estimate","lower","upper","verdict","p_value","log_p_value")]))))
  }
})

test_that("enumerated null size and projected interval coverage respect nominal bounds", {
  for (n in c(1,5,12)) {
    tables <- expand.grid(b=0:n,c=0:n)
    tables <- subset(tables,b+c <= n)
    values <- Map(function(b,c) paired_table(b,c,n), tables$b,tables$c)
    lower <- vapply(values, function(v) v$lower, 0)
    upper <- vapply(values, function(v) v$upper, 0)
    reject <- vapply(values, function(v) v$verdict != "INCONCLUSIVE", TRUE)
    for (r in c(0,.03,.4,.9,1)) for (q in c(0,.15,.5,.85,1)) {
      d <- tables$b+tables$c
      mass <- dbinom(d,n,r)*dbinom(tables$c,d,q)
      delta <- r*(2*q-1)
      expect_gte(sum(mass[lower <= delta & upper >= delta]), .95-1e-13)
      if (q==.5) expect_lte(sum(mass[reject]), .05+1e-13)
    }
  }
})
