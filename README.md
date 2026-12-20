# sampleaudit

Researchers often compare regression models with different specifications, but the models may not be estimated on the same observations. Differences in missing-data patterns, sample restrictions, and estimation settings can change which cases are included. Two models may therefore have the same sample size but contain different observations.

This matters when interpreting changes in estimated coefficients across specifications. Such changes may reflect differences in the model itself, changes in the estimation sample, or both.

`sampleaudit` compares estimation samples from `lm()`, `glm()`, and `fixest::feols()`. It reports observation membership and pairwise overlap and can refit `lm()` and `glm()` models on their common sample. `fixest` is an optional dependency.

## Installation

```r
install.packages("remotes")
remotes::install_github("mwz04/sampleaudit")
```

For a local copy, run `R CMD INSTALL sampleaudit` from its parent directory.

## Give each observation a stable ID

Use `prepare_audit_data()` before fitting to create observation IDs from existing columns. For panel data, provide a unit and time column, such as `c("firm", "year")`. If several records share a firm and year, include another column that identifies each record. The helper checks for missing and duplicate keys and stores the resulting IDs as row names. You can also use data that already have stable row names.

Keep the model frame with `model = TRUE`, the default for both fitting functions. The saved frame reflects subsetting and missing-value handling at fit time. Observations with zero weight are excluded from the estimation sample.

## Equal sample sizes, different observations

```r
library(sampleaudit)

panel <- data.frame(
  firm = rep(c("p01", "p02", "p03", "p04"), each = 2),
  year = rep(2020:2021, 4),
  y = c(3, 4, 8, 6, 7, 5, 10, 9),
  a = c(NA, 2, 5, 4, 6, 3, 7, NA),
  b = c(1, NA, 3, 8, 2, 5, 9, NA)
)
d <- prepare_audit_data(panel, c("firm", "year"))

fit_a <- lm(y ~ a, data = d, na.action = na.omit)
fit_b <- glm(y ~ b, data = d, na.action = na.exclude)

sample_ids(fit_a)

audit <- compare_samples(list(A = fit_a, B = fit_b), reference_ids = rownames(d))
summary(audit)
audit$membership
d[!audit$membership[, "A"], c("firm", "year")]
plot(audit)
```

Each fit uses six observations. They share five and use seven distinct observations between them. Jaccard similarity is `5 / 7` and both directional coverages are `5 / 6`. Firm `p01` appears only in B in 2020 and only in A in 2021. Neither model uses `p04` in 2021.

Without `reference_ids`, the membership matrix covers the union of the samples. Supply the full set of eligible IDs to see rows absent from every fit. The `coverage_a` and `coverage_b` columns give the fraction of each model's sample shared with the other model. A ratio with a zero denominator is `NA`.

## Refit on the same observations

```r
# Include a in both specifications to compare its coefficient.
fit_ab <- glm(y ~ a + b, data = d)
common <- refit_common(list(A = fit_a, AB = fit_ab), data = d)
common$coefficients
```

`common$models` contains the refitted models and `common$ids` contains the observations used by all of them. The table reports both estimates and their difference (B minus A). Differences are reported for shared terms with the same response expression, family, and link. Check that the terms have comparable coding and interpretation. Supply the original full data, including any columns used for weights and offsets. Coefficient differences describe the fitted models on the common sample.

## Compare a fixed-effects model

```r
# install.packages("fixest")
fit_fe <- fixest::feols(y ~ a | firm, data = panel)
compare_samples(list(A = fit_a, FE = fit_fe), data = panel,
                id = c("firm", "year"))
```

For `feols()`, supply the original input data in the exact row order used for fitting. The extracted sample includes the effect of fixed-effect removals, such as dropping singleton groups. If different `feols()` models used different input data or row orders, pass a named list of the corresponding data frames to `data`.
