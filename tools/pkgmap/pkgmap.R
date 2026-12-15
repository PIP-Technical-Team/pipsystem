# pkgmap: a map of every top-level R function in the PIP packages and of
# which function calls which, inside each package and across packages.
# Every row comes from R's own parser, run on the files of one git commit
# per source. Nothing is checked out and no temporary file is written: each
# file is read with `git show <sha>:<path>`.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/pkgmap/pkgmap.R build
#   Rscript --no-init-file tools/pkgmap/pkgmap.R fun <name> [--source=id]
#   Rscript --no-init-file tools/pkgmap/pkgmap.R callers <name> [--depth=N]
#   Rscript --no-init-file tools/pkgmap/pkgmap.R callees <name> [--depth=N]
#   Rscript --no-init-file tools/pkgmap/pkgmap.R check
#
# <name> may be written package::name. Queries read the non-variant
# sources; --source=<variant id> swaps a variant in for its parent.

suppressPackageStartupMessages(library(data.table))

SOURCES_FILE <- "tools/pkgmap/sources.csv"
OUTPUT_DIR <- "notes/pkgmap"
CALL_TOKENS <- c("SYMBOL_FUNCTION_CALL", "SPECIAL")
NAMESPACE_TOKENS <- c("NS_GET", "NS_GET_INT")
MEMBER_TOKENS <- c("'$'", "'@'")
# Attached by default, in search-path order; base is looked up first.
DEFAULT_PACKAGES <- c(
  "stats", "graphics", "grDevices", "utils", "datasets", "methods"
)


# ---- Reading one commit ----------------------------------------------------

run_git <- function(repo_path, ...) {
  git_arguments <- c(
    "-C", shQuote(path.expand(repo_path)), "--no-optional-locks", ...
  )
  output <- suppressWarnings(
    system2("git", git_arguments, stdout = TRUE, stderr = FALSE)
  )
  exit_status <- attr(output, "status")
  if (!is.null(exit_status) && exit_status != 0L) {
    stop("git failed: git ", paste(git_arguments, collapse = " "),
         call. = FALSE)
  }
  return(output)
}

# "main-library" means the RemoteSha the release library was installed from.
resolve_sha <- function(package, repo_path, ref) {
  if (identical(ref, "main-library")) {
    source("tools/release-run/main-library.R", local = TRUE)
    description <- file.path(main_library, package, "DESCRIPTION")
    ref <- read.dcf(description, fields = "RemoteSha")[1L, 1L]
  }
  sha <- run_git(
    repo_path, "rev-parse", "--verify", shQuote(paste0(ref, "^{commit}"))
  )
  return(sha)
}

# Only a HEAD source maps the checkout's own commit, so only there do
# uncommitted files under R/ matter.
has_uncommitted_r <- function(repo_path, ref) {
  if (!identical(ref, "HEAD")) {
    return(NA)
  }
  changes <- run_git(
    repo_path, "status", "--porcelain", "--untracked-files=all", "--", "R"
  )
  return(length(changes) > 0L)
}

as_names <- function(argument) {
  if (is.call(argument)) {
    return(unlist(lapply(as.list(argument)[-1L], as.character)))
  }
  return(as.character(argument))
}

# One row per NAMESPACE directive value we use.
read_namespace <- function(lines) {
  rows <- lapply(parse(text = lines, keep.source = FALSE), function(entry) {
    if (!is.call(entry)) {
      return(NULL)
    }
    arguments <- as.list(entry)[-1L]
    labels <- names(arguments)
    if (is.null(labels)) {
      labels <- rep("", length(arguments))
    }
    values <- unlist(lapply(arguments[labels == ""], as_names))
    verb <- as.character(entry[[1L]])
    if (verb == "export") {
      return(data.table(directive = "export", package = "", name = values))
    }
    if (verb == "exportPattern") {
      return(data.table(directive = "pattern", package = "", name = values))
    }
    if (verb == "S3method") {
      method <- if (length(values) >= 3L) {
        values[3L]
      } else {
        paste(values[1L], values[2L], sep = ".")
      }
      return(data.table(directive = "s3", package = "", name = method))
    }
    if (verb == "importFrom") {
      return(data.table(
        directive = "importFrom", package = values[1L], name = values[-1L]
      ))
    }
    if (verb == "import") {
      excluded <- if ("except" %in% labels) as_names(arguments$except)
      return(rbind(
        data.table(directive = "import", package = values, name = ""),
        data.table(directive = "except", package = values[1L],
                   name = as.character(excluded))
      ))
    }
    return(NULL)
  })
  return(rbindlist(rows))
}

roxygen_title <- function(line_start, lines) {
  block_start <- line_start
  while (block_start > 1L && grepl("^\\s*#'", lines[block_start - 1L])) {
    block_start <- block_start - 1L
  }
  if (block_start == line_start) {
    return("")
  }
  block <- trimws(sub("^\\s*#'", "", lines[block_start:(line_start - 1L)]))
  block <- block[nzchar(block)]
  first_line <- sub("^@title\\s+", "", c(block, "")[1L])
  return(if (startsWith(first_line, "@")) "" else first_line)
}

is_function_definition <- function(expression) {
  is.call(expression) && length(expression) == 3L &&
    (identical(expression[[1L]], quote(`<-`)) ||
       identical(expression[[1L]], quote(`=`))) &&
    (is.symbol(expression[[2L]]) || is.character(expression[[2L]])) &&
    is.call(expression[[3L]]) &&
    identical(expression[[3L]][[1L]], quote(`function`))
}

strip_quotes <- function(text) gsub("^[`'\"]|[`'\"]$", "", text)

# Functions, tokens and local names of one file. NULL if it does not parse.
parse_file <- function(lines, file) {
  expressions <- tryCatch(
    parse(text = lines, keep.source = TRUE),
    error = function(e) NULL
  )
  if (is.null(expressions)) {
    return(NULL)
  }
  if (length(expressions) == 0L) {
    return(list())
  }
  parse_data <- as.data.table(utils::getParseData(expressions))

  # Climb from every node to its top-level expression (parent 0). Comments
  # outside any expression have a negative parent and get no top.
  parent_of <- integer(max(parse_data$id))
  parent_of[parse_data$id] <- parse_data$parent
  top <- parse_data$id
  up <- parse_data$parent
  while (any(up > 0L)) {
    climbing <- up > 0L
    top[climbing] <- up[climbing]
    up[climbing] <- parent_of[top[climbing]]
  }
  parse_data[, top_id := fifelse(up < 0L, NA_integer_, top)]

  top_nodes <- parse_data[parent == 0L & !terminal][order(line1, col1)]
  stopifnot(nrow(top_nodes) == length(expressions))
  is_definition <- vapply(expressions, is_function_definition, NA)
  definitions <- expressions[is_definition]
  functions <- data.table(
    file = file,
    top_id = top_nodes$id[is_definition],
    name = vapply(definitions, function(e) as.character(e[[2L]]), ""),
    line_start = top_nodes$line1[is_definition],
    line_end = top_nodes$line2[is_definition],
    args = vapply(definitions, function(e) {
      paste(names(e[[3L]][[2L]]), collapse = ";")
    }, ""),
    title = vapply(top_nodes$line1[is_definition], roxygen_title, "",
                   lines = lines),
    # Arguments and body without comments or layout, to compare variants.
    definition = vapply(definitions, function(e) {
      paste(deparse(e[[3L]]), collapse = "\n")
    }, "")
  )

  inside <- parse_data[top_id %in% functions$top_id]
  tokens <- inside[terminal == TRUE & token != "COMMENT"]
  setorder(tokens, line1, col1)
  tokens[, `:=`(
    file = file,
    name = strip_quotes(text),
    prev1_token = shift(token),
    prev2_text = shift(text, 2L),
    is_definition_name = seq_len(.N) == 1L
  ), by = top_id]

  # Local names: formals, and symbols assigned with <-, <<-, = or ->
  # anywhere in the function except the top-level assignment itself.
  operators <- tokens[
    (token %chin% c("EQ_ASSIGN", "RIGHT_ASSIGN") |
       (token == "LEFT_ASSIGN" & text != ":=")) & parent != top_id,
    .(parent, rightward = token == "RIGHT_ASSIGN")
  ]
  sides <- inside[parent %in% operators$parent][order(parent, line1, col1)]
  sides <- sides[operators, on = "parent", nomatch = NULL]
  # isTRUE: data.table also evaluates j once on an empty table.
  targets <- sides[, .(id = id[if (isTRUE(rightward[1L])) .N else 1L]),
                   by = parent]
  assigned <- inside[parent %in% targets$id]
  assigned[, children := .N, by = parent]
  locals <- unique(rbind(
    tokens[token == "SYMBOL_FORMALS", .(top_id, name)],
    assigned[children == 1L & token == "SYMBOL",
             .(top_id, name = strip_quotes(text))]
  ))
  locals[, `:=`(file = file, is_local = TRUE)]
  return(list(functions = functions, tokens = tokens, locals = locals))
}

read_source <- function(source_row) {
  repo_path <- source_row$repo_path
  sha <- resolve_sha(source_row$package, repo_path, source_row$ref)
  # parse() rejects the \r of Windows line ends and a leading byte-order
  # mark; removing them keeps every line number.
  show_file <- function(path) {
    lines <- run_git(repo_path, "show", shQuote(paste0(sha, ":", path)))
    lines <- sub("\r$", "", lines)
    lines[1L] <- sub("^\ufeff", "", lines[1L])
    return(lines)
  }
  r_files <- run_git(repo_path, "ls-tree", "-r", "--name-only", sha, "--",
                     "R")
  r_files <- sort(r_files[grepl("\\.[Rr]$", r_files)], method = "radix")
  parsed <- lapply(r_files, function(path) parse_file(show_file(path), path))
  pick <- function(part) rbindlist(lapply(parsed, `[[`, part))
  return(list(
    sha = sha,
    r_files = r_files,
    failed = sprintf("%s:%s", source_row$source_id,
                     r_files[vapply(parsed, is.null, NA)]),
    namespace = read_namespace(show_file("NAMESPACE")),
    functions = pick("functions"),
    tokens = pick("tokens"),
    locals = pick("locals"),
    uncommitted = has_uncommitted_r(repo_path, source_row$ref)
  ))
}


# ---- Resolving names -------------------------------------------------------

EXPORT_CACHE <- new.env()

installed_exports <- function(package) {
  if (is.null(EXPORT_CACHE[[package]])) {
    EXPORT_CACHE[[package]] <- if (package == "base") {
      ls(baseenv(), all.names = TRUE)
    } else {
      tryCatch(getNamespaceExports(package), error = function(e) character())
    }
  }
  return(EXPORT_CACHE[[package]])
}

# The package each bare name resolves to, in R's lookup order: own
# functions, importFrom, import of a mapped package, import of any other
# installed package, base, then the default attached packages.
build_resolver <- function(own_package, own_names, namespace, mapped_exports) {
  imported <- namespace[directive == "import", package]
  other <- setdiff(imported, mapped_exports$package)
  fallback <- c(other, "base", DEFAULT_PACKAGES)
  candidates <- rbind(
    data.table(name = own_names, target = own_package, rank = 1L),
    namespace[directive == "importFrom", .(name, target = package, rank = 2L)],
    mapped_exports[package %chin% imported,
                   .(name, target = package, rank = 3L)],
    # data.table's .() is syntax inside [ ], not an exported function.
    data.table(name = ".", target = "data.table", rank = 3L)[
      "data.table" %chin% namespace$package
    ],
    rbindlist(lapply(seq_along(fallback), function(position) {
      data.table(name = installed_exports(fallback[position]),
                 target = fallback[position], rank = 3L + position)
    }))
  )
  excluded <- namespace[directive == "except", .(target = package, name)]
  candidates <- candidates[!excluded, on = c("target", "name")]
  setorder(candidates, name, rank)
  return(unique(candidates, by = "name"))
}

# Edges, other-package use and unresolved calls of one source.
classify_source <- function(this_source, this_package, mapped, read,
                            mapped_exports) {
  resolver <- build_resolver(
    this_package, read$functions$name, read$namespace, mapped_exports
  )
  tokens <- copy(read$tokens)
  tokens[, explicit := fifelse(prev1_token %chin% NAMESPACE_TOKENS,
                               prev2_text, NA_character_)]
  tokens[, is_local := FALSE]
  tokens[read$locals, on = c("file", "top_id", "name"), is_local := TRUE]
  tokens[, target := fifelse(
    !is.na(explicit), explicit, resolver$target[match(name, resolver$name)]
  )]
  usable <- tokens[!prev1_token %chin% MEMBER_TOKENS &
                     (!is.na(explicit) | !is_local)]

  calls <- usable[token %chin% CALL_TOKENS]
  string_argument <- usable[token == "STR_CONST" & prev1_token == "'('"]
  refs <- rbind(
    usable[token == "SYMBOL" & !is_definition_name],
    string_argument[prev2_text == "do.call"]
  )
  options_read <- string_argument[prev2_text == "getOption"]

  edges <- rbind(
    calls[target %chin% mapped, .(file, top_id, target, name, kind = "call",
                                  line = line1)],
    refs[target %chin% mapped, .(file, top_id, target, name, kind = "ref",
                                 line = line1)],
    options_read[, .(file, top_id, target = "option", name, kind = "option",
                     line = line1)]
  )
  other_use <- rbind(
    calls[!is.na(target) & !target %chin% mapped, .(file, top_id, target)],
    refs[!is.na(explicit) & !target %chin% mapped, .(file, top_id, target)]
  )
  other_use <- other_use[, .(
    uses_other = paste(sort(unique(target), method = "radix"), collapse = ";")
  ), by = .(file, top_id)]

  edges <- edges[read$functions, on = c("file", "top_id"), nomatch = NULL,
                 .(from_source = this_source, from_fun = i.name,
                   to_package = target, to_fun = name, kind, file, line)]
  return(list(
    edges = unique(edges),
    other_use = other_use,
    unresolved = calls[is.na(target), name]
  ))
}


# ---- Writing the map -------------------------------------------------------

write_text <- function(lines, path) {
  connection <- file(path, open = "wb")
  on.exit(close(connection))
  writeLines(enc2utf8(lines), connection, useBytes = TRUE)
}

md_table <- function(table) {
  cells <- lapply(table, function(column) {
    gsub("|", "\\|", as.character(column), fixed = TRUE)
  })
  return(c(
    paste0("| ", paste(names(table), collapse = " | "), " |"),
    paste0("|", paste(rep("---", length(table)), collapse = "|"), "|"),
    if (nrow(table)) paste0("| ", do.call(paste, c(cells, sep = " | ")), " |")
  ))
}

where_list <- function(file, line) {
  paste(unique(paste0(file, ":", line)), collapse = ", ")
}

source_page <- function(lock_row, functions, view_edges) {
  this_source <- lock_row$source_id
  this_package <- lock_row$package
  links <- unique(view_edges[kind != "option",
                             .(from_source, from_fun, to_package, to_fun)])
  own <- functions[source_id == this_source]
  own[links[, .N, by = .(to_package, to_fun)],
      on = c(package = "to_package", name = "to_fun"), callers := i.N]
  own[links[, .N, by = .(from_source, from_fun)],
      on = c(source_id = "from_source", name = "from_fun"), callees := i.N]
  own[is.na(callers), callers := 0L]
  own[is.na(callees), callees := 0L]
  mark <- c(yes = "x", s3 = "s3", no = "")

  page <- c(
    paste("#", this_source),
    "",
    sprintf(paste("Package `%s` at commit `%s` (ref `%s`). %s R files,",
                  "%s functions, %s exported. Callers and callees count",
                  "distinct functions in mapped packages. Generated by",
                  "`tools/pkgmap/pkgmap.R build`; do not edit."),
            this_package, lock_row$sha, lock_row$ref, lock_row$r_files,
            lock_row$functions, lock_row$exported)
  )
  for (this_file in sort(unique(own$file), method = "radix")) {
    rows <- own[file == this_file,
                .(line = line_start, `function` = paste0("`", name, "`"),
                  exp = mark[exported], callers, callees, title)]
    page <- c(page, "", paste("##", this_file), "", md_table(rows))
  }
  called_inside <- links[from_source == this_source &
                           to_package == this_package, to_fun]
  entry <- own[exported == "yes" & !name %chin% called_inside, name]
  page <- c(page, "", "## Entry points", "",
            "Exported and never called or referenced inside the package:",
            "", paste0("`", unique(entry), "`", collapse = ", "))

  out <- view_edges[from_source == this_source &
                      to_package != this_package & kind != "option",
                    .(where = where_list(file, line)),
                    by = .(from = from_fun,
                           to = paste(to_package, to_fun, sep = "::"), kind)]
  inward <- view_edges[to_package == this_package &
                         from_source != this_source & kind != "option",
                       .(where = where_list(file, line)),
                       by = .(from = paste(from_source, from_fun, sep = "::"),
                              to = to_fun, kind)]
  page <- c(page, "", "## Calls out to other mapped packages", "",
            md_table(out), "", "## Calls in from other mapped packages", "",
            md_table(inward))
  return(page)
}

# `branch_files`: R files the variant changed since it forked from its
# parent at `fork_point`. Other differences come from the parent's own
# later commits.
variant_page <- function(variant_row, parent_row, functions, edges,
                         fork_point, branch_files) {
  variant_functions <- functions[source_id == variant_row$source_id]
  parent_functions <- unique(functions[source_id == parent_row$source_id],
                             by = "name")
  variant_functions[parent_functions, on = "name",
                    parent_definition := i.definition]
  variant_functions[, status := fifelse(
    is.na(parent_definition), "new",
    fifelse(parent_definition != definition, "changed", "same")
  )]
  shown <- variant_functions[status != "same"]
  shown[, on_branch := file %chin% branch_files]
  callees <- edges[from_source == variant_row$source_id & kind != "option",
                   .(lines = paste(unique(line), collapse = ", ")),
                   by = .(from_fun, to = paste(to_package, to_fun, sep = "::"))]
  removed <- setdiff(parent_functions$name, variant_functions$name)
  page <- c(
    sprintf("# %s (variant of %s)", variant_row$source_id,
            parent_row$source_id),
    "",
    sprintf(paste("Package `%s` at commit `%s` (ref `%s`). Only functions",
                  "new or changed against `%s` at `%s` are listed. Changed",
                  "means the deparsed function (arguments and body, without",
                  "comments or layout) differs. The variant forked from",
                  "`%s` at `%s`. Generated by `tools/pkgmap/pkgmap.R",
                  "build`; do not edit."),
            variant_row$package, variant_row$sha, variant_row$ref,
            parent_row$source_id, parent_row$sha, parent_row$source_id,
            fork_point),
    "",
    sprintf("New: %d. Changed: %d. Unchanged: %d. In %s only: %d.",
            sum(shown$status == "new"), sum(shown$status == "changed"),
            sum(variant_functions$status == "same"), parent_row$source_id,
            length(removed))
  )
  headings <- c(
    "TRUE" = "Files the variant branch changed since it forked",
    "FALSE" = paste("Files the variant branch did not change (they differ",
                    "because", parent_row$source_id, "moved on)")
  )
  for (group in c(TRUE, FALSE)) {
    page <- c(page, "", paste("##", headings[[as.character(group)]]))
    part <- shown[on_branch == group]
    for (this_file in sort(unique(part$file), method = "radix")) {
      page <- c(page, "", paste("###", this_file), "")
      for (row in split(part[file == this_file], by = "line_start")) {
        called <- callees[from_fun == row$name,
                          paste0("`", to, "` (", lines, ")")]
        page <- c(
          page,
          sprintf("- **%s** `%s` line %d%s. %s", row$status, row$name,
                  row$line_start,
                  if (row$exported == "yes") ", exported" else "", row$title),
          paste0("  - calls: ", if (length(called)) {
            paste(called, collapse = "; ")
          } else {
            "none in mapped packages"
          })
        )
      }
    }
  }
  page <- c(page, "", sprintf("## In %s only", parent_row$source_id), "",
            paste0("`", removed, "`", collapse = ", "))
  return(page)
}

index_page <- function(sources, lock, view_edges, unresolved) {
  lock_view <- lock[sources, on = "source_id"][, .(
    source = source_id, package, ref, sha, r_files, functions, exported,
    unresolved = unresolved[source_id], variant_of
  )]
  packages <- sort(unique(lock$package), method = "radix")
  call_edges <- view_edges[kind == "call"]
  call_edges[lock, on = c(from_source = "source_id"), from_package := i.package]
  matrix_rows <- dcast(
    call_edges[, .N, by = .(from = from_package, to = factor(to_package,
                                                             packages))],
    from ~ to, value.var = "N", fill = 0L, drop = FALSE
  )
  return(c(
    "# pkgmap: functions and calls of the PIP packages",
    "",
    paste("A map of every top-level R function in the packages below and of",
          "which function calls which. Built by `tools/pkgmap/pkgmap.R",
          "build` from the git objects of one commit per source, with R's",
          "parser; no text is written by a model. Files: `functions.csv`,",
          "`edges.csv` (kinds call, ref, option), `sources.lock.csv`, and",
          "one page per source (`<source>.md`). Do not edit; rebuild."),
    "",
    "## Sources",
    "",
    md_table(lock_view),
    "",
    paste("`main-library` = RemoteSha of the package in the main release",
          "library. HEAD sources map the committed version only.",
          "`unresolved` = calls whose package could not be found (local",
          "helpers kept in lists, Depends packages, packages not installed)."),
    "",
    "## Call edges between packages (rows call columns; pipdata, not -tm)",
    "",
    md_table(matrix_rows),
    "",
    "## How to query",
    "",
    "From the pipsystem root, `Rscript --no-init-file tools/pkgmap/pkgmap.R`",
    "followed by:",
    "",
    "- `fun save_pip_data`: definition, args, title, callers, callees.",
    "- `callers pipdata::save_pip_data --depth=3`: tree of callers.",
    "- `callees pd_process_data`: tree of callees (depth 2 by default).",
    "- `fun generate_arrow_dataset --source=pipdata-tm`: use the variant.",
    "- `check`: OK or STALE per source against today's pins and refs.",
    "- `build`: regenerate every file here.",
    "",
    "## Blind spots",
    "",
    "- Computed calls: `do.call(f_name, ...)`, `match.fun()`, `get()`.",
    "- S3 and R6 dispatch: `print(x)` does not reach `print.foo`;",
    "  `obj$method()` is skipped.",
    "- Functions stored in lists or built by other calls (`f <- memoise(g)`,",
    "  `R6Class()`), and code outside top-level functions.",
    "- targets plans, replacement functions (`f(x) <- v`), Depends packages.",
    "- A `ref` edge can be wrong when a variable has a function's name.",
    paste("- `uses_other` and `unresolved` depend on the versions of other",
          "packages installed in the release libraries, not on the SHAs."),
    "- The matrix counts call sites (edge rows), not distinct functions."
  ))
}

read_sources <- function(path) {
  sources <- fread(path, colClasses = "character", na.strings = NULL)
  setorder(sources, source_id)
  return(sources)
}

build_map <- function(sources, output_dir) {
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  sources <- setorder(copy(sources), source_id)
  mapped <- unique(sources$package)
  read_all <- lapply(split(sources, by = "source_id"), read_source)

  functions <- rbindlist(lapply(names(read_all), function(id) {
    read <- read_all[[id]]
    export_names <- read$namespace[directive == "export", name]
    patterns <- read$namespace[directive == "pattern", name]
    s3 <- read$namespace[directive == "s3", name]
    read$functions[, `:=`(source_id = id,
                          package = sources[source_id == id, package])]
    read$functions[, exported := fifelse(
      name %chin% export_names |
        Reduce(`|`, lapply(patterns, grepl, x = name), FALSE),
      "yes", fifelse(name %chin% s3, "s3", "no")
    )]
  }))
  # Exports of non-variant sources, for import(<mapped package>).
  mapped_exports <- rbindlist(lapply(
    sources[!nzchar(variant_of), source_id],
    function(id) {
      read <- read_all[[id]]
      data.table(
        package = sources[source_id == id, package],
        name = unique(c(read$namespace[directive == "export", name],
                        functions[source_id == id & exported == "yes", name]))
      )
    }
  ))
  classified <- lapply(names(read_all), function(id) {
    classify_source(id, sources[source_id == id, package], mapped,
                    read_all[[id]], mapped_exports)
  })
  names(classified) <- names(read_all)

  edges <- rbindlist(lapply(classified, `[[`, "edges"))
  setorder(edges, from_source, from_fun, to_package, to_fun, kind, file, line)
  other_use <- rbindlist(lapply(names(classified), function(id) {
    classified[[id]]$other_use[, source_id := id]
  }))
  functions[other_use, on = c("source_id", "file", "top_id"),
            uses_other := i.uses_other]
  functions[is.na(uses_other), uses_other := ""]
  setorder(functions, source_id, file, line_start, name)
  unresolved <- vapply(classified, function(x) length(x$unresolved), 0L)

  counts <- functions[, .(functions = .N, exported = sum(exported == "yes")),
                      by = source_id]
  position <- match(sources$source_id, counts$source_id)
  lock <- sources[, .(
    source_id, package, repo_path, ref,
    sha = vapply(read_all[source_id], `[[`, "", "sha"),
    r_files = lengths(lapply(read_all[source_id], `[[`, "r_files")),
    functions = counts$functions[position],
    exported = counts$exported[position],
    uncommitted_R_changes = vapply(read_all[source_id], `[[`, NA,
                                   "uncommitted")
  )]

  fwrite(functions[, .(source_id, package, name, file, line_start, line_end,
                       exported, args, title, uses_other)],
         file.path(output_dir, "functions.csv"), eol = "\n")
  fwrite(edges, file.path(output_dir, "edges.csv"), eol = "\n")
  fwrite(lock, file.path(output_dir, "sources.lock.csv"), eol = "\n",
         na = "NA")

  view_edges <- edges[from_source %chin% sources[!nzchar(variant_of),
                                                  source_id]]
  for (id in lock$source_id) {
    parent_id <- sources[source_id == id, variant_of]
    if (!nzchar(parent_id)) {
      page <- source_page(lock[source_id == id], functions, view_edges)
    } else {
      variant_row <- lock[source_id == id]
      parent_row <- lock[source_id == parent_id]
      fork_point <- run_git(variant_row$repo_path, "merge-base",
                            parent_row$sha, variant_row$sha)
      branch_files <- run_git(variant_row$repo_path, "diff", "--name-only",
                              fork_point, variant_row$sha, "--", "R")
      page <- variant_page(variant_row, parent_row, functions, edges,
                           fork_point, branch_files)
    }
    write_text(page, file.path(output_dir, paste0(id, ".md")))
  }
  write_text(index_page(sources, lock, view_edges, unresolved),
             file.path(output_dir, "INDEX.md"))

  failed <- unlist(lapply(read_all, `[[`, "failed"))
  cat(sprintf("%-11s %s %4d functions %5d edges %5d unresolved calls\n",
              lock$source_id, lock$sha, lock$functions,
              edges[, .N, keyby = from_source][lock$source_id, N,
                                               on = "from_source"],
              unresolved[lock$source_id]), sep = "")
  cat("Unresolved calls in total:", sum(unresolved), "\n")
  top_unresolved <- sort(table(unlist(lapply(classified, `[[`, "unresolved"))),
                         decreasing = TRUE)
  cat("Most frequent:", paste0(names(top_unresolved), " (", top_unresolved,
                               ")")[seq_len(min(15L, length(top_unresolved)))],
      "\n")
  if (length(failed)) {
    cat("Files that did not parse:", failed, "\n")
  }
  return(invisible(list(functions = functions, edges = edges, lock = lock,
                        unresolved = unresolved)))
}


# ---- Queries ---------------------------------------------------------------

load_map <- function(source_choice) {
  sources <- read_sources(SOURCES_FILE)
  read_csv <- function(name) {
    fread(file.path(OUTPUT_DIR, name), colClasses = "character",
          na.strings = NULL)
  }
  lock <- read_csv("sources.lock.csv")
  active <- sources[!nzchar(variant_of)]
  variant <- sources[source_id == source_choice & nzchar(variant_of)]
  if (nrow(variant)) {
    active <- rbind(active[source_id != variant$variant_of], variant)
  }
  edges <- read_csv("edges.csv")[from_source %chin% active$source_id]
  edges[active, on = c(from_source = "source_id"), from_package := i.package]
  edges[active, on = c(to_package = "package"), to_source := i.source_id]
  functions <- read_csv("functions.csv")[source_id %chin% active$source_id]
  return(list(lock = lock, functions = functions, edges = edges))
}

split_name <- function(query) {
  parts <- strsplit(query, ":::?")[[1L]]
  if (length(parts) == 2L) {
    return(list(package = parts[1L], name = parts[2L]))
  }
  return(list(package = NA_character_, name = query))
}

print_with_header <- function(lines, used_sources, lock) {
  used <- lock[source_id %chin% used_sources]
  cat(sprintf("# %s %s\n", used$source_id, used$sha), sep = "")
  cat(lines, sep = "\n")
  cat("\n")
}

query_fun <- function(query, source_choice) {
  map <- load_map(source_choice)
  wanted <- split_name(query)
  found <- map$functions[name == wanted$name &
                           (is.na(wanted$package) | package == wanted$package)]
  if (!is.na(source_choice)) {
    found <- found[source_id == source_choice]
  }
  if (!nrow(found)) {
    stop("No function ", query, " in the sources read.", call. = FALSE)
  }
  lines <- character()
  used <- found$source_id
  for (row in split(found, by = c("source_id", "file", "line_start"))) {
    callers <- map$edges[to_package == row$package & to_fun == row$name &
                           kind != "option"]
    callees <- map$edges[from_source == row$source_id & from_fun == row$name]
    used <- c(used, callers$from_source)
    lines <- c(
      lines,
      sprintf("%s::%s  %s:%s-%s  exported: %s", row$package, row$name,
              row$file, row$line_start, row$line_end, row$exported),
      paste("  args:", row$args),
      paste("  title:", row$title),
      paste("  uses other packages:", row$uses_other),
      sprintf("  callers (%d):", nrow(callers)),
      callers[, sprintf("    %s::%s  %s:%s  %s", from_package, from_fun,
                        file, line, kind)],
      sprintf("  callees (%d):", nrow(callees)),
      callees[, sprintf("    %s::%s  %s:%s  %s", to_package, to_fun, file,
                        line, kind)]
    )
  }
  print_with_header(lines, unique(used), map$lock)
}

query_tree <- function(query, direction, depth, source_choice) {
  map <- load_map(source_choice)
  edges <- map$edges[kind != "option"]
  wanted <- split_name(query)
  starts <- unique(map$functions[
    name == wanted$name & (is.na(wanted$package) | package == wanted$package),
    .(package, name, source_id)
  ])
  if (!nrow(starts)) {
    stop("No function ", query, " in the sources read.", call. = FALSE)
  }
  lines <- character()
  used <- starts$source_id
  seen <- character()
  walk <- function(node_package, node_name, level) {
    step <- if (direction == "callers") {
      edges[to_package == node_package & to_fun == node_name,
            .(next_package = from_package, next_name = from_fun,
              source = from_source, file, line, kind)]
    } else {
      edges[from_package == node_package & from_fun == node_name,
            .(next_package = to_package, next_name = to_fun,
              source = to_source, file, line, kind)]
    }
    step <- step[, .(source = source[1L], where = where_list(file, line)),
                 by = .(next_package, next_name, kind)]
    for (row in split(step, by = c("next_package", "next_name", "kind"))) {
      key <- paste0(row$next_package, "::", row$next_name)
      repeated <- key %in% seen
      lines <<- c(lines, sprintf(
        "%s%s %s  [%s %s]%s", strrep("  ", level),
        if (direction == "callers") "<-" else "->", key, row$kind,
        row$where, if (repeated) "  (expanded above)" else ""
      ))
      used <<- c(used, row$source)
      if (!repeated && level < depth) {
        seen <<- c(seen, key)
        walk(row$next_package, row$next_name, level + 1L)
      }
    }
  }
  for (row in split(starts, by = c("package", "name"))) {
    lines <- c(lines, paste0(row$package, "::", row$name))
    seen <- c(seen, paste0(row$package, "::", row$name))
    walk(row$package, row$name, 1L)
  }
  print_with_header(lines, unique(used[!is.na(used)]), map$lock)
}

query_check <- function() {
  sources <- read_sources(SOURCES_FILE)
  lock <- fread(file.path(OUTPUT_DIR, "sources.lock.csv"),
                colClasses = "character")
  for (row in split(sources, by = "source_id")) {
    now <- tryCatch(resolve_sha(row$package, row$repo_path, row$ref),
                    error = function(e) "UNRESOLVED")
    locked <- c(lock[source_id == row$source_id, sha], "MISSING")[1L]
    cat(sprintf("%-5s %-11s %s  now %s (%s)\n",
                if (identical(now, locked)) "OK" else "STALE",
                row$source_id, locked, now, row$ref))
  }
}

main <- function(arguments) {
  flags <- arguments[startsWith(arguments, "--")]
  words <- arguments[!startsWith(arguments, "--")]
  flag_value <- function(key, default) {
    value <- sub(paste0("^--", key, "="), "",
                 flags[startsWith(flags, paste0("--", key, "="))])
    return(if (length(value)) value[1L] else default)
  }
  source_choice <- flag_value("source", NA_character_)
  depth <- as.integer(flag_value("depth", "2"))
  command <- c(words, "")[1L]
  if (command == "build") {
    # Exports of other packages (data.validator, ...) are read from the
    # libraries the release uses.
    source("tools/release-run/main-library.R")
    use_main_library()
    build_map(read_sources(SOURCES_FILE), OUTPUT_DIR)
  } else if (command == "check") {
    query_check()
  } else if (command %in% c("fun", "callers", "callees") &&
               length(words) >= 2L) {
    if (command == "fun") {
      query_fun(words[2L], source_choice)
    } else {
      query_tree(words[2L], command, depth, source_choice)
    }
  } else {
    stop("Usage: pkgmap.R build | check | fun <name> [--source=id] | ",
         "callers <name> [--depth=N] | callees <name> [--depth=N]",
         call. = FALSE)
  }
}

if (sys.nframe() == 0L) {
  main(commandArgs(trailingOnly = TRUE))
}
