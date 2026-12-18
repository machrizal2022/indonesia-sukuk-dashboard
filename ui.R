# =================================================================
# ui.R
#
# This script defines the User Interface (UI) for the app.
# It controls the layout and appearance.
# =================================================================

shinyOptions(plotly_event_registration = FALSE)

# Header
header <- dashboardHeader(title = "Sukuk in Indonesia Market")

# Sidebar
sidebar <- dashboardSidebar(
  sidebarMenu(
    menuItem("Overview", tabName = "overview", icon = icon("chart-column")),
    menuItem("Investor Profile", tabName = "investor", icon = icon("male")),
    menuItem("Sukuk Allocation", tabName = "allocation", icon = icon("chart-pie")),
    menuItem("Future Outlook", tabName = "outlook", icon = icon("eye")),
    menuItem("Geospatial Analysis", tabName = "geospatial", icon = icon("map"))
  )
)

# Body
body <- dashboardBody(
  tabItems(

    # Overview Tab
    tabItem(
      tabName = "overview",

      # Bonds & Sukuk Brief Explanation
      fluidRow(
        box(
          title = "RQ1 : The Market Position of Sukuk", status = "primary", solidHeader = TRUE, width = 12,
          tags$p(
            tags$strong("Bonds"),
            ", are debt securities issued by governments or corporations as proof of borrowed funds."
          ),
          tags$p(
            tags$strong("Sukuk"),
            ", on the other hand, are Sharia-compliant financial certificates that represent ownership in an underlying asset. Returns are generated through profit-sharing, aligning with Islamic principles. While bonds continue to hold the lion’s share of the market, the interest in sukuk has been steadily rising. In fact, Indonesia stands out as Southeast Asia’s largest issuer of sukuk and has even ranked as the top sukuk issuer globally at certain times. With the world's fourth-largest Muslim population, Indonesia presents a vibrant and promising sukuk market, attracting both domestic and international investors. Over time, the growth trajectory of sukuk indicates a gradual shift—potentially replacing conventional bonds—as the preferred financing instrument in Islamic finance."
          ),
          tags$h5(tags$b("Key Market Insights Covered in the Tabs:")),
          tags$ul(
            tags$li(
              tags$b("Market Composition"),
              ": Shows how sukuk is gaining ground over bonds, revealing the shifting landscape."
            ),
            tags$li(
              tags$b("Instrument Comparison"),
              ": Highlights differences in sukuk and bonds, focusing on issuer traits and features."
            ),
            tags$li(
              tags$b("Growth Trend"),
              ": Tracks sukuk’s rising momentum, expanding faster than traditional bonds."
            ),
            tags$li(
              tags$b("Top Issuer Sectors"),
              ": Identifies which issuers are driving sukuk issuance and shaping the market future."
            )
          ),
          tags$br(),
          selectInput(
            inputId = "security_filter",
            label = "Select Type:",
            choices = c("ALL", unique(master_df$SECURITIES_TYPE)),
            selected = "ALL"
          )
        ),
      ),

      # Chart
      fluidRow(

        # Portion in Bonds Market (Donuts Chart)
        box(
          title = "Portion in Bonds Market", status = "primary", solidHeader = TRUE, width = 6,
          plotlyOutput("portion_chart"),
          actionButton("compare_button", "COMPARISON BY INSTRUMENT",
                       icon = icon("chart-bar"), width = "100%",
                       style = "color: #fff; background-color: #337ab7; border-color: #2e6da4"
          )
        ),

        # Outstanding Value Trend (Line Chart)
        box(
          title = "Outstanding Value Trend", status = "primary", solidHeader = TRUE, width = 6,
          plotlyOutput("trend_chart", height = "400px"),
          actionButton("issuer_button", "TOP ISSUER SECTORS",
                       icon = icon("building"), width = "100%",
                       style = "color: #fff; background-color: #337ab7; border-color: #2e6da4"
          )
        )
      )
    ),

    # Investor Profile Tab
    tabItem(
      tabName = "investor",

      fluidRow(

        # Investor Origin
        column(
          width = 6,
          box(
            title = "RQ2 : Sukuk Investor Profile",
            solidHeader = TRUE, status = "primary", width = NULL, height = "800px",
            selectInput(
              inputId = "origin_filter",
              label = "Filter by Investor Origin:",
              choices = c("All", "Local", "Foreign"),
              selected = "All",
              width = "100%"
            ),
            tags$hr(),
            tags$h5("Click on the bubble to display data based on investor type."),
            uiOutput("investor_bubble_chart_ui"),
            tags$hr(),
            tags$p("The majority of sukuk investors come from the 'Other' sector and individual investors, with financial institutions ranking third. The 'Other' category includes individuals and corporations that are not classified as primary or controlling entities. Notably, individual investors also represent one of the largest investor groups.")
          )
        ),

        # Investor Preferences
        column(
          width = 6,
          box(
            title = "Proportion Local vs. Foreign",
            solidHeader = TRUE, status = "info", width = NULL,
            plotlyOutput("origin_donut_chart", height = "200px")
          ),
          tabBox(
            id = "investor_details_tab", width = NULL, height = "500px",
            tabPanel(
              title = "Investment Trend",
              h4(textOutput("trend_title")),
              plotlyOutput("investment_trend_chart", height="400px")
            ),
            tabPanel(
              title = "Preference by Project Type",
              tags$h4(textOutput("project_pref_title")),
              plotlyOutput("project_pref_chart", height="300px"),
              tags$p('This tab displays sukuk preferences based on their project allocation. "Private sukuk" refers to issuances funded by the private sector or corporations. "Project-based sukuk" involves government sukuk used to finance state expenditures, often sold retail to fund specific projects. "GSS" stands for Green and Social Sukuk, which are dedicated to environmentally sustainable and social development projects.')
            ),
            tabPanel(
              title = "Preference by Akad Type",
              tags$h4(textOutput("akad_pref_title")),
              plotlyOutput("akad_pref_chart", height="200px"),
              tags$h5('This tab provides brief descriptions of various Islamic finance contracts:'),
              tags$ul(
                tags$li(tags$b('Ijarah:'),'Leasing agreement where rent is paid for using an asset.'),
                tags$li(tags$b('Istisna:'),'Contract for manufacturing goods, with options for advance or deferred payment.'),
                tags$li(tags$b('Konvensional:'),'Refers to non-Sharia-compliant, conventional finance methods.'),
                tags$li(tags$b('Mudharabah:'),'Profit-sharing partnership where one provides capital, and the other offers expertise.'),
                tags$li(tags$b('Musharakah:'),'Joint venture where partners share profits and losses.'),
                tags$li(tags$b('Wakalah:'),'Agency agreement where one acts as an agent for another.')
              )
            )
          )
        )
      )
    ),

    # Sukuk Allocation Tab
    tabItem(
      tabName = "allocation",

      # Definition and Overview
      fluidRow(

        # Explanations
        box(
          title = "RQ3 : Sukuk Allocation by Sector", status = "primary", width = 6, height = "550px", solidHeader = TRUE,
          tags$h5("This section explains how different types of sukuk are issued and allocated to specific sectors:"),
          tags$ul(
            tags$li(tags$b("SBSN (State Sharia Securities):"), "Issued by the Indonesian government to finance the national budget and infrastructure projects."),
            tags$li(tags$b("Corporate Sukuk (Private Sukuk):"), "Issued by private or state-owned companies for business expansion "),
            tags$li(tags$b("BI Sukuk (SUVBI):"), "Issued by Bank Indonesia as a Sharia-compliant instrument for monetary policy operations.")
          ),
          tags$br(),
          tags$h5(tags$b("Key Market Insights Covered in the Tabs:")),
          tags$p("This leads to the Fund Allocation tab, which details how issued sukuk are distributed across sectors to finance specific projects. The Impact (Value Trend) section shows the growth in sector-specific financing over time, while Contribution by Sector highlights the relative share of financing allocated to each sector."),
          tags$p(tags$b("The trend"), "indicates that government sukuk remains dominant, emphasizing its crucial role in funding national development. Its steady growth underscores Indonesia’s strategic focus on using sukuk to support ongoing progress."),
          selectInput(
            inputId = "sukuk_type",
            label = tags$h4("Select Sharia Security Type:"),
            choices = c("ALL", unique(filter(master_df, SECURITIES_TYPE == 'SUKUK')$SHARIA_SUKUK_TYPE)),
            selected = "ALL")
        ),

        # Sukuk Composition Chart
        box(
          title = "Overall Outstanding Sukuk Composition", status = "primary", width = 6, height = "550px", solidHeader = TRUE,
          plotlyOutput("sukuk_composition_chart")
        )
      ),

      # Triple Sub-Tabs
      fluidRow(

        # Tab Box for dynamic charts
        tabBox(
          title = "Detailed Analysis",
          id = "tabset1",
          width = 12,
          side = "right",
          selected = "Fund Allocation",
          tabPanel(
            title = "Contribution by Sector",
            fluidRow(
              column(
                width = 4,
                tags$p("The financing sectors through sukuk are substantial. The government ranks as the top issuer, indicating that sukuk are now widely used to fund various national projects. The second largest sector is the financial sector, typically involving Bank Indonesia to maintain monetary stability, as well as state-owned and private banks for their financing needs.")
              ),
              column(
                width = 8,
                plotlyOutput("contribution_chart")
              )
            )
          ),
          tabPanel(
            title = "Impact (Value Trend)",
            plotlyOutput("impact_chart")
          ),
          tabPanel(
            title = "Fund Allocation",
            plotlyOutput("allocation_chart")
          )
        )
      )
    ),



    # Future Outlook
    tabItem(
      tabName = "outlook",

      fluidRow(

        # Definition and Filter
        column(
          width = 5,
          box(
            title = "RQ4 : Projection of Sukuk Growth Over the Next Two Years", status = "primary", width = 12, height = "800px", solidHeader = TRUE,
            tags$p("This tab allows you to explore a time series projection of sukuk growth over the next two years. You can select the specific sukuk type to estimate, and customize the projection parameters—such as the trend-cycle window and seasonal window—based on your scenario."),
            tags$p("The projection utilizes STL decomposition and ARIMA modeling techniques to generate reliable forecasts."),
            tags$h5(tags$b("Future Outlook")),
            tags$p("Overall, sukuk is expected to continue growing across various segments. Project-based sukuk (government sukuk for national financing), corporate sukuk (private sector), sukuk foreign exchange (issued by Bank Indonesia), and Waqf sukuk (non-profit sukuk) are anticipated to increase. Meanwhile, retail sukuk (sold to individual investors) and GSS sukuk (green and social project sukuk) may experience fluctuations."),
            selectInput(
              inputId = "project_type",
              label = "Select Project Type:",
              choices = unique(future_outlook_data$PROJECT_BASE_TYPE),
              selected = "ALL PROJECT TYPE"
            ),
            sliderInput(
              inputId = "seasonal_window",
              label = "Seasonal Window:",
              min = 3,
              max = 21,
              value = 7,
              step = 2
            ),
            helpText("Seasonal window is the number of consecutive observation to use for estimating each value in seasonal component."),
            sliderInput(
              inputId = "trend_window",
              label = "Trend-cycle Window:",
              min = 5,
              max = 25,
              value = 11,
              step = 2
            ),
            helpText("Trend-cycle window is the number of consecutive observation to use for estimating the trend cycle.."),
            actionButton(
              inputId = "run_forecast",
              label = "Generate Forecast",
              icon = icon("chart-line"),
              width = "90%",
              style="margin-left: 15px;"
            )
          )
        ),

        # Value Box and Forecast Line Chart
        column(
          width = 7,
          fluidRow(
            valueBoxOutput("final_value_box", width = 6),
            valueBoxOutput("growth_box", width = 6)
          ),
          fluidRow(
            box(
              title = textOutput("projection_title"),
              solidHeader = TRUE, status = "primary", width = 12,
              withSpinner(plotlyOutput("projection_chart", height = "600px"))
            )
          )
        )
      )
    ),



    # Geospatial Analysis
    tabItem(
      tabName = "geospatial",

      # Strategic Impact & Investment Distribution
      fluidRow(
        box(
          title = "RQ 5 : Strategic Impact & Investment Distribution", width = 12,
          status = "primary", solidHeader = TRUE,
          tags$p("Islamic Government Securities (SBSN) funding is strategically allocated across key development sectors that support national priorities and sustainable growth. The allocation framework primarily channels resources through major ministries, with the largest shares directed to:"),
          tags$ul(
            tags$li(tags$strong("Ministry of Public Works and Housing:"), "For infrastructure development such as roads, bridges, and water resources."),
            tags$li(tags$strong("Ministry of Transportation:"), "For airports, ports, and railway infrastructure."),
            tags$li(tags$strong("Ministry of Religious Affairs:"), "For educational facilities and hajj accommodation upgrades.")
          ),
          tags$br(),
          tags$h4("Development Impact Analysis:"),
          tags$p("This strategic allocation enhances inter-regional connectivity, improves access to quality public services like education and healthcare, and supports initiatives in national resilience and digital transformation. Ultimately, it promotes economic equality and community welfare across Indonesia."),
        )
      ),

      # Geospatial Distribution of SBSN Projects in Indonesia (Source: GADM)
      fluidRow(
        box(
          title = "Geospatial Distribution of SBSN Projects in Indonesia (Source: GADM)",
          status = "primary", solidHeader = TRUE, width = 12,
          tags$h4("Interactive Features:"),
          tags$p("You can select specific project sectors to display relevant data. The map visualization shows sector allocations across regions."),
          selectInput(
            inputId = "sector_filter",
            label = NULL,
            choices = c("All Sectors", unique(sbsn_allocation$Sektor)),
            selected = "All Sectors"
          ),
          tags$hr(),
            tags$style("#indonesia_choropleth_map { background: #eaf4f8; }"),
            withSpinner(leafletOutput("indonesia_choropleth_map", height = "450px")),
          tags$hr(),
          tags$h4("Tabs Overview:"),
          tags$ul(
            tags$li(tags$strong("National Sector Allocation:"), "Displays the distribution of projects at the national level."),
            tags$li(tags$strong("Investment Analysis:"), "Focuses on regional allocations and investment impacts.")
          )
        )
      ),

      # Tab Overview
      fluidRow(
        box(
          title = "National Sector Allocation Summary",
          status = "primary", solidHeader = TRUE, width = 6,
          plotlyOutput("national_sector_barchart", height = "300px")
        ),
        box(
          title = textOutput("provincial_analysis_title"),
          status = "info", solidHeader = TRUE, width = 6,
          plotlyOutput("provincial_temporal_analysis", height = "300px")
        )
      )
    )
  )
)



# Combine the dashboard header, sidebar, and body to define the UI
ui <- dashboardPage(
  header,
  sidebar,
  body
)
