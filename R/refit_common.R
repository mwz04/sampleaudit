refit_common <- function(models, data, id = NULL) {
  labels <- model_labels(models)
  if (!all(vapply(models, function(model) class(model)[1L] %in% c("lm", "glm"),
                  logical(1)))) {
    stop("Common-sample refitting supports lm and glm models.", call. = FALSE)
  }
  if (!is.data.frame(data)) {
    stop("Supply the original fitting data as a data frame.", call. = FALSE)
  }
  data_call <- substitute(data)
  if (!is.null(id)) {
    data <- prepare_audit_data(data, id)
    data_call <- substitute(sampleaudit::prepare_audit_data(raw, ids),
                            list(raw = data_call, ids = id))
  }

  samples <- lapply(models, sample_ids)
  shared <- Reduce(intersect, samples)
  if (!length(shared)) {
    stop("There are no observations shared by all models.", call. = FALSE)
  }
  if (!all(shared %in% row.names(data))) {
    stop("The supplied data must contain all shared observation IDs.", call. = FALSE)
  }
  rows <- which(row.names(data) %in% shared)
  ids <- row.names(data)[rows]

  fits <- lapply(labels, function(label) {
    model <- models[[label]]
    tryCatch(refit_model(model, data, data_call, rows, ids), error = function(e) {
      stop("Could not refit model '", label, "': ", conditionMessage(e), call. = FALSE)
    })
  })
  names(fits) <- labels
  pairs <- utils::combn(labels, 2L, simplify = FALSE)
  comparisons <- lapply(pairs, function(pair) compare_coefficients(fits, pair))
  list(ids = ids, models = fits, coefficients = do.call(rbind, comparisons))
}

refit_model <- function(model, data, data_call, rows, ids) {
  original_call <- stats::getCall(model)
  call <- original_call
  formula <- stats::formula(model)
  if (inherits(model, "glm")) {
    call[[1L]] <- quote(stats::glm)
    call[["family"]] <- model[["family"]]
    call[["control"]] <- model[["control"]]
  } else {
    call[[1L]] <- quote(stats::lm)
  }
  call[["formula"]] <- formula
  call[["data"]] <- quote(.sampleaudit_data)
  call[["subset"]] <- rows
  call[["model"]] <- TRUE
  fit <- eval(call, list(.sampleaudit_data = data), environment(formula))
  if (!identical(sample_ids(fit), ids)) {
    stop("The refit did not use every common observation.", call. = FALSE)
  }
  original_values <- frame_values(model[["model"]], ids)
  refitted_values <- frame_values(fit[["model"]], ids)
  if (!isTRUE(all.equal(original_values, refitted_values,
                        check.attributes = FALSE, tolerance = 0))) {
    stop("Fit-time values differ on the common rows. Supply the original, unmodified data.",
         call. = FALSE)
  }
  fit$call[["data"]] <- data_call
  if (inherits(model, "glm")) {
    fit$call[["family"]] <- original_call[["family"]]
    fit$call[["control"]] <- original_call[["control"]]
  }
  fit
}

frame_values <- function(frame, ids) {
  lapply(frame[ids, , drop = FALSE], function(column) {
    if (is.factor(column)) as.character(column) else column
  })
}

compare_coefficients <- function(models, pair) {
  a <- models[[pair[1L]]]
  b <- models[[pair[2L]]]
  coef_a <- stats::coef(a)
  coef_b <- stats::coef(b)
  terms <- as.character(union(names(coef_a), names(coef_b)))
  estimate_a <- unname(coef_a[terms])
  estimate_b <- unname(coef_b[terms])
  family_a <- stats::family(a)
  family_b <- stats::family(b)
  same_response <- identical(stats::formula(a)[[2L]], stats::formula(b)[[2L]])
  same_scale <- identical(family_a$family, family_b$family) &&
    identical(family_a$link, family_b$link)
  data.frame(model_a = rep(pair[1L], length(terms)),
             model_b = rep(pair[2L], length(terms)), term = terms,
             estimate_a = estimate_a, estimate_b = estimate_b,
             difference = if (same_response && same_scale) estimate_b - estimate_a
             else rep(NA_real_, length(terms)), stringsAsFactors = FALSE)
}
