
# ============================================================
# California Grants Portal
# Script: 01_download_grants.R
# Purpose: Retrieve all grant records from the public API
# Source: https://data.ca.gov
# ============================================================

# 1. Load packages --------------------------------------------

library(httr2)
library(dplyr)
library(readr)
library(jsonlite)
library(here)
library(stringr)

# 2. Define API information ----------------------------------

api_url <- "https://publish.data.ca.gov/api/3/action/datastore_search"

resource_id <- "111c8c88-21f6-453c-ae2c-b4785a0624f5"

page_size <- 1000

# 3. Create output directories -------------------------------

dir.create(here("data", "raw"),
           recursive = TRUE,
           showWarnings = FALSE)

dir.create(here("data", "processed"),
           recursive = TRUE,
           showWarnings = FALSE)

# 4. Retrieve first page --------------------------------------

message("Connecting to California Grants Portal...")

fetch_page <- function(offset, limit) {

  response <- request(api_url) |>
    req_url_query(
      resource_id = resource_id,
      limit = limit,
      offset = offset
    ) |>
    req_user_agent("CaliforniaGrantsResearch/1.0") |>
    req_retry(max_tries = 3) |>
    req_timeout(60) |>
    req_perform()

  result <- resp_body_json(response)$result

  if (is.null(result)) {
    stop("API response did not contain a result.")
  }

  result
}

first_page <- fetch_page(
  offset = 0,
  limit = page_size
)

total_records <- first_page$total

message("Total records reported by API: ", total_records)

# 5. Retrieve remaining pages -------------------------------

all_records <- first_page$records

if (total_records > length(all_records)) {

  offsets <- seq(
    from = length(all_records),
    to = total_records - 1,
    by = page_size
  )

  for (offset in offsets) {

    message("Downloading records starting at: ", offset)

    page <- fetch_page(
      offset = offset,
      limit = page_size
    )

    if (length(page$records) == 0) {
      stop("API returned an empty page before all records were retrieved.")
    }

    all_records <- c(all_records, page$records)
  }
}

# 6. Validate retrieved data ---------------------------------

grants_raw <- bind_rows(all_records)

if (nrow(grants_raw) != total_records) {
  stop(
    "Record count mismatch. Expected: ",
    total_records,
    "; Retrieved: ",
    nrow(grants_raw)
  )
}

message("Successfully retrieved ", nrow(grants_raw), " records.")

# 7. Save raw data -------------------------------------------

download_time <- Sys.time()

timestamp <- format(
  download_time,
  "%Y%m%d_%H%M%S",
  tz = "UTC"
)

raw_file <- here(
  "data", "raw",
  paste0("grants_raw_", timestamp, ".csv")
)

write_csv(grants_raw, raw_file)

# 8. DEFINE CATEGORY FILTER FUNCTION -------------------------

filter_grant_categories <- function(data) {

  selected_categories <- c(
    "Environment & Water",
    "Agriculture"
  )

  selected_keywords <- c('soil', 'water', 'carbon', 'forest',
    'climate', 'coastal', 'habitat', 'wetland', 'wildlife', 'ecosystem', 'watershed',
    'agriculture', 'environment', 'restoration', 'conservation', 'natural resources',
    'floodplain', 'resilience', 'drought', 'groundwater', 'levee', 'marsh', 'riparian',
    'salmon', 'fish', 'sturgeon', 'estuary', 'working lands', 'nature-based',
    'conservation easement', 'bird'
  )
  
  filtered_data <- data %>%
    filter(
      str_detect(
        as.character(Categories),
        paste(selected_categories, collapse = "|")
      ),
      str_detect(
        as.character(Description),
        paste(selected_keywords, collapse = '|')
      )
    )

  return(filtered_data)
}



# 9. APPLY CATEGORY FILTER -----------------------------------

# Check the categories available in the original dataset

message("Available grant categories:")

print(
  grants_raw %>%
    count(Categories, sort = TRUE)
)

# Apply filter

grants_filtered <- filter_grant_categories(grants_raw)

message(
  "Records matching selected categories: ",
  nrow(grants_filtered)
)


# 10. SAVE FILTERED DATA -------------------------------------

processed_file <- here(
  "data", "processed",
  "grants_environment_agriculture.csv"
)

write_csv(grants_filtered, processed_file)


# 11. SAVE DOWNLOAD METADATA ---------------------------------

metadata <- list(
  source = "California Grants Portal",
  api_url = api_url,
  resource_id = resource_id,
  download_date_utc = format(
    download_time,
    "%Y-%m-%d %H:%M:%S",
    tz = "UTC"
  ),
  total_records_downloaded = nrow(grants_raw),
  total_filtered_records = nrow(grants_filtered),
  selected_categories = c(
    "Environment & Water",
    "Agriculture"
  ),
  raw_file = basename(raw_file),
  processed_file = basename(processed_file)
)

metadata_file <- here(
  "data", "raw",
  paste0("metadata_", timestamp, ".json")
)

write_json(
  metadata,
  metadata_file,
  pretty = TRUE,
  auto_unbox = TRUE
)


# 12. REPORT RESULTS -----------------------------------------

message("-----------------------------------------")
message("CALIFORNIA GRANTS DOWNLOAD COMPLETE")
message("-----------------------------------------")

message("Total records: ", nrow(grants_raw))

message(
  "Environment & Water / Agriculture records: ",
  nrow(grants_filtered)
)

message("Raw data saved: ", raw_file)

message("Filtered data saved: ", processed_file)

message("Metadata saved: ", metadata_file)

message("-----------------------------------------")

# Preview filtered dataset

print(head(grants_filtered))

glimpse(grants_filtered)