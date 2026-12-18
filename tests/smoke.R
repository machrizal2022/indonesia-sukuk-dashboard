# From the repository root, run Rscript tests/smoke.R.
# This checks the dataset shipped with the dashboard and the default controls.
app <- shiny::shinyAppDir(getwd())
app$onStart()
stopifnot(nrow(master_df) == 33350L, nrow(rq2_df) == 3420L,
          nrow(indonesia_simple) == 34L, inherits(indonesia_simple, "sf"))

server_function <- app$serverFuncSource()
page <- new.env(parent = environment(server_function))
sys.source("ui.R", envir = page)
stopifnot(grepl("Sukuk in Indonesia Market", as.character(page$ui), fixed = TRUE))

shiny::testServer(server_function, {
  session$setInputs(
    security_filter = "ALL", origin_filter = "All", sukuk_type = "ALL",
    project_type = "ALL PROJECT TYPE", seasonal_window = 7, trend_window = 11,
    sector_filter = "All Sectors"
  )
  session$setInputs(run_forecast = 1)
  result <- forecast_result_data()
  stopifnot(nrow(overview_data()) > 0, nrow(investor_profile()) == 3420L,
            nrow(sukuk_allocation()) > 0, nrow(choropleth_data()) == 34L,
            length(result$forecast_dates) == 24L,
            all(is.finite(result$forecast_object$mean)))

  for (id in c("trend_chart", "investor_bubble_chart", "allocation_chart",
               "projection_chart", "indonesia_choropleth_map")) {
    stopifnot(!is.null(output[[id]]))
    message("Passed: ", id)
  }
})
app$onStop()
message("All five tabs and the 24-month forecast passed.")
