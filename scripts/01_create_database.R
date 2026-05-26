
# ============================================================================
# 01_create_database.R
# PROJECT: Hospital Wait Time Analysis
# PURPOSE: Create synthetic patient wait time database
# ============================================================================

# Load packages
library(DBI)
library(RSQLite)
library(tidyverse)
library(lubridate)

cat("✅ Packages loaded successfully\n")

# Set seed for reproducibility
set.seed(2024)

# Create patients table (500 patients)
cat("\n📊 Creating patients table...\n")

patients <- tibble(
  patient_id = 1:500,
  age = sample(18:90, 500, replace = TRUE),
  gender = sample(c("Female", "Male"), 500, replace = TRUE),
  county = sample(c("Dublin", "Cork", "Galway", "Limerick", "Other"), 
                  500, replace = TRUE)
)

cat("   Created", nrow(patients), "patients\n")

# Create visits table (2,000 visits)
cat("\n📊 Creating visits table with wait times...\n")

visits <- tibble(
  visit_id = 1:2000,
  patient_id = sample(1:500, 2000, replace = TRUE),
  visit_date = sample(seq(as.Date("2024-01-01"), 
                          as.Date("2024-12-31"), 
                          by = "day"), 
                      2000, replace = TRUE),
  department = sample(c("Emergency", "Outpatient", "GP Referral"), 
                      2000, replace = TRUE,
                      prob = c(0.4, 0.4, 0.2)),
  wait_time_min = case_when(
    department == "Emergency" ~ round(rnorm(2000, 120, 60)),
    department == "Outpatient" ~ round(rnorm(2000, 45, 30)),
    department == "GP Referral" ~ round(rnorm(2000, 15, 10))
  )
)

# Make sure no negative wait times
visits$wait_time_min <- pmax(0, visits$wait_time_min)

cat("   Created", nrow(visits), "visits\n")
cat("   Average wait time:", round(mean(visits$wait_time_min)), "minutes\n")

# Save to database
cat("\n💾 Saving to database...\n")

con <- dbConnect(SQLite(), "data/hospital_wait_times.db")

dbWriteTable(con, "patients", patients, overwrite = TRUE)
dbWriteTable(con, "visits", visits, overwrite = TRUE)

dbExecute(con, "CREATE INDEX IF NOT EXISTS idx_patient ON visits(patient_id)")
dbExecute(con, "CREATE INDEX IF NOT EXISTS idx_date ON visits(visit_date)")

dbDisconnect(con)

cat("✅ Database saved to: data/hospital_wait_times.db\n")

# Verify
cat("\n📋 VERIFICATION:\n")
cat("   Database file exists:", file.exists("data/hospital_wait_times.db"), "\n")

con <- dbConnect(SQLite(), "data/hospital_wait_times.db")
patient_count <- dbGetQuery(con, "SELECT COUNT(*) FROM patients")
visit_count <- dbGetQuery(con, "SELECT COUNT(*) FROM visits")
dbDisconnect(con)

cat("   Patients table:", patient_count[1,1], "rows\n")
cat("   Visits table:", visit_count[1,1], "rows\n")

cat("\n🎉 DATABASE CREATION COMPLETE!\n")


getwd()
setwd("C:/Users/user/Desktop")

setwd("C:/Users/user/Desktop")


list.files("wait_time_analysis")

list.files("wait_time_analysis/data")


list.files("wait_time_analysis/app")

runApp("C:/Users/user/Desktop/wait_time_analysis/app/app_fixed.R")

library(shiny)
runApp("C:/Users/user/Desktop/wait_time_analysis/app/app_fixed.R")
