# =================================================================
# MAIN APPLICATION - Indonesian Sukuk Dashboard Launcher
# =================================================================
# Run this file to start the dashboard application
# =================================================================

# Source all component files
source("global.R")
source("ui.R")
source("server.R")

# Launch the application
shinyApp(ui = ui, server = server)
