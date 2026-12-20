library(sampleaudit)

raw <- data.frame(
  firm = rep(LETTERS[1:4], each = 4), year = rep(2020:2023, 4),
  x = c(2, 5, 3, 4, 6, 4, 8, 7, 5, 8, 6, 10, 9, 12, 13, 11),
  z = c(5, NA, 2, 6, 3, 7, 5, 4, 9, 3, 8, 6, NA, NA, 3, NA),
  y = c(5, 8, 6, 9, 8, 7, 13, 10, 10, 12, 11, 15, 16, 12, 20, 15),
  w = c(0, rep(1:2, length.out = 15)), o = rep(c(0, 1), 8)
)
key <- c("firm", "year")
d <- prepare_audit_data(raw, key)
ids <- rownames(d)
reversed <- rev(seq_len(nrow(d)))
stopifnot(identical(rownames(prepare_audit_data(raw[reversed, ], key)), ids[reversed]),
          identical(d$firm, raw$firm), identical(d$year, raw$year))

expect_error <- function(expr, pattern) {
  error <- tryCatch(force(expr), error = identity)
  stopifnot(inherits(error, "error"), grepl(pattern, conditionMessage(error)))
}
expect_error(prepare_audit_data(raw, "firm"), "uniquely identify")
expect_error(prepare_audit_data(raw, "absent"), "distinct columns")
expect_error(prepare_audit_data(data.frame(id = c(1, NA)), "id"), "missing")
stopifnot(length(unique(rownames(prepare_audit_data(
  data.frame(a = c("a|b", "a"), b = c("c", "b|c")), c("a", "b")
)))) == 2L)
expect_error(sample_ids(lm(y ~ x, data = d, subset = c(1, 1, 2:4))),
             "repeated observation ID")

a <- lm(y ~ x, data = d, subset = year < 2023, weights = w, offset = o)
b <- glm(y ~ x + z, data = d, family = gaussian(), subset = year >= 2021,
         weights = w, offset = o, na.action = na.exclude)
rows <- with(raw, year >= 2021 & year < 2023 & w > 0 & !is.na(z))
audit <- compare_samples(list(A = a, B = b), reference_ids = ids)
common <- refit_common(list(A = a, B = b), data = raw, id = key)
expected_a <- lm(y ~ x, data = d, subset = rows, weights = w, offset = o)
expected_b <- glm(y ~ x + z, data = d, subset = rows, weights = w, offset = o)
table <- common$coefficients
stopifnot(
  identical(common$ids, ids[rows]), audit$pairwise$n_shared == sum(rows),
  identical(sample_ids(common$models$A), ids[rows]),
  identical(sample_ids(common$models$B), ids[rows]),
  isTRUE(all.equal(coef(common$models$A), coef(expected_a))),
  isTRUE(all.equal(coef(common$models$B), coef(expected_b))),
  isTRUE(all.equal(table$difference[table$term == "x"],
                   unname(coef(expected_b)["x"] - coef(expected_a)["x"]))),
  is.na(table$difference[table$term == "z"]),
  identical(sample_ids(update(common$models$A)), ids[rows])
)

polynomial <- lm(y ~ poly(x, 2), data = d)
stopifnot(identical(refit_common(list(A = polynomial, B = b), d)$ids, sample_ids(b)))
count_model <- glm(y ~ x, data = d, family = poisson())
stopifnot(all(is.na(refit_common(list(A = a, B = count_model), d)$coefficients$difference)))
changed <- d
changed$x[rows] <- changed$x[rows] + 1
expect_error(refit_common(list(A = a, B = b), changed), "Fit-time values differ")
expect_error(refit_common(list(A = a, B = b), d[!rows, ]), "contain all shared")
expect_error(refit_common(list(A = lm(y ~ x, d, subset = 1:4),
                               B = lm(y ~ x, d, subset = 5:8)), d), "no observations")

if (requireNamespace("fixest", quietly = TRUE)) {
  reversed_data <- raw[reversed, ]
  fe <- fixest::feols(y ~ x + z | firm, data = reversed_data, data.save = TRUE,
                     subset = ~ year > 2020, fixef.rm = "singletons", notes = FALSE)
  # Firm D has one eligible row and is removed as a singleton.
  expected_fe <- with(reversed_data, year > 2020 & !is.na(z) & firm != "D")
  expected_ids <- ids[reversed][expected_fe]
  stopifnot(identical(sample_ids(fe, reversed_data, key), expected_ids),
            length(expected_ids) == nobs(fe))
  mixed <- compare_samples(list(A = a, FE = fe), reference_ids = ids,
                           data = list(FE = reversed_data), id = key)
  stopifnot(identical(rownames(mixed$membership)[mixed$membership[, "FE"]],
                      ids[ids %in% expected_ids]),
            mixed$pairwise$n_shared == length(intersect(sample_ids(a), expected_ids)))
  fe_without_data <- fixest::feols(y ~ x + z | firm, data = d, notes = FALSE)
  stopifnot(identical(sample_ids(fe_without_data, d), ids[d$firm != "D" & !is.na(d$z)]))
  expect_error(sample_ids(fe_without_data), "original data frame")
  expect_error(sample_ids(fe, reversed_data[-1, ], key), "original number of rows")
  expect_error(refit_common(list(A = a, FE = fe), d), "supports lm and glm")
} else {
  message("Skipping feols tests because fixest is unavailable.")
}
