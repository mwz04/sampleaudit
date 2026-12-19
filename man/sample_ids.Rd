\name{sample_ids}
\alias{sample_ids}
\title{Extract observation IDs from a fitted model}
\usage{
sample_ids(model)
}
\arguments{
  \item{model}{A fitted \code{lm} or \code{glm} object with its saved model frame.}
}
\description{
Returns the row names of observations used in estimation, in fit order.
Zero-weight rows are excluded. For generalized linear models this uses
the prior weights.
}
\details{
Before fitting, set the input data frame's row names to stable, unique
observation IDs. Prefix digit-only IDs to distinguish them from positional
row names. The package checks the form of the IDs, and users are responsible
for their provenance and consistency across fits. For repeated measures,
assign a unique ID to each observation, for example using participant and
visit. Give each model at most one row per observation ID.

Fit with \code{model = TRUE}, the default. The saved frame reflects the
original fit, including subsetting and missing-data handling.
}
\value{A character vector of observation IDs.}
