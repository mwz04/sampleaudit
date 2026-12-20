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

sample_ids <- function(model, data = NULL, id = NULL) {
  model_class <- class(model)[1L]
  if (inherits(model, "fixest") && identical(model[["method"]], "feols")) {
    return(feols_sample_ids(model, data, id))
  }
  if (!model_class %in% c("lm", "glm")) {
    stop("Expected a fitted lm or glm model, or a single fixest::feols() fit.",
         call. = FALSE)
  }

  frame <- model[["model"]]
  if (!is.data.frame(frame)) {
    stop("The model frame is missing. Refit with model = TRUE.", call. = FALSE)
  }
  ids <- row.names(frame)
  validate_ids(ids, "Model frame row names")
  if (any(grepl("^id:.*\\|\\.[0-9]+$", ids))) {
    stop("The fit contains a repeated observation ID. Use each row once per fit.",
         call. = FALSE)
  }

  # Stored weights align with the stored frame even under na.exclude.
  # GLM prior weights also account for binomial rows with zero trials.
  weights <- if (model_class == "glm") model[["prior.weights"]] else model[["weights"]]
  if (!is.null(weights)) {
    ids <- ids[weights > 0]
  }
  ids
}

feols_sample_ids <- function(model, data, id) {
  if (!is.data.frame(data)) {
    stop("For feols fits, supply the original data frame in its fit-time row order.",
         call. = FALSE)
  }
  if (!requireNamespace("fixest", quietly = TRUE)) {
    stop("Install the optional fixest package to inspect feols fits.", call. = FALSE)
  }
  if (nrow(data) != model[["nobs_origin"]]) {
    stop("The supplied feols data must have the original number of rows.", call. = FALSE)
  }
  ids <- if (is.null(id)) row.names(data) else row.names(prepare_audit_data(data, id))
  validate_ids(ids, "Original feols data row names")
  rows <- fixest::obs(model)
  if (length(rows) != stats::nobs(model) || anyNA(rows) ||
      any(rows < 1L | rows > length(ids)) || anyDuplicated(rows)) {
    stop("Could not map the feols sample to unique rows in the original data.",
         call. = FALSE)
  }
  ids[rows]
}
