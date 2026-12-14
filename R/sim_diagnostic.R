#' Create a diagnostic object of a spatial interaction model
#'
#' @param ... the named components of the diagnostic
#' @param class the subclasses of the object, placed before `"sim_diagnostic"`
#' @returns an object of class `c(class, "sim_diagnostic")`: a list of the
#'   components given in `...`
#' @noRd
new_sim_diagnostic <- function(...,
                               class = character()) {
  structure(
    list(
      ...
    ),
    class = c(class, "sim_diagnostic")
  )
}

#' Describe the diagnostic of a spatial interaction model with cli
#'
#' Generic function used by `format.sim_diagnostic()`: each method emits cli
#' text describing the diagnostic, in a `cli::cli_format_method()` context.
#'
#' @param sim_d a diagnostic object, of class `sim_diagnostic`
#' @param ... additional parameters for the methods
#' @returns the value of the last cli call, used for its side effect
#' @noRd
sim_diagnostic_cli_rep <- function(sim_d, ...) {
  UseMethod("sim_diagnostic_cli_rep")
}

#' @export
sim_diagnostic_cli_rep.sim_diagnostic <- function(sim_d, ...) {
  cli::cli_text("Static spatial interaction model")
}

#' @export
format.sim_diagnostic <- function(x, ...) {
  cli::cli_format_method({
    sim_diagnostic_cli_rep(x, ...)
  })
}

#' @export
print.sim_diagnostic <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}

#' @export
#' @param object a diagnostic object, of class `sim_diagnostic`, produced by
#'   `sim_diagnostic()`
#' @rdname sim_diagnostic
summary.sim_diagnostic <- function(object, ...) {
  object
}
