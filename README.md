# sampleaudit

Researchers often compare regression models with different specifications, but the models may not be estimated on the same observations. Differences in missing-data patterns, sample restrictions, and estimation settings can change which cases are included. Two models may therefore have the same sample size but contain different observations.

This matters when interpreting changes in estimated coefficients across specifications. Such changes may reflect differences in the model itself, changes in the estimation sample, or both.

sampleaudit compares the observations used by fitted lm() and glm() models. It reports sample membership by observation ID, summarizes pairwise overlap, and produces a Jaccard heatmap using base R graphics. The package has no additional dependencies.

## Installation

From the directory containing sampleaudit/, run:

R CMD INSTALL sampleaudit

## Give each observation a stable ID

Before fitting, set the data frame's row names from an ID that uniquely identifies each observation across all models. Prefix digit-only IDs, for example with `obs-`, to distinguish them from R's positional row names. The package checks the IDs' form. You are responsible for ensuring they refer to the same observations across models. For repeated measurements, use an observation-level key such as participant plus visit. Each ID should appear at most once per fit.

Keep the model frame with `model = TRUE`, the default for both fitting functions. The saved frame reflects subsetting and missing-value handling at fit time. Observations with zero weight are excluded from the estimation sample.

## Equal sample sizes, different observations

```r
library(sampleaudit)

d <- data.frame(
  id = c("p01-v1", "p01-v2", "p02-v1", "p02-v2",
         "p03-v1", "p03-v2", "p04-v1", "p04-v2"),
  y = c(3, 4, 8, 6, 7, 5, 10, 9),
  a = c(NA, 2, 5, 4, 6, 3, 7, NA),
  b = c(1, NA, 5, 4, 6, 3, 7, NA)
)
rownames(d) <- d$id

fit_a <- lm(y ~ a, data = d, na.action = na.omit)
fit_b <- glm(y ~ b, data = d, na.action = na.exclude)

sample_ids(fit_a)

audit <- compare_samples(list(A = fit_a, B = fit_b), reference_ids = d$id)
summary(audit)
audit$membership
rownames(audit$membership)[!audit$membership[, "A"]]
plot(audit)
```

Each fit uses six observations. They share five and use seven distinct observations between them. Jaccard similarity is `5 / 7` and both directional coverages are `5 / 6`. `p01-v1` appears only in B, `p01-v2` only in A, and `p04-v2` appears in neither.

Without `reference_ids`, the membership matrix covers the union of the samples. Supply the full set of eligible IDs to see rows absent from every fit. The `coverage_a` and `coverage_b` columns give the fraction of each model's sample shared with the other model. A ratio with a zero denominator is `NA`.
