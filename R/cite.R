#' Retrieve citation guidance for a UCDP dataset
#'
#' This function extracts the citation block displayed below a dataset on the
#' official UCDP download page. Always report the dataset version in your own
#' work and consult the downloaded codebook for dataset-specific guidance.
#'
#' @param dataset Dataset name or alias.
#' @param version Optional dataset version used in the caller's analysis. This
#'   annotates the returned guidance; the guidance itself is read from the
#'   current UCDP download page and may not be release-specific.
#' @param quiet Suppress status messages?
#' @return A character vector containing the citation guidance.
#' @export
#' @examples
#' \dontrun{
#' # Citation guidance is read from the live UCDP download page.
#' ucdp_cite("ged")
#' }
ucdp_cite <- function(dataset, quiet = FALSE, version = NULL) {
  if (!is.null(version) && (length(version) != 1L || is.na(version) ||
                            !nzchar(as.character(version)))) {
    cli::cli_abort("{.arg version} must be one non-empty version identifier or NULL.")
  }
  if (!quiet) cli::cli_inform("Reading citation guidance from UCDP...")
  response <- tryCatch(
    ucdp_request(.ucdp_base) |> httr2::req_perform(),
    error = function(e) cli::cli_abort(
      c(
        "Could not retrieve UCDP citation guidance.",
        "i" = conditionMessage(e)
      ),
      parent = e
    )
  )
  page <- httr2::resp_body_html(response)
  citation <- extract_ucdp_citation(page, dataset)
  if (!is.null(version)) {
    citation <- c(paste0("Dataset version used: ", as.character(version)), citation)
  }
  citation
}

extract_ucdp_citation <- function(page, dataset) {
  headings <- rvest::html_elements(page, "h2, h3")
  query <- resolve_alias(dataset)
  heading_text <- vapply(headings, node_text, character(1))
  hit <- headings[grepl(query, heading_text, ignore.case = TRUE)]
  if (!length(hit)) cli::cli_abort("No dataset matching {.val {dataset}} was found.")
  if (length(hit) > 1L) cli::cli_abort("More than one dataset matches {.val {dataset}}; use a more specific name.")
  # Work in document order rather than assuming that a dataset heading and its
  # content are direct siblings. The UCDP page may wrap entries in containers.
  nodes <- rvest::html_elements(page, "h2, h3, p, li")
  paths <- vapply(nodes, xml2::xml_path, character(1))
  hit_index <- match(xml2::xml_path(hit[[1L]]), paths)
  after <- if (hit_index < length(nodes)) {
    seq.int(hit_index + 1L, length(nodes))
  } else {
    integer()
  }
  next_heading <- after[xml2::xml_name(nodes[after]) %in% c("h2", "h3")][1L]
  end <- if (is.na(next_heading)) length(nodes) else next_heading - 1L
  nodes <- if (hit_index < end) nodes[seq.int(hit_index + 1L, end)] else nodes[0]
  txt <- vapply(nodes, node_text, character(1))
  start <- which(grepl("^Please cite\\b", txt, ignore.case = TRUE))[1L]
  guidance <- if (is.na(start)) character() else {
    citation_block(nodes, txt, start)
  }
  if (!length(guidance)) {
    cli::cli_abort(c(
      "Citation guidance could not be extracted for this dataset.",
      "i" = "The UCDP download-page structure or citation wording may have changed.",
      "i" = "Consult the official dataset codebook or UCDP download page: {.url {(.ucdp_base)}}"
    ))
  }
  unique(guidance)
}

citation_block <- function(nodes, txt, start) {
  marker <- grepl("^Please cite[[:space:][:punct:]]*$", txt[[start]],
                  ignore.case = TRUE)
  after <- which(seq_along(txt) > start & nzchar(txt))
  content <- integer()
  if (length(after)) {
    first <- nodes[[after[[1L]]]]
    list_node <- xml2::xml_find_first(first, "ancestor::ul[1] | ancestor::ol[1]")
    if (!inherits(list_node, "xml_missing")) {
      prefix <- paste0(xml2::xml_path(list_node), "/")
      content <- after[startsWith(vapply(nodes[after], xml2::xml_path,
                                         character(1)), prefix)]
    } else {
      # For flat paragraphs, accept consecutive reference-like text only.
      # Do not let a footer or an unrelated following paragraph count as guidance.
      reference_like <- grepl(
        "\\b(18|19|20)[0-9]{2}\\b|doi[.:/]|^[(]?[0-9]+[.)]|^Dataset version\\b",
        txt[after], ignore.case = TRUE
      ) & !grepl("^(Contact|Download|Updated|Last updated|See also)\\b",
                 txt[after], ignore.case = TRUE)
      boundary <- which(!reference_like)
      content <- if (length(boundary)) after[seq_len(boundary[[1L]] - 1L)] else after
    }
    in_footer <- vapply(nodes[content], function(node) {
      !inherits(xml2::xml_find_first(node, "ancestor::footer | ancestor::nav"),
                "xml_missing")
    }, logical(1))
    content <- content[!in_footer]
  }
  if (marker && !length(content)) return(character())
  txt[c(start, content)]
}

#' Check whether a downloaded UCDP file has a newer catalog version
#'
#' @param version The version used in an analysis.
#' @param dataset Dataset name or alias.
#' @param variant Optional regular expression used to select a dataset variant.
#' @param format Optional file format used to identify the relevant release
#'   series.
#' @param catalog Optional current catalog.
#' @return A one-row tibble with the supplied and current versions and a
#'   logical `update_available` value. Dotted numeric identifiers are compared
#'   component by component. An exact match to the selected current release
#'   is not an update; an indeterminate comparison returns `NA`.
#'   If multiple dataset or variant series match and their versions differ,
#'   refine the selection before comparing.
#' @export
#' @examples
#' catalog <- tibble::tibble(
#'   dataset = "UCDP Georeferenced Event Dataset (GED)", version = "25.1",
#'   variant = NA_character_, section = "Disaggregated Event Datasets",
#'   format = "csv", url = "https://example.org/ged.csv",
#'   file_name = "ged.csv", source = "current"
#' )
#' ucdp_update_available("ged", version = "24.1", catalog = catalog)
ucdp_update_available <- function(dataset, version, variant = NULL,
                                  format = NULL, catalog = NULL) {
  if (length(version) != 1L || is.na(version) || !nzchar(as.character(version))) {
    cli::cli_abort("{.arg version} must be one non-empty version identifier.")
  }
  if (is.null(catalog)) catalog <- ucdp_catalog(quiet = TRUE)
  x <- ucdp_search(resolve_alias(dataset), catalog)
  if (!is.null(variant)) {
    x <- x[grepl(
      variant, ifelse(is.na(x$variant), "", x$variant),
      ignore.case = TRUE
    ), , drop = FALSE]
  }
  if (!is.null(format)) {
    if (!is.character(format) || !length(format) || anyNA(format) ||
        any(!nzchar(format))) {
      cli::cli_abort("{.arg format} must contain one or more non-empty format names.")
    }
    x <- x[x$format %in% tolower(format), , drop = FALSE]
  }
  if ("source" %in% names(x) && any(x$source == "current", na.rm = TRUE)) {
    x <- x[!is.na(x$source) & x$source == "current", , drop = FALSE]
  }
  versions <- unique(stats::na.omit(normalize_version_id(x$version)))
  installed <- normalize_version_id(version)
  if (!nzchar(installed)) {
    cli::cli_abort("{.arg version} must be one non-empty version identifier.")
  }
  versions <- versions[nzchar(versions)]
  if (!length(versions)) cli::cli_abort("No version information was found for {.val {dataset}}.")
  series <- unique(data.frame(
    dataset = tolower(trimws(x$dataset)),
    variant = ifelse(is.na(x$variant), "", tolower(trimws(x$variant)))
  ))
  if (nrow(series) > 1L && length(versions) > 1L) {
    cli::cli_abort(c(
      "Multiple UCDP dataset series match and have different versions.",
      "i" = "Refine {.arg dataset}, {.arg variant}, or {.arg format}."
    ))
  }
  current <- if (length(versions) == 1L) {
    versions[[1L]]
  } else if (all(is_dotted_ucdp_version(versions))) {
    versions[[order_ucdp_versions(versions)[[1L]]]]
  } else {
    NA_character_
  }
  update <- if (!is.na(current) && identical(current, installed)) {
    FALSE
  } else if (all(is_dotted_ucdp_version(c(current, installed)))) {
    numeric_version(current) > numeric_version(installed)
  } else {
    NA
  }
  tibble::tibble(dataset = dataset, installed_version = as.character(version),
                 current_version = current,
                 update_available = update)
}

