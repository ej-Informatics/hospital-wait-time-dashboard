# ============================================================================
# 02_create_charts.R
# PROJECT: Hospital Wait Time Analysis
# PURPOSE: Create visualizations from wait time data
# ============================================================================

# Load libraries
library(DBI)
library(RSQLite)
library(tidyverse)
library(ggplot2)

cat("✅ Packages loaded\n")

# Connect to database
con <- dbConnect(SQLite(), "data/hospital_wait_times.db")

# Get data
visits_data <- dbGetQuery(con, "SELECT * FROM visits")
patients_data <- dbGetQuery(con, "SELECT * FROM patients")

dbDisconnect(con)

# Merge data
combined_data <- visits_data %>%
  left_join(patients_data, by = "patient_id")

cat("✅ Data loaded:", nrow(combined_data), "visits\n")

# CHART 1: Average wait time by department
chart1 <- combined_data %>%
  group_by(department) %>%
  summarise(avg_wait = mean(wait_time_min)) %>%
  ggplot(aes(x = department, y = avg_wait, fill = department)) +
  geom_bar(stat = "identity") +
  labs(title = "Average Wait Time by Department",
       x = "Department", y = "Average Wait (minutes)") +
  theme_minimal() +
  theme(legend.position = "none")

# CHART 2: Distribution of wait times
chart2 <- ggplot(combined_data, aes(x = wait_time_min, fill = department)) +
  geom_histogram(bins = 30, alpha = 0.6) +
  labs(title = "Distribution of Wait Times",
       x = "Wait Time (minutes)", y = "Count") +
  theme_minimal() +
  facet_wrap(~department, scales = "free_y")

# CHART 3: Boxplot by department
chart3 <- ggplot(combined_data, aes(x = department, y = wait_time_min, fill = department)) +
  geom_boxplot() +
  labs(title = "Wait Time Distribution by Department",
       x = "Department", y = "Wait Time (minutes)") +
  theme_minimal() +
  theme(legend.position = "none")

# Display charts
print(chart1)
print(chart2)
print(chart3)

# Save charts
ggsave("outputs/avg_wait_by_department.png", chart1, width = 8, height = 5)
ggsave("outputs/wait_time_distribution.png", chart2, width = 10, height = 6)
ggsave("outputs/wait_time_boxplot.png", chart3, width = 8, height = 5)

cat("\n✅ Charts saved to outputs/ folder\n")
cat("   - avg_wait_by_department.png\n")
cat("   - wait_time_distribution.png\n")
cat("   - wait_time_boxplot.png\n")

