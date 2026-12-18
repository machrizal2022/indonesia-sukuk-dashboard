# =================================================================
# server.R
#
# This script contains the server-side logic of the app.
# It defines how inputs are used to create outputs (plots, tables, etc.)
# All reactive logic, data manipulation, and plotting happens here.
# =================================================================

server <- function(input, output, session){


  # Overview Tab ------------------------------------------------------------


  # Reactive data based on securities type ----------------------------------


  overview_data <- reactive({
    if (input$security_filter == "ALL") {
      master_df %>%
        group_by(YearMonth, SECURITIES_TYPE, Type, Issuer_type) %>%
        summarize(Value = sum(Total_Local_Foreign), Count = n())
    } else {
      master_df %>%
        filter(SECURITIES_TYPE == input$security_filter) %>%
        group_by(YearMonth, SECURITIES_TYPE, Type, Issuer_type) %>%
        summarize(Value = sum(Total_Local_Foreign), Count = n())
    }
  })


  # Portion in Bonds Market (Donuts Chart) ----------------------------------


  output$portion_chart <- renderPlotly({
    data_portion <- master_df %>%
      group_by(SECURITIES_TYPE) %>%
      summarise(Total_Value = sum(Total_Local_Foreign)) %>%
      mutate(
        pct = Total_Value / sum(Total_Value),
        hover = paste0(
          SECURITIES_TYPE, "<br>",
          format_units(Total_Value), "<br>",
          scales::percent(pct, accuracy = 0.1)
        )
      )
    plot_ly(
      data_portion,
      labels = ~SECURITIES_TYPE,
      values = ~Total_Value,
      type = "pie",
      hole = 0.6,
      hoverinfo = "text",
      hovertext = ~hover,
      marker = list(colors = c("BOND" = "#4682B4", "SUKUK" = "#32CD32"))
    ) %>%
      layout(
        showlegend = TRUE,
        legend = list(orientation = "h", y = -0.1)
      )
  })


  # Outstanding Value Trend (Line Chart) ------------------------------------


  output$trend_chart <- renderPlotly({
    data_trend <- overview_data() %>%
      group_by(YearMonth, SECURITIES_TYPE) %>%
      summarize(Total_Value = sum(Value), .groups = "drop") %>%
      group_by(SECURITIES_TYPE) %>%
      mutate(Outstanding_Value = cumsum(Total_Value))
    breaks <- pretty(c(0, max(data_trend$Outstanding_Value, na.rm = TRUE)), n = 5)
    plot_ly(
      data_trend,
      x = ~YearMonth,
      y = ~Outstanding_Value,
      color = ~SECURITIES_TYPE,
      type = "scatter",
      mode = "lines",
      colors = c("BOND" = "#4682B4", "SUKUK" = "#32CD32")
    ) %>%
      layout(
        xaxis = list(title = ""),
        yaxis = list(
          title    = "Outstanding Value",
          tickvals = breaks,
          ticktext = format_units(breaks)
          # tickangle= -45
        ),
        showlegend = TRUE
      )
  })


  # Event Handler for "Comparison by Instrument" Button ---------------------


  observeEvent(input$compare_button, {
    showModal(modalDialog(
      title = "Comparison by Instrument",
      fluidRow(

        # Explanation
        column(
          width = 4,
          tags$div(
            p("The most consistent and individual issuer of sukuk is the government, signaling a shift in national development financing away from conventional bonds. This move reflects the government’s serious commitment to supporting the Islamic economy—an encouraging sign of financial diversification."),
            p("On the private sector front, sukuk is gradually gaining traction. While not yet the main player, many corporations are exploring sukuk as an alternative funding source, hinting at a promising future."),
            p("Even Bank Indonesia joins the trend, issuing sukuk not just to maintain monetary stability but also to strengthen Indonesia’s financial resilience. It’s a bold step showing that sukuk isn’t just a niche—it's a strategic instrument for stability and growth.")
          )
        ),

        # Filter + Chart
        column(
          width = 8,
          selectInput(
            "instrument_filter", "Select Issuer Type:",
            choices = unique(overview_data()$Issuer_type)
          ),
          plotlyOutput("instrument_barchart")
        )
      ),
      easyClose = TRUE,
      footer = NULL,
      size = "l"
    ))


  # Render Bar Chart inside the Modal ---------------------------------------


    output$instrument_barchart <- renderPlotly({
      data_to_plot <- overview_data()
      if (!is.null(input$instrument_filter) && input$instrument_filter != "ALL") {
        data_to_plot <- data_to_plot %>%
          filter(Issuer_type == input$instrument_filter)
      }
      data_bar <- data_to_plot %>%
        group_by(Type) %>%
        summarise(Total_Value = sum(Value)) %>%
        arrange(desc(Total_Value))
      breaks <- pretty(c(0, max(data_bar$Total_Value, na.rm = TRUE)), n = 5)
      plot_ly(
        data_bar,
        x = ~Type,
        y = ~Total_Value,
        customdata = ~format_units(Total_Value),
        type = "bar",
        hovertemplate  = "%{x}<br>%{customdata}<extra></extra>"
      ) %>%
        layout(
          xaxis = list(title = "", categoryorder = "total descending"),
          yaxis = list(
            title = "Total Value",
            tickvals = breaks,
            ticktext = format_units(breaks)
          )
        ) %>%
        config(displayModeBar = FALSE)
    })
  })


  # Event Handler for "Top Issuer Sectors" Button ---------------------------


  observeEvent(input$issuer_button, {
    showModal(modalDialog(
      title = "Top Issuer Sectors",
      fluidRow(

        # Explanation
        column(
          width = 4,
          tags$div(
            p("Here, we can observe the proportions of bond and sukuk issuances. Overall, the private sector remains the main issuer of bonds."),
            p("However, upon closer inspection, the government holds a significant share in sukuk issuance. This highlights the crucial role of the government in developing the sukuk market as part of its national financing strategy.")
          )
        ),

        # Filter + Chart
        column(
          width = 8,
          plotlyOutput("issuer_barchart")
        )
      ),
      easyClose = TRUE,
      footer = NULL
    ))
  })


  # Render Issuer Bar Chart inside the Modal --------------------------------


  output$issuer_barchart <- renderPlotly({
    data_issuer <- overview_data() %>%
      group_by(Issuer_type) %>%
      summarise(Total_Value = sum(Value))
    breaks <- pretty(c(0, max(data_issuer$Total_Value, na.rm = TRUE)), n = 5)
    plot_ly(
      data = data_issuer,
      x = ~Issuer_type,
      y = ~Total_Value,
      customdata = ~format_units(Total_Value),
      type = "bar",
      hovertemplate  = "%{x}<br>%{customdata}<extra></extra>"
    ) %>%
      layout(
        xaxis = list(title = "", categoryorder = "total descending"),
        yaxis = list(
          title = "Total Value",
          tickvals = breaks,
          ticktext = format_units(breaks)
        )
      ) %>%
      config(displayModeBar = FALSE)
  })



  # Investor Profile Tab ----------------------------------------------------



  # Reactive dataset for investor profile tab -------------------------------


  investor_profile <- reactive({
    if (input$origin_filter == "All") {
      return(rq2_df)
    } else {
      return(rq2_df %>% filter(localforeign == input$origin_filter))
    }
  })

  selected_investor <- reactiveVal("All")


# Bubble chart for investor preferences -------------------------------------


  bubble_data <- reactive({
    investor_profile() %>%
      filter(logic == 1) %>%
      group_by(investor_type) %>%
      summarize(Value = sum(count_code), .groups = 'drop') %>%
      filter(Value > 0) %>%
      mutate(
        id = row_number(),
        Percentage = Value / sum(Value) * 100,
        Label = paste0(investor_type, "\n", sprintf("%.2f%%", Percentage))
      )
  })

  output$investor_bubble_chart_ui <- renderUI({
    plotlyOutput("investor_bubble_chart", height = "400px")
  })

  output$investor_bubble_chart <- renderPlotly({
    df <- bubble_data()
    if (nrow(df) == 0) return(NULL)

    packing <- circleProgressiveLayout(df$Percentage, sizetype = 'area')
    packing$radius <- 0.95 * packing$radius
    df_packed <- cbind(df, packing)
    data_gg <- circleLayoutVertices(packing, npoints = 50)

    p <- ggplot() +
      geom_polygon(
        data = data_gg,
        aes(
          x,
          y,
          group = id,
          fill = as.factor(id)
        ),
        colour = "white",
        show.legend = FALSE
      ) +
      geom_text(data = df_packed, aes(x, y, label = Label), size = 2, color = "black") +
      scale_fill_viridis_d() +
      coord_equal() +
      theme_void() +
      scale_fill_brewer(palette = "Set3")

    p <- ggplotly(p, tooltip = "label", source = "investor_bubble_click") %>%
      plotly::event_register('plotly_click') %>%
      config(displayModeBar = FALSE)
    p

  })


  # Event Handler when the bubble is clicked --------------------------------


  observeEvent(event_data("plotly_click", source = "investor_bubble_click"), {
    click_data <- event_data("plotly_click", source = "investor_bubble_click")
    if (!is.null(click_data)) {
      clicked_id <- click_data$curveNumber + 1
      clicked_label <- bubble_data() %>%
        filter(id == clicked_id) %>%
        pull(investor_type)

      if (length(clicked_label) > 0) {
        if (selected_investor() == clicked_label) {
          selected_investor("All")
        } else {
          selected_investor(clicked_label)
        }
      }
    }
  })


  # Reactive investor profile data for the right column ---------------------


  investor_profile_right <- reactive({
    base_data <- investor_profile()

    if (selected_investor() == "All") {
      base_data
    } else {
      base_data %>% filter(investor_type == selected_investor())
    }
  })


  # Dynamic Title render for the tab ----------------------------------------


  output$trend_title <- renderText({ paste("Trend of Amount Invested by:", selected_investor(), "(", input$origin_filter, "Investors )") })
  output$project_pref_title <- renderText({ paste("Project Type Preference for:", selected_investor(), "(", input$origin_filter, "Investors )") })
  output$akad_pref_title <- renderText({ paste("Akad Type Preference for:", selected_investor(), "(", input$origin_filter, "Investors )") })


  # Investment Trend --------------------------------------------------------


  output$investment_trend_chart <- renderPlotly({
    data_trend <- investor_profile_right() %>%
      group_by(yearmonth) %>%
      summarise(Value = sum(Value))

    plot_ly(data_trend, x = ~yearmonth, y = ~Value, type = 'scatter', mode = 'lines') %>%
      layout(xaxis = list(title = "Month"), yaxis = list(title = "Ownership Value")) %>%
      config(displayModeBar = FALSE)
  })


  # Preference by Project Type ----------------------------------------------


  output$project_pref_chart <- renderPlotly({
    data_pref <- investor_profile_right() %>%
      filter(logic == 1) %>%
      group_by(PROJECT_BASE_TYPE) %>%
      summarise(Count = sum(count_code)) %>%
      mutate(Percentage = Count / sum(Count) * 100)
    plot_ly(data_pref, x = ~PROJECT_BASE_TYPE, y = ~Percentage, type = 'bar', text = ~paste0(round(Percentage,1), "%")) %>%
      layout(xaxis = list(title = "", categoryorder = "total descending"), yaxis = list(title = "Percentage (%)")) %>%
      config(displayModeBar = FALSE)
  })


  # Preference by Akad Type -------------------------------------------------


  output$akad_pref_chart <- renderPlotly({
    data_akad <- investor_profile_right() %>%
      filter(logic == 1) %>%
      group_by(Akad) %>%
      summarise(Count = sum(count_code)) %>%
      mutate(Percentage = Count / sum(Count) * 100)
    plot_ly(data_akad, x = ~Akad, y = ~Percentage, type = 'bar', text = ~paste0(round(Percentage,1), "%")) %>%
      layout(xaxis = list(title = "", categoryorder = "total descending"), yaxis = list(title = "Percentage (%)")) %>%
      config(displayModeBar = FALSE)
  })


  # Local vs Foreign Proportion ---------------------------------------------


  output$origin_donut_chart <- renderPlotly({
    df_origin <- investor_profile_right() %>%
      filter(logic == 1) %>%
      group_by(localforeign) %>%
      summarise(Value = sum(count_code))

    plot_ly(df_origin, labels = ~localforeign, values = ~Value, type = 'pie', hole = 0.6) %>%
      layout(showlegend = TRUE, legend = list(orientation = 'h')) %>%
      config(displayModeBar = FALSE)
  })



  # Sukuk Allocation Tab ----------------------------------------------------



  # Reactive Data based on Sukuk Type filter --------------------------------


  sukuk_allocation <- reactive({
    if (input$sukuk_type == "ALL") {
      master_df %>%
        filter(SECURITIES_TYPE == 'SUKUK') %>%
        group_by(Date, SHARIA_SUKUK_TYPE, Sector_Type) %>%
        summarize(Value = sum(Total_Local_Foreign))
    } else {
      master_df %>%
        filter(
          SECURITIES_TYPE == 'SUKUK',
          SHARIA_SUKUK_TYPE == input$sukuk_type
        ) %>%
        group_by(Date, SHARIA_SUKUK_TYPE, Sector_Type) %>%
        summarize(Value = sum(Total_Local_Foreign))
    }
  })


  # Sukuk Composition -------------------------------------------------------


  output$sukuk_composition_chart <- renderPlotly({
    sukuk_composition_df <- sukuk_allocation() %>%
      group_by(SHARIA_SUKUK_TYPE) %>%
      summarize(Value = sum(Value))
    plot_ly(
      sukuk_composition_df,
      labels = ~SHARIA_SUKUK_TYPE,
      values = ~Value,
      type = "pie",
      hole = 0.6,
      textinfo = "label+percent",
      hoverinfo = "text",
      text = ~paste(SHARIA_SUKUK_TYPE, "<br>IDR", format_units(Value)),
      marker = list(colors = c('#2c3e50', '#3498db', '#bdc3c7'))
    ) %>%
      layout(
        showlegend = TRUE,
        legend = list(orientation = "h", xanchor = "center", x = 0.5, y = -0.1)
      )
  })


  # Fund Allocation (Sankey Chart) ------------------------------------------


  output$allocation_chart <- renderPlotly({
    sankey_data <- sukuk_allocation() %>%
      group_by(SHARIA_SUKUK_TYPE, Sector_Type) %>%
      summarise(Value = sum(Value))
    nodes <- data.frame(name = unique(c(sankey_data$SHARIA_SUKUK_TYPE, sankey_data$Sector_Type)))
    links <- sankey_data %>%
      mutate(
        source_id = match(SHARIA_SUKUK_TYPE, nodes$name) - 1,
        target_id = match(Sector_Type, nodes$name) - 1
      )
    plot_ly(
      type = "sankey", orientation = "h",
      node = list(
        label = nodes$name,
        pad = 15,
        thickness = 20,
        line = list(color = "black", width = 0.5)
      ),
      link = list(
        source = links$source_id,
        target = links$target_id,
        value = links$Value,
        label = paste("IDR", format_units(links$Value))
      )
    ) %>%
      layout(
        title = list(text = paste("Fund Flow from:", input$sukuk_filter)),
        font = list(size = 10)
      )
  })


  # Impact (Value Trend) (Line Chart) ---------------------------------------


  output$impact_chart <- renderPlotly({
    impact_chart_data <- sukuk_allocation() %>%
      group_by(Date, Sector_Type) %>%
      summarize(Value = sum(Value), .groups = "drop") %>%
      arrange(Sector_Type, Date)
    plot_ly(
      impact_chart_data,
      x = ~Date,
      y = ~Value,
      color = ~Sector_Type,
      group = ~Sector_Type,
      colors = scales::hue_pal()(length(unique(impact_chart_data$Sector_Type))),
      type = 'scatter',
      mode = 'lines',
      line = list(width = 2),
      showlegend = TRUE
    ) %>%
      layout(
        title = list(text = paste("Outstanding Value Trend for Sectors related to:", input$sukuk_type)),
        xaxis = list(title = "Date"),
        yaxis = list(title = "Outstanding Value (IDR Trillion)"),
        hovermode = "x unified"
      )
  })


  # Contribution by Sector (Bar Chart) --------------------------------------


  output$contribution_chart <- renderPlotly({
    contribution_by_sector_data <- sukuk_allocation() %>%
      group_by(Sector_Type) %>%
      summarise(Value = sum(Value)) %>%
      ungroup() %>%
      mutate(Sector_Type = fct_reorder(Sector_Type, Value))
    breaks <- pretty(c(0, max(contribution_by_sector_data$Value, na.rm = TRUE)), n = 5)
    plot_ly(
      contribution_by_sector_data,
      x = ~Value,
      y = ~Sector_Type,
      type = "bar",
      orientation = 'h',
      marker = list(color = '#3498db')
    ) %>%
      layout(
        title = list(text = paste("Total Fund Allocation by Sector for", input$sukuk_type)),
        xaxis = list(
          title = "Total Allocated Value (IDR Trillion)",
          tickvals = breaks,
          ticktext = format_units(breaks)
        ),
        yaxis = list(title = "")
      )
  })



  # Future Outlook Tab ------------------------------------------------------



  # Forecasting SUKUK data set using STL decomposition technique and --------


  forecast_result_data <- eventReactive(input$run_forecast, {
    s_window <- input$seasonal_window
    t_window <- input$trend_window
    horizon_months <- 24 # 2-year projection

    # Filter based on project type
    date_range <- range(future_outlook_data$YearMonth)
    all_months <- seq(from = date_range[1], to = date_range[2], by = "month")
    historical_data_filtered <- future_outlook_data %>%
      filter(PROJECT_BASE_TYPE == input$project_type) %>%
      complete(YearMonth = all_months) %>%
      arrange(YearMonth) %>%
      fill(Value, .direction = "downup")

    # Create the time-series object of the value
    historical_ts <- ts(
      historical_data_filtered$Value,
      start = c(year(min(historical_data_filtered$YearMonth)), month(min(historical_data_filtered$YearMonth))),
      frequency = 6
    )

    # Decompose the time-series into seasonal, trend and irregular components by loess
    fit_stl <- stl(historical_ts, s.window = s_window, t.window = t_window, robust = TRUE)

    # Forecast using ARIMA technique
    forecast_obj <- forecast(fit_stl, h = horizon_months, method = 'arima')
    last_historical_date <- max(historical_data_filtered$YearMonth)
    forecast_dates <- seq.Date(from = last_historical_date %m+% months(1), by = "month", length.out = horizon_months)

    # List of the historical data set, forecast data set, and the parameter text
    list(
      historical_data = historical_data_filtered,
      forecast_object = forecast_obj,
      forecast_dates = forecast_dates,
      parameters = paste("Seasonal Window:", s_window, "| Trend-cycle Window:", t_window)
    )
  })


  # Projected Value ---------------------------------------------------------


  output$final_value_box <- renderValueBox({
    req(forecast_result_data())
    results <- forecast_result_data()
    last_value <- tail(results$forecast_object$mean, 1)
    valueBox(
      value = paste(round(last_value / 10^12, 2), "T"),
      subtitle = paste("Projected Value at End of", year(max(results$forecast_dates))),
      icon = icon("bullseye"),
      color = "blue"
    )
  })


  # Projected Growth --------------------------------------------------------


  output$growth_box <- renderValueBox({
    req(forecast_result_data())
    results <- forecast_result_data()
    initial_value <- tail(results$historical_data$Value, 1)
    final_value <- head(tail(results$forecast_object$mean, 2), 1)
    growth_percent <- ((final_value - initial_value) / initial_value) * 100
    valueBox(
      value = paste0(round(growth_percent, 1), "%"),
      subtitle = "Projected Growth in 2 Years",
      icon = icon("arrow-up"),
      color = "green"
    )
  })


  # Projection Title --------------------------------------------------------


  output$projection_title <- renderText({
    req(forecast_result_data())
    results <- forecast_result_data()
    paste("2-Years Projected Outstanding Value | ",
          "Project Type:", input$project_type, "|", results$parameters)
  })


  # Projection Chart (Forecast Line) ----------------------------------------


  output$projection_chart <- renderPlotly({
    req(forecast_result_data())
    results <- forecast_result_data()
    historical_data <- results$historical_data
    forecast_obj <- results$forecast_object
    forecast_dates <- results$forecast_dates

    plot_ly() %>%
      add_lines(
        data = historical_data,
        x = ~YearMonth,
        y = ~Value,
        color = I("green"),
        name = "Observed"
      ) %>%
      add_lines(
        x = ~forecast_dates,
        y = ~forecast_obj$mean,
        color = I("blue"),
        name = "Prediction"
      ) %>%
      add_ribbons(
        x = ~forecast_dates,
        ymin = ~forecast_obj$lower[, 2],
        ymax = ~forecast_obj$upper[, 2],
        color = I("rgba(128, 128, 128, 0.2)"), name = "95% confidence"
      ) %>%
      add_ribbons(x = ~forecast_dates,
                  ymin = ~forecast_obj$lower[, 1],
                  ymax = ~forecast_obj$upper[, 1],
                  color = I("rgba(128, 128, 128, 0.4)"), name = "80% confidence") %>%
      layout(
        xaxis = list(title = "Year"),
        yaxis = list(title = "Outstanding Value (in Billions IDR)"),
        showlegend = TRUE,
        legend = list(orientation = 'h', y = -0.1, x = 0.3)
      )
  })



  # Geospatial Analysis Tab -------------------------------------------------


  # Keep track of which province is selected
  current_province <- reactiveVal("ALL")


  # Reactive data filtering with sector-based subset ------------------------


  sbsn_allocation_data <- reactive({
    if (input$sector_filter == "All Sectors") {
      sbsn_allocation
    } else {
      sbsn_allocation %>%
        filter(Sektor == input$sector_filter)
    }
  })


  # Optimized choropleth data preparation with spatial joins ----------------


  choropleth_data <- reactive({

    # Total investment and project portfolio size for each province
    province_aggregates <- sbsn_allocation_data() %>%
      group_by(Province) %>%
      summarise(
        Total_Investment = sum(Total_Value),
        Project_Portfolio_Size = sum(Project_Count),
        .groups = 'drop'
      )

    # Join with GADM geometries
    spatial_analysis_layer <- indonesia_simple %>%
      left_join(province_aggregates, by = "Province") %>%
      mutate(
        Total_Investment = ifelse(is.na(Total_Investment), 0, Total_Investment),
        Project_Portfolio_Size = ifelse(is.na(Project_Portfolio_Size), 0, Project_Portfolio_Size)
      )

    spatial_analysis_layer
  })


  # Initialize base cartographic layer --------------------------------------


  output$indonesia_choropleth_map <- renderLeaflet({

    # Initiate choropleth data
    spatial_data <- choropleth_data()

    # Statistical color palette configuration
    investment_range <- range(spatial_data$Total_Investment, na.rm = TRUE)
    if (investment_range[2] > 0) {
      color_palette <- colorNumeric(palette = "YlGnBu", domain = investment_range)
    } else {
      color_palette <- colorNumeric(palette = "YlGnBu", domain = c(0, 1))
    }

    # Enhanced interactive labels
    interactive_labels <- sprintf(
      "<strong>%s</strong><br/>Investment Value: IDR %s<br/>Project Count: %d",
      spatial_data$Province,
      format_units(spatial_data$Total_Investment),
      spatial_data$Project_Portfolio_Size
    ) %>% lapply(HTML)

    # Draw the province layer directly so the map works without a tile service.
    leaflet(spatial_data, options = leafletOptions(minZoom = 2, maxZoom = 10, zoomSnap = 0.25)) %>%
      fitBounds(lng1 = 94, lat1 = -12, lng2 = 142, lat2 = 7) %>%
      addPolygons(
        group = "chor",
        fillColor = ~color_palette(Total_Investment),
        weight = 1.5,
        opacity = 1,
        color = "black",
        dashArray = "2",
        fillOpacity = 0.8,
        highlightOptions = highlightOptions(
          weight = 3,
          color = "#666",
          dashArray = "",
          fillOpacity = 0.9,
          bringToFront = TRUE
        ),
        label = interactive_labels,
        labelOptions = labelOptions(
          style = list("font-weight" = "normal", padding = "3px 8px"),
          textsize = "15px",
          direction = "auto"
        ),
        layerId = ~Province
      ) %>%
      addLegend(
        pal = color_palette,
        values = ~Total_Investment,
        opacity = 0.8,
        title = "Investment Value",
        position = "bottomright",
        labFormat = function(type, cuts, p) format_units(cuts)
      )
  })


  # Dynamic choropleth visualization updates --------------------------------


  observe({
    spatial_data <- choropleth_data()

    # Statistical color palette configuration
    investment_range <- range(spatial_data$Total_Investment, na.rm = TRUE)
    if (investment_range[2] > 0) {
      color_palette <- colorNumeric(palette = "YlGnBu", domain = investment_range)
    } else {
      color_palette <- colorNumeric(palette = "YlGnBu", domain = c(0, 1))
    }

    # Enhanced interactive labels
    interactive_labels <- sprintf(
      "<strong>%s</strong><br/>Investment Value: IDR %s<br/>Project Count: %d",
      spatial_data$Province,
      format_units(spatial_data$Total_Investment),
      spatial_data$Project_Portfolio_Size
    ) %>% lapply(HTML)

    leafletProxy("indonesia_choropleth_map", data = spatial_data) %>%
      clearControls() %>%
      clearGroup("chor") %>%
      addPolygons(
        group = "chor",
        fillColor = ~color_palette(Total_Investment),
        weight = 1.5,
        opacity = 1,
        color = "black",
        dashArray = "2",
        fillOpacity = 0.8,
        highlightOptions = highlightOptions(
          weight = 3,
          color = "#666",
          dashArray = "",
          fillOpacity = 0.9,
          bringToFront = TRUE
        ),
        label = interactive_labels,
        labelOptions = labelOptions(
          style = list("font-weight" = "normal", padding = "3px 8px"),
          textsize = "15px",
          direction = "auto"
        ),
        layerId = ~Province
      ) %>%
      addLegend(
        pal = color_palette,
        values = ~Total_Investment,
        opacity = 0.8,
        title = "Investment Value",
        position = "bottomright",
        labFormat = function(type, cuts, p) format_units(cuts)
      )
  })


  # National sector performance analytics -----------------------------------


  output$national_sector_barchart <- renderPlotly({
    sector_performance <- sbsn_allocation_data() %>%
      group_by(Sektor) %>%
      summarise(Total_Investment = sum(Total_Value), .groups = 'drop') %>%
      arrange(Total_Investment)
    breaks <- pretty(c(0, max(sector_performance$Total_Investment, na.rm = TRUE)), n = 5)
    plot_ly(
      sector_performance,
      x = ~Total_Investment,
      y = ~reorder(Sektor, Total_Investment),
      type = 'bar',
      orientation = 'v',
      marker = list(color = '#3c8dbc', line = list(color = 'white', width = 1)),
      customdata = ~format_units(Total_Investment),
      hovertemplate = '<b>%{y}</b><br>Investment: IDR %{customdata}<extra></extra>'
    ) %>%
      layout(
        xaxis = list(
          title    = "Investment Value",
          tickvals = breaks,
          ticktext = format_units(breaks)
        ),
        yaxis = list(title = "", tickpad = 12),
        margin = list(l = 140, r = 20, t = 10, b = 40),
        bargap = 0.3,
        showlegend = FALSE
      ) %>%
      config(displayModeBar = FALSE)
  })


  # ---- When the user clicks a province polygon -------------------------------
  observeEvent(input$indonesia_choropleth_map_shape_click, {
    prov_clicked <- input$indonesia_choropleth_map_shape_click$id
    if (identical(current_province(), prov_clicked)) {
      current_province("ALL")           # clicking it again clears the selection
    } else {
      current_province(prov_clicked)
    }
  })


  # ---- Data for the temporal stacked-bar chart -------------------------------
  temporal_data <- reactive({
    base <- sbsn_allocation_data()                      # obeys sector dropdown

    if (current_province() != "ALL")                    # filter if a province chosen
      base <- filter(base, Province == current_province())

    base %>%
      group_by(Sektor, tahun_alokasi) %>%
      summarise(Total_Investment = sum(Total_Value), .groups = "drop")
  })


  # Render the title for Provincial Analysis --------------------------------


  output$provincial_analysis_title <- renderText({
    if (current_province() == "ALL")
      "Temporal Sector Analysis – All Provinces"
    else
      paste("Investment Analysis for", current_province(), "Province")
  })


  # Temporal Sector Analysis  --------------------------------------------


  output$provincial_temporal_analysis <- renderPlotly({
    df <- temporal_data()

    if (nrow(df) == 0) {
      empty <- data.frame(x = 0, y = 0)
      plot_ly(empty, x = ~x, y = ~y, type = "scatter", mode = "markers",
              marker = list(opacity = 0)) |>
        layout(
          xaxis = list(showgrid = FALSE, zeroline = FALSE, showticklabels = FALSE),
          yaxis = list(showgrid = FALSE, zeroline = FALSE, showticklabels = FALSE),
          annotations = list(
            x = 0, y = 0, text = "No investment data available",
            showarrow = FALSE, font = list(size = 14, color = "gray"))
        ) |>
        config(displayModeBar = FALSE)
    } else {
      breaks <- pretty(c(0, max(df$Total_Investment)), 5)
      plot_ly(
        df,
        x = ~as.factor(tahun_alokasi),
        y = ~Total_Investment,
        color = ~Sektor,
        type  = "bar",
        customdata = ~format_units(Total_Investment),
        hovertemplate = "<b>%{data.name}</b><br>Year: %{x}"
        |> paste0("<br>Investment: IDR %{customdata}<extra></extra>")
      ) |>
        layout(
          barmode = "stack",
          xaxis   = list(title = "Fiscal Year"),
          yaxis   = list(title    = "Investment Value",
                         tickvals = breaks,
                         ticktext = format_units(breaks)),
          legend  = list(title = list(text = "<b>Sector</b>"))
        ) |>
        config(displayModeBar = FALSE)
    }
  })

}





