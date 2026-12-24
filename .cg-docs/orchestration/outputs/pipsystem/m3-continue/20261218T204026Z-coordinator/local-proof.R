# Check only the retained local generation that covers the four countries.
# The shared master remains a separate check in downloads.R.
here <- dirname(sub("^--file=", "", grep(
  "^--file=", commandArgs(), value = TRUE
)))
source(file.path(here, "inventory.R"))
invisible(loadNamespace("pipdata"))
cache <- file.path(getOption("pipdata.dependency_manifest_path"),
                   "dependency-manifest")
files <- list.files(cache, recursive = TRUE, full.names = TRUE,
                    pattern = "^manifest-v1-00000000000000000182-.*[.]rds$")
stopifnot(length(files) == 1L)
saved <- readRDS(files)
stopifnot(
  identical(saved$checksum,
            "41bda4013616cb0373b04cb463fb7939d030c1af2b88711882b1f91161a1e784"),
  identical(saved$checksum,
            pipdata:::pd_hash_object(saved$payload, algo = "sha256"))
)
proof <- saved$payload
pipdata:::pd_validate_manifest(proof)
originals <- proof$inputs[stage == "clean" & name == "dlw", .(
  survey_id = toupper(entity_id), version_id, content_hash
)]
validation <- read_snapshot(
  file.path("dlw_repository/dlw_metadata", test),
  "gmd_valid_inv", "931c3dbc720dd0d9"
)
valid <- validation[status == "valid" & data_available == "Yes", .(
  survey_id = toupper(survey_id), version_id = latest_version_id, content_hash
)]
index <- catalog("dlw_repository/dlw_data")
pins <- as.data.table(index$versions)[as.data.table(index$artifacts),
  on = "artifact_id", .(
    survey_id = toupper(tools::file_path_sans_ext(basename(path))),
    version_id, content_hash
  )]
keys <- c("survey_id", "version_id", "content_hash")
selected <- master[country_code %in% pilot]
stopifnot(nrow(originals) == 103L, !anyDuplicated(originals$survey_id),
          !nrow(originals[!valid, on = keys]), !nrow(originals[!pins, on = keys]),
          nrow(selected) == 103L,
          setequal(originals$survey_id, toupper(selected$survey_id)))
checks <- rbindlist(lapply(seq_len(nrow(selected)), function(i) {
  file <- selected[i]
  receipt <- pipdata:::pd_committed_output_receipt(
    proof, "clean", file$survey_id, file$pip_id
  )
  source <- originals[survey_id == toupper(file$survey_id)]
  data.table(
    store = identical(receipt$alias, clean_store(file$module)),
    version = identical(receipt$version_id, file$version_id_data),
    content = identical(receipt$content_hash, file$content_hash_data),
    missing_from_master = is.na(file$latest_version_id_dlw),
    source_agrees = file$latest_version_id_dlw == source$version_id &
      file$content_hash_dlw == source$content_hash
  )
}))
print(checks[, .N, by = names(checks)])
stopifnot(all(checks$store), all(checks$version), all(checks$content),
          all(checks[missing_from_master == FALSE, source_agrees]))
