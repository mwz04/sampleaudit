plot.sampleaudit <- function(x, main = "Estimation sample overlap (Jaccard)", ...) {
  labels <- names(x$sample_sizes)
  positions <- seq_along(labels)
  jaccard <- matrix(NA_real_, length(labels), length(labels),
                    dimnames = list(labels, labels))
  pairs <- x$pairwise
  a <- match(pairs$model_a, labels)
  b <- match(pairs$model_b, labels)
  jaccard[cbind(a, b)] <- pairs$jaccard
  jaccard[cbind(b, a)] <- pairs$jaccard
  diag(jaccard) <- ifelse(x$sample_sizes > 0, 1, NA_real_)
  cells <- jaccard[, rev(positions), drop = FALSE]

  previous <- graphics::par(mar = c(7, 7, 3, 1))
  on.exit(graphics::par(previous))
  colors <- grDevices::colorRampPalette(c("#F1F5F9", "#184774"))(101)
  graphics::image(positions, positions, cells, zlim = c(0, 1), col = colors,
                  axes = FALSE, xlab = "", ylab = "", main = main, ...)
  graphics::axis(1, at = positions, labels = labels, las = 2, tick = FALSE)
  graphics::axis(2, at = positions, labels = rev(labels), las = 2, tick = FALSE)
  graphics::text(rep(positions, times = length(labels)),
                 rep(positions, each = length(labels)),
                 labels = ifelse(is.na(cells), "NA", sprintf("%.2f", cells)),
                 col = ifelse(!is.na(cells) & cells >= 0.65, "white", "black"))
  invisible(x)
}
