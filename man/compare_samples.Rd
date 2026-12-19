\name{compare_samples}
\alias{compare_samples}
\alias{plot.sampleaudit}
\alias{print.sampleaudit}
\alias{summary.sampleaudit}
\title{Compare the estimation samples of fitted regressions}
\usage{
compare_samples(models, reference_ids = NULL)

\method{print}{sampleaudit}(x, ...)

\method{summary}{sampleaudit}(object, ...)

\method{plot}{sampleaudit}(x, main = "Estimation sample overlap (Jaccard)", ...)
}
\arguments{
  \item{models}{A named list of at least two fitted \code{lm} or \code{glm}
  models with saved model frames and stable observation IDs as row names.
  See \code{\link{sample_ids}}.}
  \item{reference_ids}{Optional character vector of unique observation IDs
  containing all used IDs. Defaults to the union of the estimation samples.}
  \item{x, object}{A result from \code{compare_samples()}.}
  \item{main}{Title of the Jaccard heatmap.}
  \item{...}{Additional arguments for \code{print.data.frame()} or
  \code{graphics::image()}. Unused by \code{summary()}.}
}
\description{
Aligns models by observation ID and reports which IDs were used by each
model. Supply the full set of eligible IDs to see observations excluded
from every model.
}
\details{
Jaccard similarity is the intersection size divided by the union size.
The directional coverages divide the intersection size by the size of
model A and model B, respectively. Ratios with zero denominators are
\code{NA}. The plot shows pairwise Jaccard similarity on a 0 to 1 scale.
}
\value{
An object of class \code{sampleaudit} with these components:
\describe{
  \item{\code{membership}}{Logical matrix. Rows are reference IDs, columns
  are model names, and \code{TRUE} denotes membership in the model's sample.}
  \item{\code{sample_sizes}}{Named vector of sample sizes.}
  \item{\code{pairwise}}{Data frame with one row per pair of models, sample
  sizes, intersection and union sizes, and the three overlap measures.}
}
\code{summary()} returns the sample sizes and pairwise table. The print
and plot methods return the comparison invisibly.
}
\examples{
d <- data.frame(y = c(3, 2, 5, 4, 7),
                a = c(NA, 2, 3, 4, 5), b = c(1, NA, 3, 4, 5),
                row.names = paste0("obs-", 1:5))
audit <- compare_samples(list(A = lm(y ~ a, data = d),
                              B = glm(y ~ b, data = d)),
                         reference_ids = row.names(d))
summary(audit)
row.names(audit$membership)[!audit$membership[, "A"]]
plot(audit)
}
