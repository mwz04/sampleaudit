\name{refit_common}
\alias{refit_common}
\title{Refit regressions and compare coefficients on common observations}
\usage{
refit_common(models, data, id = NULL)
}
\arguments{
  \item{models}{A named list of at least two fitted \code{lm} or \code{glm}
  models with saved frames.}
  \item{data}{The original, unmodified data frame used for fitting.
  Preserve its row order when a model uses external row-aligned vectors
  or order-dependent expressions.}
  \item{id}{Optional column names used with \code{\link{prepare_audit_data}}
  before fitting. Supply them in the same order if \code{data} still has
  its original row names.}
}
\description{
Refits the models on the intersection of their estimation samples and
compares the resulting coefficients.
}
\details{
Each original subset is replaced with the common observation rows. The
other fitting arguments are retained and any external variables referenced
by the model must still be available. Formula expressions are evaluated on
the supplied full data before subsetting, as in base R. The function checks
that all refits used the common IDs and that the model frame values agree
with the original fits for those observations.

Coefficient differences are model B minus model A for matching term names.
Missing or aliased terms yield \code{NA}. Differences are also \code{NA}
when the response expression, family or link differs. Check that the
coefficients have comparable coding, contrasts and interpretation before
interpreting differences. These are descriptive differences on the common
sample.
}
\value{
A list with \code{ids}, the common observation IDs, \code{models}, the
named refitted model objects, and \code{coefficients}, a data frame with
one row per pair of models and coefficient term.
}
\examples{
d <- prepare_audit_data(data.frame(
  id = 1:6, y = c(3, 2, 5, 4, 7, 9),
  a = c(NA, 2, 3, 4, 5, 7), b = c(1, 2, 5, 3, 6, NA)
), "id")
fits <- list(A = lm(y ~ a, data = d), B = glm(y ~ a + b, data = d))
refit_common(fits, d)$coefficients
}
