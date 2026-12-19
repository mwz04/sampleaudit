library(sampleaudit)

d <- data.frame(
  y = c(3, 4, 8, 6, 7, 5, 10, 9),
  a = c(NA, 2, 5, 4, 6, 3, 7, NA),
  b = c(1, NA, 5, 4, 6, 3, 7, NA),
  w = c(1, 1, 1, 0, 1, 1, 1, 1),
  row.names = paste0("obs-", 1:8)
)
ids <- rownames(d)
a <- lm(y ~ a, data = d, na.action = na.omit)
b <- glm(y ~ b, data = d, na.action = na.exclude)
audit <- compare_samples(list(A = a, B = b), reference_ids = ids)
pair <- audit$pairwise
stopifnot(
  identical(sample_ids(a), ids[2:7]),
  identical(sample_ids(b), ids[c(1, 3:7)]),
  identical(audit$membership[, "A"], setNames(ids %in% ids[2:7], ids)),
  identical(audit$membership[, "B"], setNames(ids %in% ids[c(1, 3:7)], ids)),
  identical(audit$sample_sizes, c(A = 6, B = 6)),
  pair$n_shared == 5, pair$n_union == 7, pair$jaccard == 5 / 7,
  pair$coverage_a == 5 / 6, pair$coverage_b == 5 / 6,
  identical(summary(audit)$pairwise, pair),
  identical(rownames(compare_samples(list(A = a, B = b))$membership),
            ids[c(2:7, 1)])
)

# Check alignment by ID after reordering, subsetting and excluding zero weights.
reordered <- d[8:1, ]
c_fit <- lm(y ~ b, data = reordered, subset = y <= 8, weights = w,
            na.action = na.exclude)
stopifnot(identical(sample_ids(c_fit), ids[c(6, 5, 3, 1)]))
three <- compare_samples(list(A = a, B = b, C = c_fit), reference_ids = ids)
ac <- subset(three$pairwise, model_a == "A" & model_b == "C")
stopifnot(nrow(three$pairwise) == 3L, ac$n_shared == 3,
          ac$coverage_a == 3 / 6, ac$coverage_b == 3 / 4)

# With grouped binomial data, prior weights also exclude zero-trial rows.
d$success <- c(0, 2, 2, 1, 1, 1, 2, 1)
d$failure <- c(0, 2, 1, 2, 2, 1, 1, 2)
binom <- glm(cbind(success, failure) ~ b, family = binomial(), data = d,
             weights = w, na.action = na.exclude)
stopifnot(identical(sample_ids(binom), ids[c(3, 5:7)]),
          length(sample_ids(binom)) == nobs(binom))

disjoint <- compare_samples(list(A = lm(y ~ 1, d, subset = 1:4),
                                 B = lm(y ~ 1, d, subset = 5:8)))
stopifnot(disjoint$pairwise$jaccard == 0)
empty <- lm(y ~ 1, d, weights = rep(0, nrow(d)))
two_empty <- compare_samples(list(A = empty, B = empty))
stopifnot(nrow(two_empty$membership) == 0L, is.na(two_empty$pairwise$jaccard),
          is.na(two_empty$pairwise$coverage_a))

expect_error <- function(expr, pattern) {
  error <- tryCatch(force(expr), error = identity)
  stopifnot(inherits(error, "error"), grepl(pattern, conditionMessage(error)))
}
expect_error(sample_ids(lm(mpg ~ wt, data = data.frame(mpg = 1:5, wt = 1:5),
                           subset = 2:4)), "stable IDs")
expect_error(sample_ids(lm(y ~ a, d, model = FALSE)), "model = TRUE")
expect_error(sample_ids(list()), "fitted lm or glm")
expect_error(compare_samples(list(a, b)), "unique, nonblank names")
expect_error(compare_samples(list(A = a, B = b), ids[-1]), "every observation")
expect_error(compare_samples(list(A = a, B = b), c(ids, ids[1])), "unique")

figure <- tempfile(fileext = ".pdf")
grDevices::pdf(figure)
plot(audit)
plot(three)
plot(two_empty)
grDevices::dev.off()
stopifnot(file.info(figure)$size > 0)
unlink(figure)
