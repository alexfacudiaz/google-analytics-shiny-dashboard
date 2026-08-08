# Google Analytics Shiny Dashboard

Interactive web dashboard for exploratory analysis of Google Analytics data from an e-commerce website.

**[Live Demo](https://alexfd.shinyapps.io/aed2026_tp3/)**

## Overview

This project is an interactive dashboard developed with **R and Shiny** for exploring user behavior and purchasing activity in an e-commerce website.

The analysis is based on Google Analytics data from the first semester of 2017. The dashboard combines data processing, interactive controls, statistical summaries, and data visualizations to investigate different aspects of website traffic and customer behavior.

The project was originally developed as **Practical Assignment 3 for the Exploratory Data Analysis course** at the Facultad de Ciencias Económicas y Estadística, Universidad Nacional de Rosario (UNR) *(Faculty of Economic and Statistical Sciences, National University of Rosario)*.

## Research Questions

The dashboard explores four main questions:

1. **Weekly behavior**  
   How do visits, spending, and conversion rates vary throughout the week?

2. **Navigation efficiency**  
   Is there a relationship between the number of pages visited and the amount spent? Do purchasing visitors navigate differently from non-purchasing visitors?

3. **Returning visitors**  
   How does purchasing behavior change according to the number of visits made by a user?

4. **Spending concentration and geography**  
   How concentrated is the total spending among customers, and which countries contribute the most revenue?

## Features

- Interactive filtering by date and device
- Dynamic KPIs
- Interactive data visualizations
- Multiple analytical views
- Summary tables
- Conversion and spending analysis
- Customer recurrence analysis
- Geographic spending analysis
- Lorenz curve for spending concentration
- Logarithmic scales where appropriate

## Technologies

- **R**
- **Shiny**
- **ggplot2**
- **dplyr**
- **tidyr**
- **DT**
- **bslib**
- **readr**
- **lubridate**
- **scales**
- **forcats**

## Project Structure

```text
google-analytics-shiny-dashboard/
│
├── app.R
│
├── R/
│   ├── data.R
│   ├── helpers.R
│   ├── question1.R
│   ├── question2.R
│   ├── question3.R
│   └── question4.R
│
├── www/
│   └── styles.css
│
├── TP3.Rproj
├── TP3.pdf
├── .gitignore
└── README.md
```

### Architecture

The application is organized into several modules:

- `app.R` — application entry point, UI definition, and server orchestration.
- `data.R` — data loading, preprocessing, configuration, and formatting functions.
- `helpers.R` — reusable functions for charts, tables, and formatting.
- `question1.R` — weekly behavior analysis.
- `question2.R` — navigation efficiency analysis.
- `question3.R` — returning visitor analysis.
- `question4.R` — spending concentration and geographic analysis.
- `www/styles.css` — custom application styling.

Each analytical section is implemented as an independent server function, keeping the application logic modular and easier to maintain.

## Running Locally

Clone the repository:

```bash
git clone https://github.com/alexfacudiaz/google-analytics-shiny-dashboard.git
cd google-analytics-shiny-dashboard
```

Install the required R packages:

```r
install.packages(c(
  "shiny",
  "bslib",
  "bsicons",
  "dplyr",
  "tidyr",
  "ggplot2",
  "readr",
  "lubridate",
  "scales",
  "forcats",
  "DT"
))
```

The application can then be launched from RStudio by opening `TP3.Rproj` and running `app.R`.

> **Note:** The original dataset is not currently included in this repository. Its publication and redistribution are pending confirmation from the course instructor.

## Live Demo

The deployed application is available at:

**[Open the Shiny Dashboard](https://alexfd.shinyapps.io/aed2026_tp3/)**

## Academic Context

This project was developed as part of **Practical Assignment 3 (TP3)** for the **Exploratory Data Analysis** course at the Facultad de Ciencias Económicas y Estadística, Universidad Nacional de Rosario (UNR) *(Faculty of Economic and Statistical Sciences, National University of Rosario)*, Argentina.

The dashboard builds upon the research questions developed during the previous practical assignment and focuses on exploratory analysis, interactive visualization, and communication of findings.

## Authors

**Alex Diaz**  
**Valentín Dalmau**

Universidad Nacional de Rosario — Facultad de Ciencias Económicas y Estadística  
Argentina - 2026