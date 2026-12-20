prepare_audit_data <- function(data, id) {
  if (!is.data.frame(data)) {
    stop("data must be a data frame.", call. = FALSE)
  }
  data <- as.data.frame(data)
  if (!is.character(id) || !length(id) || anyNA(id) ||
      any(!nzchar(id)) || anyDuplicated(id) || !all(id %in% names(data))) {
    stop("id must name one or more distinct columns in data.", call. = FALSE)
  }

  parts <- lapply(data[id], function(column) {
    if (!is.atomic(column) || !is.null(dim(column)) || anyNA(column)) {
      stop("ID columns must be vectors with no missing values.", call. = FALSE)
    }
    value <- enc2utf8(as.character(column))
    if (any(!nzchar(trimws(value)))) {
      stop("ID columns must have no blank values.", call. = FALSE)
    }
    # A byte length before each value prevents collisions with embedded separators.
    sprintf("%d:%s|", nchar(value, type = "bytes"), value)
  })
  ids <- sprintf("id:%s", do.call(paste0, unname(parts)))
  if (anyDuplicated(ids)) {
    stop("The ID columns must uniquely identify each observation.", call. = FALSE)
  }
  row.names(data) <- ids
  data
}
