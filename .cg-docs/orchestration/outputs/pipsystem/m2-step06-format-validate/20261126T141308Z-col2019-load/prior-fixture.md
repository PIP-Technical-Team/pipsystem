---
title: "Historical Step 06 fixture checks (not the current survey)"
format: html
execute:
  cache: false
  freeze: false
---

## Synthetic store and installed packages

This check uses the `AAA` fixture from the `pipdata` acceptance tests at `c70ae403acde648aff1a49d8d3178ca0202c6064`. Only the fixture declarations come from the checkout. Both validators, the formatter and the writers run from the installed library. No download or release pipeline runs.

```{r}
#| label: step-06-package-check
hub <- normalizePath(Sys.getenv("STEP06_HUB", "../../.."), mustWork = TRUE)
source(file.path(hub, "tools/pipsys/dev-library.R"), local = TRUE)
packages <- c("pipdata", "pipload", "stamp", "pipaux", "pipfun", "wbpip")
stopifnot(!any(packages %in% loadedNamespaces()))
root <- tempfile("step06-")
stopifnot(dir.create(root))
Sys.setenv(PIP_ROOT_DIR = root, DLW_local_dir = file.path(root, "dlw"),
           R_USER_CACHE_DIR = root, R_USER_DATA_DIR = root,
           R_USER_CONFIG_DIR = root)
options(pipfun.main_dir = root, pipfun.log.auto = FALSE,
        pipdata.upstream_runtime_root = root,
        pipdata.dependency_manifest_path = root)
for (p in c(packages, "data.table", "testthat", "withr")) {
  path <- find.package(p)
  if (p %in% packages) {
    stopifnot(identical(dirname(path), getOption("pipsystem.dev.library")))
  }
  cat(p, as.character(utils::packageVersion(p)), path, "\n")
}
fixture <- new.env(parent = asNamespace("pipdata"))
sys.source(file.path(dirname(hub), "pipdata/tests/testthat",
                     "helper-one-survey-upstream-acceptance.R"), fixture)
# Replace only the helper's Windows E: preflight with local containment.
fixture$upstream_acceptance_preflight <- function() {
  paths <- c(getOption("pipfun.main_dir"),
             getOption("pipdata.dependency_manifest_path"),
             stamp::st_alias_list()$root)
  paths <- normalizePath(paths, mustWork = TRUE)
  base <- normalizePath(root)
  stopifnot(all(paths == base | startsWith(paths, paste0(base, "/"))))
}
```

## Admission and exact readback

The input contains annual per-capita welfare and person weights. The oracle compares whole observations ordered by household and person, without a join.

```{r}
#| label: step-06-check
#| message: false
run_fixture <- function() {
  fixture$upstream_acceptance_fixture()
  id <- fixture$upstream_acceptance_identity()
  raw <- fixture$upstream_acceptance_raw()
  expected <- raw[order(hhid, pid), .(hhid, pid, welfare = welfare / 365, weight)]
  pin <- pipload::pip_write(raw, tolower(id$survey_id), alias = "dlw",
                            verbose = FALSE)
  candidate <- data.table::data.table(
    Country = "AAA", Year = 2010L, Survey_acronym = "SYNA", Vermast = "01",
    Veralt = "01", Module = "GPWG", Collection = "GMD", FileName = id$file,
    Checksum = "synthetic-only", Ext = "dta", data_available = "Yes"
  )
  admission <- pipdata:::.validate_one_gmd(candidate, 1L, FALSE)
  if (nrow(admission$failure)) stop(admission$failure$condition_msg)
  inv <- admission$inventory_row
  stopifnot(identical(inv$status, "valid"), identical(inv$survey_id, id$survey_id),
            identical(inv$latest_version_id, pin$version_id))
  # Normalized synthetic inputs, not a run of the upstream aux producers.
  dt <- data.table::data.table
  tables <- list(
    pfw = dt(country_code = "AAA", surveyid_year = 2010L, survey_year = 2010,
             survey_acronym = "SYNA", welfare_type = "income", inpovcal = 1L,
             use_imputed = 0L, is_alt_welf = FALSE, oth_welfare1_type = "",
             cpi_domain = 1L, ppp_domain = 1L, gdp_domain = 1L,
             pop_domain = 1L, pce_domain = 1L, cpi_domain_var = "",
             ppp_domain_var = ""),
    cpi = dt(country_code = "AAA", year = 2010L, survey_year = 2010,
             survey_acronym = "SYNA", cpi_year = 2017L, reporting_level = "national",
             cpi_data_level = "national", cpi_value = 1.2),
    ppp = dt(country_code = "AAA", ppp_year = 2017L, release_version = "v01",
             adaptation_version = "v01", reporting_level = "national",
             ppp_data_level = "national", ppp = 1.4)
  )
  for (measure in c("pop", "gdp", "pce")) {
    t <- dt(country_code = "AAA", year = 2010L, reporting_level = "national")
    data.table::set(t, j = paste0(measure, "_data_level"), value = "national")
    data.table::set(t, j = measure, value = 1000)
    tables[[measure]] <- t
  }
  for (name in names(tables)) {
    pipload::pip_write(tables[[name]], name, alias = "aux", pk = "country_code",
                       verbose = FALSE)
  }
  x <- fixture$upstream_acceptance_execution(pipdata:::pd_freeze_aux_snapshot(names(tables)))
  clean <- function() pipdata:::pd_execute_clean(x$action, inv, x$execution,
                                                 x$recode, verbose = FALSE)
  result <- clean()
  if (!isTRUE(result$success)) stop(result$condition$message)
  stopifnot(nrow(result$receipts) == 1L, identical(result$expected_pip_ids, id$pip_id))
  read_receipt <- function(receipt, alias) {
    stopifnot(isTRUE(receipt$success), identical(receipt$alias, alias))
    pipdata:::pd_revalidate_receipt(receipt)
    value <- pipload::pip_read(id$pip_id, version = receipt$version_id,
                               alias = alias, verbose = FALSE)
    stopifnot(identical(stamp::st_hash_obj(value), receipt$content_hash))
    return(value)
  }
  saved <- read_receipt(as.list(result$receipts[1L]), "pip")
  metadata <- result$metadata[[id$pip_id]]
  meta <- read_receipt(pipdata:::pd_save_receipt(metadata, id$pip_id, "pip_meta",
                        lease = x$execution$lease), "pip_meta")
  actual <- saved[order(hhid, pid), .(hhid, pid, welfare, weight)]
  stopifnot(inherits(saved, "pipmd"), inherits(saved, "data.table"),
            identical(attr(saved, "survey_id"), id$survey_id),
            identical(meta$survey_id, id$survey_id), identical(meta$distribution_type, "micro"),
            identical(as.data.frame(actual), as.data.frame(expected)))
  cat("Valid: PASS;", nrow(actual), "keyed observations; both receipt hashes match.\n")

  # Snapshot both catalogs and every catalogued artifact's version history.
  inventory <- function() lapply(c("pip", "pip_meta"), function(alias) {
    catalog <- as.data.frame(stamp::st_catalog_query(alias = alias))
    stopifnot(nrow(catalog) == 1L, length(catalog$path) == 1L)
    versions <- as.data.frame(stamp::st_versions(catalog$path, alias = alias))
    stopifnot(nrow(versions) > 0L)
    list(catalog = catalog, versions = versions)
  })
  before <- inventory()
  counts <- fixture$upstream_acceptance_trace(c("pd_validate_clean_output",
                                                "pd_save_receipt", "save_pip"))
  writes <- 0L
  observe_write <- function(...) {
    writes <<- writes + 1L
    stop("Unexpected clean write")
  }
  testthat::local_mocked_bindings(pip_write = observe_write, .package = "pipload")
  testthat::local_mocked_bindings(st_save = observe_write, .package = "stamp")
  format_survey <- pipdata:::pd_dlw_clean
  testthat::local_mocked_bindings(pd_dlw_clean = function(...) {
    formatted <- format_survey(...)
    stopifnot(length(formatted) == 1L, all(is.finite(formatted[[1L]]$welfare)))
    data.table::set(formatted[[1L]], i = 1L, j = "welfare", value = Inf)
    formatted
  }, .package = "pipdata")
  rejected <- clean()
  after <- inventory()
  stopifnot(identical(rejected$success, FALSE),
            identical(rejected$condition$code, "pipdata_clean_validation_error"),
            grepl("must be finite double vectors", rejected$condition$message, fixed = TRUE),
            counts$pd_validate_clean_output == 1L, counts$pd_save_receipt == 0L,
            counts$save_pip == 0L, writes == 0L, identical(before, after))
  cat("Negative: PASS; non-finite welfare rejected after formatting;",
      "zero clean writes; both inventories unchanged.\nFixture: PASS\n")
}
run_fixture()
```

**Tested synthetic result (2026-11-25): FAIL.** Input admission and the raw version check passed. Before formatting, `inv_dlw_load()` requested the validated version using the uppercase survey ID. `pip_read()` reported: `No version files found in 'AAA_2010_SYNA_V01_M_V01_A_GMD_GPWG.qs2'.` The validation worker had read the lowercase artifact. Clean and metadata readback, hashes, and the negative no-save proof: **NOT RUN**.

**COL 2010 GEIH V02/V09 (2026-11-26): in-memory welfare and weight checks passed.** The GPWG input check returned 38 successes, one warning and no errors. With the installed GMD defaults, daily welfare equaled original welfare divided by 365 for every observation. Weights and household/person identifiers stayed in the same order. Full clean-table validation, saving and exact-version readback did not run. There is no real-data cell in this document. See the [read-only formatting record](../../../.cg-docs/orchestration/outputs/pipsystem/m2-step06-format-validate/20261126T120528Z-col-format/handoff.md).
