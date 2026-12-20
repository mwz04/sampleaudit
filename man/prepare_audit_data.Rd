\name{prepare_audit_data}
\alias{prepare_audit_data}
\title{Prepare stable observation IDs from data columns}
\usage{
prepare_audit_data(data, id)
}
\arguments{
  \item{data}{A data frame to use for model fitting.}
  \item{id}{Character vector naming one or more columns that together
  identify each observation.}
}
\description{
Builds unique observation IDs from existing columns. For panel data, name
the unit and time columns, for example \code{c("firm", "year")}.
}
\details{
Use the returned data frame to fit the models. The original columns are
retained and the generated IDs are stored as row names. Missing, blank,
or duplicate keys cause an error. Use the same columns in the same order,
with consistent values, across data frames. The IDs persist across row
reordering. Pass \code{row.names()} of the prepared data as the reference
IDs for \code{\link{compare_samples}} if all eligible observations should
appear in the membership matrix.
}
\value{A data frame with the same columns and stable observation IDs as row names.}
\examples{
panel <- data.frame(firm = rep(c("A", "B"), each = 3),
                    year = rep(2020:2022, 2), x = c(2, 3, 1, 4, 5, 7),
                    y = c(3, 5, 4, 7, 6, 9))
d <- prepare_audit_data(panel, c("firm", "year"))
sample_ids(lm(y ~ x, data = d))
}
