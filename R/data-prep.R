
# ---- Load the master dataset for securities ownership ------------------------

master_df <- read_csv_safely("data/combined_master_securities_and_ownership_fixed.csv") %>%
  mutate(
    Date = as.Date(Date),
    YearMonth = floor_date(Date, "month"),
    SHARIA_SUKUK_TYPE = recode(
      SHARIA_SUKUK_TYPE,
      "SUKUKPRIVATE" = "Corporate Sukuk",
      "SBSNALL" = "SBSN"
    )
  )


# ---- Load the SBSN Allocation dataset ----------------------------------------

sbsn_allocation <- read_csv_safely("data/sbsn_allocation_cleansed.csv") %>%
  rename(Province = Provinsi) %>%
  mutate(
    Province = str_to_title(Province),
    Province = recode(
      Province,
      "Kep. Bangka Belitung" = "Bangka Belitung",
      "Dki Jakarta" = "Jakarta Raya",
      "D.i. Yogyakarta" = "Yogyakarta"
    )
  ) %>%
  group_by(tahun_alokasi, Province, Sektor) %>%
  summarize(Total_Value = sum(Nilai_Alokasi), Project_Count = n())


# ---- Load GADM spatial data for Indonesia on Province level ------------------

# Bundle the simplified map so Shiny never needs the full GADM layer in memory.
map_file <- "gadm_data/indonesia_simple.rds"
indonesia_simple <- if (file.exists(map_file)) {
  readRDS(map_file)
} else {
  # Rebuild locally if the prepared map is missing.
  dir.create(dirname(map_file), recursive = TRUE, showWarnings = FALSE)
  simplified <- geodata::gadm("IDN", level = 1, path = "gadm_data") %>%
    st_as_sf() %>%
    rename(Province = NAME_1) %>%
    rmapshaper::ms_simplify(keep = 0.1, keep_shapes = TRUE)
  saveRDS(simplified, map_file)
  simplified
}


# Read CSV file used for Investor Profile Tab ----------------------------------

rq2_df <- read_csv_safely("data/master_securities_and_ownership_RQ2final.csv") %>%
  mutate(
    investor_type = case_when(
      attribute == 'IS' ~ 'Insurance',
      attribute == 'MF' ~ 'Mutual Fund',
      attribute == 'PF' ~ 'Pension Fund',
      attribute == 'IB' ~ 'Financial Institution',
      attribute == 'CP' ~ 'Corporate',
      attribute == 'SC' ~ 'Securities Company',
      attribute == 'FD' ~ 'Foundation',
      attribute == 'ID' ~ 'Individual',
      attribute == 'OT' ~ 'Other',
      TRUE ~ 'Other'
    ),
    yearmonth = as.Date(paste0(yearmonth, "01"), format = "%Y%m%d")
  )


#  ---- Wrangling the data for Future Outlook Tab ------------------------------

future_outlook_data <- master_df %>%
  filter(SECURITIES_TYPE == "SUKUK") %>%
  group_by(YearMonth, PROJECT_BASE_TYPE) %>%
  summarize(Value = sum(Total_Local_Foreign), .groups = "drop") %>%
  bind_rows(
    .,
    future_outlook_data <- master_df %>%
      filter(SECURITIES_TYPE == "SUKUK") %>%
      group_by(YearMonth) %>%
      summarize(Value = sum(Total_Local_Foreign), .groups = "drop") %>%
      mutate(PROJECT_BASE_TYPE = "ALL PROJECT TYPE")
  ) %>%
  arrange(PROJECT_BASE_TYPE, YearMonth)
