# === Datos y configuración ===================================================

library(shiny)
library(bslib)
library(bsicons)
library(dplyr)
library(tidyr)
library(ggplot2)
library(readr)
library(lubridate)
library(scales)
library(forcats)
library(DT)

cookies <- read_tsv("cookies.txt", show_col_types = FALSE)

map_dia_semana <- c(
  "1" = "Lunes",
  "2" = "Martes",
  "3" = "Miércoles",
  "4" = "Jueves",
  "5" = "Viernes",
  "6" = "Sábado",
  "7" = "Domingo"
)

# Orden de los días, usado para ordenar gráficos y tablas
orden_dias <- c(
  "Lunes",
  "Martes",
  "Miércoles",
  "Jueves",
  "Viernes",
  "Sábado",
  "Domingo"
)

cookies <- cookies %>%
  mutate(
    fecha = as.Date(as.character(fecha), format = "%Y%m%d"),
    dia_semana = factor(
      map_dia_semana[as.character(wday(fecha, week_start = 1))],
      levels = orden_dias
    ),
    compro = !is.na(gasto)
  )

# Paleta de colores (los cuatro colores de Google)
rojo <- "#FD4948"
verde <- "#1EBC54"
azul <- "#3486FE"
amarillo <- "#FFCF0F"

gris <- "#F8F9FA"

fecha_min <- min(cookies$fecha, na.rm = TRUE)
fecha_max <- max(cookies$fecha, na.rm = TRUE)
dispositivos <- sort(unique(cookies$dispositivo))

# Formateadores de números (1234567.89 -> 1.234.567,89)
fmt_n       <- label_number(big.mark = ".", decimal.mark = ",", accuracy = 1)
fmt_dolar   <- label_dollar(big.mark = ".", decimal.mark = ",", accuracy = 1)
fmt_dolar_2 <- label_dollar(big.mark = ".", decimal.mark = ",", accuracy = 0.01)
fmt_pct     <- label_percent(big.mark = ".", decimal.mark = ",", accuracy = 0.1)