
# ---- Load CSV file safely ----------------------------------------------------

read_csv_safely <- function(file_name) {
  if (file.exists(file_name)) {
    data <- read_csv(file_name)
    cat("CSV file loaded successfully.\n")
    return(data)
  } else {
    stop("CSV file not found in directory: ", getwd())
  }
}


# ---- Human-friendly Number Formatter -----------------------------------------

format_units <- function(x) {
  dplyr::case_when(
    abs(x) >= 1e12 ~ paste0(round(x/1e12, 2), " Trillion"),
    abs(x) >= 1e9  ~ paste0(round(x/1e9 , 2), " Billion"),
    abs(x) >= 1e6  ~ paste0(round(x/1e6 , 2), " Million"),
    TRUE           ~ format(x, big.mark = ",", scientific = FALSE)
  )
}
