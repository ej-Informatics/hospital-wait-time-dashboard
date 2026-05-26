
library(shiny)
library(DBI)
library(RSQLite)
library(tidyverse)
library(ggplot2)

# HARDCODED PATH - CHANGE THIS IF NEEDED
DB_PATH <- "C:/Users/user/Desktop/wait_time_analysis/data/hospital_wait_times.db"

get_data <- function() {
  con <- dbConnect(SQLite(), DB_PATH)
  visits <- dbGetQuery(con, "SELECT * FROM visits")
  patients <- dbGetQuery(con, "SELECT * FROM patients")
  dbDisconnect(con)
  visits %>% left_join(patients, by = "patient_id")
}

ui <- fluidPage(
  titlePanel("🏥 Hospital Wait Time Dashboard"),
  sidebarLayout(
    sidebarPanel(
      selectInput("dept_filter", "Department:", 
                  choices = c("All", "Emergency", "Outpatient", "GP Referral")),
      sliderInput("age_filter", "Age Range:", 18, 90, c(18, 90)),
      h4("Stats"),
      textOutput("avg_wait"),
      textOutput("total_visits")
    ),
    mainPanel(
      plotOutput("barplot", height = "400px"),
      plotOutput("boxplot", height = "400px")
    )
  )
)

server <- function(input, output) {
  data_reactive <- reactive({
    data <- get_data()
    if(input$dept_filter != "All") 
      data <- data %>% filter(department == input$dept_filter)
    data <- data %>% filter(age >= input$age_filter[1], age <= input$age_filter[2])
    data
  })
  
  output$avg_wait <- renderText({
    d <- data_reactive()
    paste("Avg Wait:", round(mean(d$wait_time_min)), "minutes")
  })
  
  output$total_visits <- renderText({
    paste("Total Visits:", nrow(data_reactive()))
  })
  
  output$barplot <- renderPlot({
    data_reactive() %>%
      group_by(department) %>%
      summarise(avg = mean(wait_time_min)) %>%
      ggplot(aes(x = department, y = avg, fill = department)) +
      geom_bar(stat = "identity") + theme_minimal() + theme(legend.position = "none") +
      labs(title = "Average Wait Time by Department", y = "Minutes")
  })
  
  output$boxplot <- renderPlot({
    ggplot(data_reactive(), aes(x = department, y = wait_time_min, fill = department)) +
      geom_boxplot() + theme_minimal() + theme(legend.position = "none") +
      labs(title = "Wait Time Distribution", y = "Minutes")
  })
}

shinyApp(ui, server)

