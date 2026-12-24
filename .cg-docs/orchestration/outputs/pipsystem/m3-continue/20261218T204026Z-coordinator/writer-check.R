# This diagnostic applies only to the inspected version-3, UTF-8 files.
# Derive both differences from the file itself, never from the expected
# content hash. The normal stamp checks below remain mandatory.
writer_check <- function(saved, object, expected) {
  info <- qs2::qx_dump(saved)
  original <- do.call(c, info$blocks)
  native <- serialize(object, NULL, xdr = FALSE, version = 3)
  stopifnot(identical(info$stored_hash, info$computed_hash),
            identical(info$file_endian, "little"),
            identical(length(original), length(native)),
            identical(original[1:6], native[1:6]),
            identical(original[11:23], native[11:23]),
            rawToChar(original[19:23]) == "UTF-8")

  # Find the serialized column names by their complete contents. The
  # table and its names carry a storage flag in the older files.
  names_position <- function(bytes, native_order) {
    field <- serialize(names(object), NULL, xdr = !native_order, version = 3)
    field <- field[-seq_len(23L)]
    starts <- grepRaw(field, bytes, fixed = TRUE, all = TRUE)
    stopifnot(length(starts) == 1L)
    return(starts)
  }
  name_flag <- names_position(native, TRUE) + 2L
  flags <- c(26L, name_flag)
  stopifnot(all(as.integer(original[flags]) %in% c(0L, 2L)))
  native[7:10] <- original[7:10]
  native[flags] <- original[flags]
  stopifnot(identical(native, original))

  # stamp normalizes the outer table before hashing. It keeps the
  # names vector. In the comparison copy, carry its recorded flag across
  # the change in byte order. No survey values or saved bytes are edited.
  normalized <- object |>
    stamp:::st_sanitize_for_hash() |>
    stamp:::st_normalize_attrs()
  bytes <- serialize(normalized, NULL, version = 3)
  stopifnot(identical(secretbase::siphash13(bytes), stamp::st_hash_obj(object)))
  position <- names_position(bytes, FALSE) + 1L
  version_only <- bytes
  flag_only <- bytes
  version_only[7:10] <- rev(original[7:10])
  flag_only[position] <- original[name_flag]
  both <- version_only
  both[position] <- original[name_flag]
  matches <- function(x) identical(secretbase::siphash13(x), expected)
  return(data.table(
    writer = paste(as.integer(original[9:7]), collapse = "."),
    flag = as.integer(original[name_flag]),
    version_only = matches(version_only), flag_only = matches(flag_only),
    both = matches(both)
  ))
}

