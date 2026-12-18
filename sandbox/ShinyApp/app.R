### load packages ----
library(shiny)
library(bslib)

### define UI ----
ui <- page_sidebar(
  title = "My App Title",
  sidebar = sidebar(
    ### inputs will go here
    "Sidebar widgets will go here"
  ),
  ### outputs will go here
  "Output plots will go here"
)

### define server ----
server <- function(input, output) {
  ### computations will go here
}

### launch the app ----
shinyApp(ui = ui, server = server)
