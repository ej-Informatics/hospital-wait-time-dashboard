# 🏥 Hospital Wait Time Dashboard

**An interactive R/Shiny dashboard for analyzing hospital wait times by department and patient age.**

## Features
- Filter by department (Emergency, Outpatient, GP Referral)
- Filter by age range
- View average wait times and distributions
- Interactive charts update in real-time

## Run this dashboard
```r
library(shiny)
runApp("app/app_fixed.R")
```

## Files
- `app/app_fixed.R` - Main dashboard
- `scripts/01_create_database.R` - Creates synthetic data
- `scripts/02_create_charts.R` - Generates static charts

## Technologies
R • Shiny • SQLite • ggplot2 • dplyr

---
*First GitHub project - built 2026*
