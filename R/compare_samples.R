compare_samples <- function(models, reference_ids = NULL, data = NULL, id = NULL) {
  labels <- model_labels(models)
  per_model <- is.list(data) && !is.data.frame(data)
  if (per_model && (is.null(names(data)) || anyDuplicated(names(data)) ||
                    !all(names(data) %in% labels))) {
    stop("Name each original data frame for its corresponding model.", call. = FALSE)
  }
  samples <- lapply(labels, function(label) {
    model_data <- if (per_model) data[[label]] else data
    sample_ids(models[[label]], data = model_data, id = id)
  })
  used_ids <- unique(as.character(unlist(samples, use.names = FALSE)))
  if (is.null(reference_ids)) {
    reference_ids <- used_ids
  } else {
    validate_ids(reference_ids, "Reference IDs")
    if (!all(used_ids %in% reference_ids)) {
      stop("Reference IDs must include every observation used by the models.",
           call. = FALSE)
    }
  }

  membership <- matrix(
    vapply(samples, function(ids) reference_ids %in% ids,
           logical(length(reference_ids))),
    nrow = length(reference_ids), ncol = length(models),
    dimnames = list(reference_ids, labels)
  )
  sample_sizes <- colSums(membership)
  shared <- crossprod(membership)
  pairs <- which(upper.tri(shared), arr.ind = TRUE)
  a <- pairs[, 1L]
  b <- pairs[, 2L]
  n_a <- sample_sizes[a]
  n_b <- sample_sizes[b]
  n_shared <- shared[pairs]
  n_union <- n_a + n_b - n_shared

  pairwise <- data.frame(
    model_a = labels[a], model_b = labels[b],
    n_a = n_a, n_b = n_b, n_shared = n_shared, n_union = n_union,
    jaccard = overlap_ratio(n_shared, n_union),
    coverage_a = overlap_ratio(n_shared, n_a),
    coverage_b = overlap_ratio(n_shared, n_b),
    row.names = NULL, stringsAsFactors = FALSE
  )

  structure(list(membership = membership, sample_sizes = sample_sizes,
                 pairwise = pairwise), class = "sampleaudit")
}

model_labels <- function(models) {
  labels <- names(models)
  if (!is.list(models) || length(models) < 2L || is.null(labels) ||
      anyNA(labels) || any(!nzchar(trimws(labels))) || anyDuplicated(labels)) {
    stop("Provide a list of at least two models with unique, nonblank names.",
         call. = FALSE)
  }
  labels
}

overlap_ratio <- function(shared, total) {
  ifelse(total > 0, shared / total, NA_real_)
}

summary.sampleaudit <- function(object, ...) {
  list(sample_sizes = object$sample_sizes, pairwise = object$pairwise)
}

print.sampleaudit <- function(x, ...) {
  cat("Estimation sample sizes\n")
  print(x$sample_sizes)
  cat("\nPairwise sample overlap\n")
  print(x$pairwise, row.names = FALSE, ...)
  invisible(x)
}
