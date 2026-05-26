
# ============================================================================
# app.R - Hospital Wait Time Dashboard (FIXED VERSION)
# ============================================================================

library(shiny)
library(DBI)
library(RSQLite)
library(tidyverse)
library(ggplot2)

# Get the correct path to database (works from anywhere)
db_path <- file.path(getwd(), "data", "hospital_wait_times.db")

# Connect to database function
get_data <- function() {
  con <- dbConnect(SQLite(), db_path)
  visits <- dbGetQuery(con, "SELECT * FROM visits")
  patients <- dbGetQuery(con, "SELECT * FROM patients")
  dbDisconnect(con)
  
  visits %>%
    left_join(patients, by = "patient_id")
}

# User Interface
ui <- fluidPage(
  titlePanel("🏥 Hospital Wait Time Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      h3("Filters"),
      selectInput("dept_filter", 
                  "Select Department:",
                  choices = c("All", "Emergency", "Outpatient", "GP Referral"),
                  selected = "All"),
      
      sliderInput("age_filter",
                  "Patient Age Range:",
                  min = 18, max = 90, value = c(18, 90)),
      
      hr(),
      h4("Key Insights"),
      textOutput("avg_wait_text"),
      br(),
      textOutput("total_visits_text")
    ),
    
    mainPanel(
      tabsetPanel(
        tabPanel("📊 Wait Time Analysis", 
                 plotOutput("wait_plot", height = "400px"),
                 br(),
                 plotOutput("boxplot", height = "400px")),
        
        tabPanel("📈 Department Breakdown",
                 plotOutput("dept_plot", height = "500px"))
      )
    )
  )
)

# Server logic
server <- function(input, output) {
  
  # Reactive data (updates when filters change)
  filtered_data <- reactive({
    req(file.exists(db_path))
    
    data <- get_data()
    
    # Filter by department
    if(input$dept_filter != "All") {
      data <- data %>% filter(department == input$dept_filter)
    }
    
    # Filter by age
    data <- data %>% filter(age >= input$age_filter[1],
                            age <= input$age_filter[2])
    
    data
  })
  
  # Summary text - average wait
  output$avg_wait_text <- renderText({
    data <- filtered_data()
    avg_wait <- round(mean(data$wait_time_min), 0)
    paste("📊 Average Wait Time:", avg_wait, "minutes")
  })
  
  # Summary text - total visits
  output$total_visits_text <- renderText({
    data <- filtered_data()
    total <- nrow(data)
    paste("📋 Total Visits:", total)
  })
  
  # Bar chart - average wait by department
  output$wait_plot <- renderPlot({
    data <- filtered_data()
    
    data %>%
      group_by(department) %>%
      summarise(avg_wait = mean(wait_time_min)) %>%
      ggplot(aes(x = department, y = avg_wait, fill = department)) +
      geom_bar(stat = "identity") +
      labs(title = "Average Wait Time by Department",
           x = "", y = "Wait Time (minutes)") +
      theme_minimal() +
      theme(legend.position = "none")
  })
  
  # Boxplot - distribution by department
  output$boxplot <- renderPlot({
    data <- filtered_data()
    
    ggplot(data, aes(x = department, y = wait_time_min, fill = department)) +
      geom_boxplot() +
      labs(title = "Wait Time Distribution",
           x = "", y = "Wait Time (minutes)") +
      theme_minimal() +
      theme(legend.position = "none")
  })
  
  # Department breakdown pie chart
  output$dept_plot <- renderPlot({
    data <- filtered_data()
    
    data %>%
      group_by(department) %>%
      summarise(count = n()) %>%
      ggplot(aes(x = "", y = count, fill = department)) +
      geom_bar(stat = "identity", width = 1) +
      coord_polar("y", start = 0) +
      labs(title = "Visits by Department") +
      theme_void() +
      theme(legend.position = "bottom")
  })
}

# Run the app
shinyApp(ui = ui, server = server)

