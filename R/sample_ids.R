# Positional row names can survive subsetting and look like explicit labels.
validate_ids <- function(ids, label) {
  if (!is.character(ids) || !is.null(dim(ids)) || anyNA(ids) ||
      any(!nzchar(trimws(ids))) || anyDuplicated(ids)) {
    stop(label, " must be unique, nonblank character IDs.", call. = FALSE)
  }
  if (any(grepl("^[0-9]+$", ids))) {
    stop(label, " must use stable IDs. Prefix digit-only IDs before fitting.",
         call. = FALSE)
  }
}

sample_ids <- function(model) {
  model_class <- class(model)[1L]
  if (!model_class %in% c("lm", "glm")) {
    stop("Expected a fitted lm or glm model.", call. = FALSE)
  }

  frame <- model[["model"]]
  if (!is.data.frame(frame)) {
    stop("The model frame is missing. Refit with model = TRUE.", call. = FALSE)
  }
  ids <- row.names(frame)
  validate_ids(ids, "Model frame row names")

  # Stored weights align with the stored frame even under na.exclude.
  # GLM prior weights also account for binomial rows with zero trials.
  weights <- if (model_class == "glm") model[["prior.weights"]] else model[["weights"]]
  if (!is.null(weights)) {
    ids <- ids[weights > 0]
  }
  ids
}
