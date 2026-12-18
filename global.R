
# ---- Load the needed libraries -----------------------------------------------

# Explicit library calls let rsconnect detect the packages during deployment.
library(shiny)
library(shinydashboard)
library(plotly)
library(tidyverse)
library(shinycssloaders)
library(RColorBrewer)
library(forecast)
library(this.path)
library(packcircles)
library(sf)
library(leaflet)
library(htmltools)

# --- Set working directory to the current file path (if running via source) ---

cur_dir <- dirname(this.path())
if (dir.exists(cur_dir)) {
  setwd(cur_dir)
  cat("Working directory set to:", getwd(), "\n")
} else {
  warning("Directory does not exist:", cur_dir)
}



# --------- Load helpers & modules ---------------------------------------------
source("R/utils-format.R",   local = FALSE)   # Helper functions
source("R/data-prep.R",      local = FALSE)   # Preparing the dataset
