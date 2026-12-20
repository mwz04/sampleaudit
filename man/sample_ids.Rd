\name{sample_ids}
\alias{sample_ids}
\title{Extract observation IDs from a fitted model}
\usage{
sample_ids(model, data = NULL, id = NULL)
}
\arguments{
  \item{model}{A fitted \code{lm} or \code{glm} object with its saved
  model frame, or a single \code{fixest::feols()} fit.}
  \item{data}{For \code{feols}, the original input data frame before any
  fitting-time subsetting, in the same row order as supplied to the fit.}
  \item{id}{For \code{feols}, optional column names used to build observation
  IDs. If omitted, the original data must already have stable row names.}
}
\description{
Returns the row names of observations used in estimation, in fit order.
Zero-weight rows are excluded. For generalized linear models this uses
the prior weights.
}
\details{
For \code{lm} and \code{glm}, use \code{\link{prepare_audit_data}} with
stable ID columns before fitting, or set stable, unique row names yourself.
Prefix manually assigned digit-only IDs to distinguish them from positional
row names. Fit with \code{model = TRUE}, the default.

For \code{feols}, the package uses estimation indices after subsetting,
missing-data handling and fixed-effect removals. Those indices refer to
the original input row order. The caller must supply that exact data frame
and order, including observations that were subsequently removed. Use the
same ID columns and column order across models. Give each model at most
one row per observation ID.
}
\value{A character vector of observation IDs.}
