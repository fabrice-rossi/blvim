## tools for graphical representations

## turns a collection of values into a collection of intervals. If the sorted
## values in x are a, b, c, the output is x_0, (a+b)/2, (b+c)/2, x_1
## with x_0=a-(b-a)/2 and x_1=c+(b+c)/2
to_rect <- function(x, inverse = FALSE) {
  if (inverse) {
    x <- 1 / x
  }
  xu <- sort(unique(x))
  xi <- match(x, xu)
  if (length(xu) == 1) {
    delta <- abs(xu) * 0.5
    list(min = rep(xu - delta, length(x)), max = rep(xu + delta, length(x)))
  } else {
    xcenter <- (xu[-length(xu)] + xu[2:length(xu)]) / 2
    xmin <- c(2 * xu[1] - xcenter[1], xcenter)
    xmax <- c(xcenter, 2 * xu[length(xu)] - xcenter[length(xcenter)])
    list(min = xmin[xi], max = xmax[xi])
  }
}

#'
#' @param op origin positions
#' @param dp destination positions
#' @param Y flow matrix
#' @param cut_off cut off threshold
#'
#' @noRd
flow_to_lines <- function(op, dp, Y, cut_off, use_names = FALSE) {
  x_df <- expand.grid(x = op[, 1], xend = dp[, 1])
  y_df <- expand.grid(y = op[, 2], yend = dp[, 2])
  if (use_names) {
    dim_names <- colnames(op)
    if (!is.null(dim_names)) {
      names(x_df)[1] <- dim_names[1]
      names(y_df)[1] <- dim_names[2]
    }
  }
  pre <- cbind(x_df, y_df, flow = as.vector(Y))
  pre[pre$flow >= cut_off, ]
}

# this function is introduced only to ease mocking in tests
has_ggrepel <- function() {
  rlang::is_installed("ggrepel")
}

## vertical names on the horizontal axis when they would overlap if displayed
## horizontally (estimated from the number and the length of the names)
rotate_x_names <- function(labels, max_chars = 60) {
  labels <- as.character(labels)
  if (length(labels) * max(nchar(labels), 0L) > max_chars) {
    ggplot2::theme(axis.text.x = ggplot2::element_text(
      angle = 90, hjust = 1, vjust = 0.5
    ))
  } else {
    NULL
  }
}

## transformation argument of the continuous scales of ggplot2 (`trans` before
## ggplot2 3.5.0)
transform_arg <- function(transform) {
  if (rlang::is_installed("ggplot2", version = "3.5.0")) {
    list(transform = transform)
  } else {
    list(trans = transform)
  }
}

## TRUE for the identity transformation, given by name or as a transformation
## object of the scales package
is_identity_transform <- function(transform) {
  if (is.character(transform)) {
    identical(transform, "identity")
  } else {
    identical(transform$name, "identity")
  }
}

## linewidth scale for flows represented by segments, with the transformation
## flow_transform and the range of widths flow_linewidth: by default, the
## smallest flows vanish, except for nodal flows which are all significant
flow_linewidth_scale <- function(flows, flow_transform = "identity",
                                 flow_linewidth = NULL) {
  if (!is.null(flow_linewidth)) {
    linewidth_range <- flow_linewidth
  } else if (flows == "nodal") {
    linewidth_range <- c(0.25, 1.5)
  } else {
    linewidth_range <- c(0, 1.5)
  }
  do.call(
    ggplot2::scale_linewidth_continuous,
    c(list(range = linewidth_range), transform_arg(flow_transform))
  )
}

## fill scale for flows represented by a matrix, with the transformation
## flow_transform (NULL for the identity, to keep the default scale of
## ggplot2)
flow_fill_scale <- function(flow_transform = "identity") {
  if (is_identity_transform(flow_transform)) {
    NULL
  } else {
    do.call(ggplot2::scale_fill_continuous, transform_arg(flow_transform))
  }
}
