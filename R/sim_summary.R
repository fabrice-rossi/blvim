#' Summary of a spatial interaction model
#'
#' This function computes summary statistics of a spatial interaction model:
#' the size of the model, the total flow, the concentration of the incoming
#' flows on the destinations, the terminals and the main destinations, and,
#' depending on the class of the model, its parameters and the mean cost of
#' the trips (models of [static_blvim()] and [blvim()]), and its equilibrium
#' (models of [blvim()]): convergence, active destinations, potential and
#' lead over the other final configurations reached by its runs.
#'
#' The diversity is the Shannon diversity of the destination flows (see
#' [diversity()]): the effective number of destinations, between 1 (all the
#' flows go to a single destination) and the number of destinations (equal
#' incoming flows). The terminals (see [terminals()]) are given for
#' non-bipartite models only.
#'
#' For a model computed by [blvim()] from several starting points or with a
#' local search, the summary compares the selected configuration, the best
#' one, with the second best final configuration of the runs (see
#' [sim_configurations()]): the gap of the potentials per unit of production
#' and the share of the attractiveness at other destinations. A small gap
#' means that the selected model has a close competitor.
#'
#' @param object a spatial interaction model, an object of class `sim`
#' @param top the number of main destinations, by decreasing incoming flow
#'   (defaults to 5)
#' @param ... additional parameters (not used currently)
#'
#' @returns an object of class `summary_sim` and `list` with the following
#'   elements:
#'
#'   - `n_origins`, `n_destinations`: numbers of origin and destination
#'     locations;
#'   - `bipartite`: whether the model is bipartite (see [sim_is_bipartite()]);
#'   - `total_flow`: the sum of the flows;
#'   - `diversity`: the Shannon diversity of the destination flows;
#'   - `terminals`: `NULL` for a bipartite model, otherwise the numbers of
#'     terminals in the Nystuen and Dacey (`ND`) and the Rihll and Wilson
#'     (`RW`) definitions;
#'   - `main_destinations`: a data frame of the `top` destinations of largest
#'     incoming flow, by decreasing flow, with columns `destination` (name,
#'     or index when the model has no destination names), `flow` (incoming
#'     flow, see [destination_flow()]), `share` (of the total flow) and
#'     `attractiveness`.
#'
#'   For models of [static_blvim()] and [blvim()], it has also the elements
#'   `alpha` and `beta` (see [return_to_scale()] and [inverse_cost()]) and
#'   `mean_cost` (see [mean_cost()]). For models of [blvim()], it has also
#'   the elements:
#'
#'   - `converged`, `iterations` and `algorithm`: see [sim_converged()],
#'     [sim_iterations()] and [blvim()];
#'   - `n_active`: the number of active destinations (see [sim_active()]);
#'   - `potential`: the potential of the equilibrium (see [sim_potential()]);
#'   - `n_runs`, `n_configurations`: the number of runs and of distinct final
#'     configurations, `NULL` for a model computed from a single starting
#'     point;
#'   - `competitor`: `NULL` when all the runs reach the same final
#'     configuration (or for a single starting point), otherwise a one-row
#'     data frame describing the second best configuration, with the columns
#'     `gap_to_best`, `n_active`, `runs` and `moved` of
#'     [sim_configurations()].
#' @seealso [sim_configurations()], [diversity()], [terminals()],
#'   [mean_cost()], [sim_active()], [sim_stability()] for the stability of
#'   the equilibrium, [summary.sim_list()] for collections of models
#' @export
#' @examples
#' distances <- french_cities_distances[1:15, 1:15] / 1000 ## convert to km
#' production <- rep(1, 15)
#' city_names <- list(names = french_cities$name[1:15])
#' static <- static_blvim(distances, production, 1.5, 1 / 50, rep(1, 15),
#'   bipartite = FALSE, origin_data = city_names, destination_data = city_names
#' )
#' summary(static)
#' set.seed(1)
#' model <- blvim(distances, production, 1.5, 1 / 50, blvim_initialise(n = 10),
#'   bipartite = FALSE, origin_data = city_names, destination_data = city_names
#' )
#' summary(model)
summary.sim <- function(object, top = 5, ...) {
  check_count(top, positive = TRUE)
  Y <- flows(object)
  total <- sum(Y)
  incoming <- destination_flow(object)
  destinations <- destination_names(object)
  if (is.null(destinations)) {
    destinations <- seq_along(incoming)
  }
  main <- utils::head(order(incoming, decreasing = TRUE), top)
  bipartite <- sim_is_bipartite(object)
  structure(
    list(
      n_origins = nrow(Y),
      n_destinations = ncol(Y),
      bipartite = bipartite,
      total_flow = total,
      diversity = diversity(object),
      terminals = if (!bipartite) {
        c(
          ND = length(terminals(object, "ND")),
          RW = length(terminals(object, "RW"))
        )
      },
      main_destinations = data.frame(
        destination = destinations[main],
        flow = unname(incoming[main]),
        share = unname(incoming[main]) / total,
        attractiveness = unname(attractiveness(object)[main])
      )
    ),
    class = c("summary_sim", "list")
  )
}

#' @export
#' @rdname summary.sim
summary.sim_wpc <- function(object, top = 5, ...) {
  result <- NextMethod()
  result$alpha <- return_to_scale(object)
  result$beta <- inverse_cost(object)
  result$mean_cost <- mean_cost(object)
  result
}

#' @export
#' @rdname summary.sim
summary.sim_blvim <- function(object, top = 5, ...) {
  result <- NextMethod()
  result$converged <- sim_converged(object)
  result$iterations <- sim_iterations(object)
  result$algorithm <- object$algorithm
  result$n_active <- sum(sim_active(object))
  result$potential <- sim_potential(object)
  if (!is.null(object$logs)) {
    configurations <- sim_configurations(object)
    result$n_runs <- sum(configurations$runs)
    result$n_configurations <- nrow(configurations)
    if (nrow(configurations) > 1) {
      competitor <- configurations[
        2, c("gap_to_best", "n_active", "runs", "moved")
      ]
      rownames(competitor) <- NULL
      result$competitor <- competitor
    }
  }
  result
}

#' Describe the equilibrium of a BLV model in its summary
#'
#' Emits cli list items (in a `cli::cli_format_method()` context) for the
#' elements of a `summary_sim` object that are specific to the models of
#' `blvim()`.
#'
#' @param x an object of class `summary_sim` produced by `summary.sim_blvim()`
#' @returns the value of the last cli call, used for its side effect
#' @noRd
summary_sim_equilibrium_cli <- function(x) {
  cli::cli_h3("Equilibrium")
  list_id <- cli::cli_ul()
  if (x$converged) {
    cli::cli_li(
      "The {.str {x$algorithm}} algorithm converged after
{.val {x$iterations}} iteration{?s}."
    )
  } else {
    cli::cli_li(
      "{cli::symbol$warning} The {.str {x$algorithm}} algorithm did not
converge after {.val {x$iterations - 1}} iteration{?s}."
    )
  }
  cli::cli_li(
    "Active destinations: {.val {x$n_active}} out of {.val {x$n_destinations}}."
  )
  cli::cli_li("Potential: {.val {signif(x$potential, 7)}}.")
  if (!is.null(x$n_runs)) {
    if (is.null(x$competitor)) {
      cli::cli_li(
        "Best of {.val {x$n_runs}} run{?s}, all with the same final
configuration."
      )
    } else {
      competitor <- x$competitor
      gap <- signif(competitor$gap_to_best, 3)
      moved <- signif(100 * competitor$moved, 3)
      cli::cli_li(
        "Best of {.val {x$n_runs}} run{?s}, with {.val {x$n_configurations}}
distinct final configurations. The second best is {.val {gap}} below the
selected one in potential per unit of production, with
{.val {competitor$n_active}} active destination{?s} and {.val {moved}}% of the
attractiveness at other destinations (see {.fn sim_configurations})."
      )
    }
  }
  cli::cli_end(list_id)
}

#' @export
format.summary_sim <- function(x, ...) {
  main <- x$main_destinations
  main$flow <- signif(main$flow, 4)
  main$share <- signif(main$share, 3)
  main$attractiveness <- signif(main$attractiveness, 4)
  main_lines <- utils::capture.output(print(main, row.names = FALSE))
  shape <- if (x$bipartite) "bipartite" else "non-bipartite"
  c(
    cli::cli_format_method({
      cli::cli_h2("Summary of a spatial interaction model")
      list_id <- cli::cli_ul()
      cli::cli_li(
        "{.val {x$n_origins}} origin location{?s} and
{.val {x$n_destinations}} destination location{?s} ({shape} model)."
      )
      if (!is.null(x$alpha)) {
        cli::cli_li(
          "Return to scale (alpha): {.val {x$alpha}}, inverse cost scale
(beta): {.val {x$beta}}."
        )
      }
      cli::cli_li("Total flow: {.val {signif(x$total_flow, 4)}}.")
      if (!is.null(x$mean_cost)) {
        cli::cli_li("Mean cost of the trips: {.val {signif(x$mean_cost, 4)}}.")
      }
      cli::cli_li(
        "Diversity of the destination flows: {.val {signif(x$diversity, 4)}}
(effective number of destinations)."
      )
      if (!is.null(x$terminals)) {
        cli::cli_li(
          "Terminals: {.val {x$terminals[['ND']]}} (Nystuen and Dacey),
{.val {x$terminals[['RW']]}} (Rihll and Wilson)."
        )
      }
      cli::cli_end(list_id)
      if (!is.null(x$converged)) {
        summary_sim_equilibrium_cli(x)
      }
      cli::cli_h3("Main destinations")
    }),
    main_lines
  )
}

#' @export
#' @param x an object of class `summary_sim` produced by [summary.sim()]
#' @rdname summary.sim
print.summary_sim <- function(x, ...) {
  cat(format(x, ...), sep = "\n")
  invisible(x)
}
