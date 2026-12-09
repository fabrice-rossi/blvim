#' A dark ggplot2 theme, whose ink is white
#'
#' @returns a complete theme (ggplot2 4 or later)
#' @noRd
dark_theme <- function() {
  ggplot2::theme_grey(ink = "white", paper = "black")
}

#' Whether colours are white
#'
#' @param colours a vector of colours (names or hexadecimal codes)
#' @returns `TRUE` when all the colours are white, whatever their transparency
#' @noRd
all_white <- function(colours) {
  length(colours) > 0 && all(grDevices::col2rgb(colours) == 255)
}

#' Colours of the points of the legends of a plot
#'
#' @param plot a ggplot object
#' @returns a list with the `fill` and the `col` of the point grobs of the
#'   keys of the legends
#' @noRd
legend_point_colours <- function(plot) {
  ## no Rplots.pdf
  withr::local_pdf(NULL)
  table <- ggplot2::ggplotGrob(plot)
  boxes <- table$grobs[grepl("guide-box", table$layout$name)]
  colours <- list(fill = character(), col = character())
  walk <- function(grob) {
    if (inherits(grob, "points")) {
      colours$fill <<- c(colours$fill, grob$gp$fill)
      colours$col <<- c(colours$col, grob$gp$col)
    }
    lapply(c(grob$grobs, grob$children), walk)
  }
  lapply(boxes, walk)
  colours
}

#' Data of the point layers of a plot
#'
#' @param plot a ggplot object
#' @returns the data of the first layer that uses `ggplot2::geom_point()`
#' @noRd
point_layer_data <- function(plot) {
  is_point <- vapply(
    plot$layers, function(l) inherits(l$geom, "GeomPoint"), logical(1)
  )
  ggplot2::layer_data(plot, which(is_point)[1])
}

#' Layer of the names of a map
#'
#' @param plot a ggplot object whose last layer, apart from the blank layer
#'   of the facets of the grid plots (see `add_facets()`), draws the names of
#'   the locations (see `sim_autoplot_add_names()`)
#' @returns the last layer of the plot that is not blank
#' @noRd
names_layer <- function(plot) {
  ## the blank layer of the facets of the grid plots is left out
  layers <- Filter(function(layer) !inherits(layer$geom, "GeomBlank"), plot$layers)
  layers[[length(layers)]]
}
