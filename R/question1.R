# === Interrogante 1: comportamiento semanal ================================

question1_server <- function(input, output) {
  
  datos_dia <- reactive({
    req(input$fechas_dia, input$disp_dia)
    cookies %>%
      filter(
        dispositivo %in% input$disp_dia,
        fecha >= input$fechas_dia[1],
        fecha <= input$fechas_dia[2]
      )
  })

  # Indicadores principales
  output$kpi_visitas <- renderText({
  nrow(datos_dia()) %>%
      fmt_n()
  })

  output$kpi_gasto_total <- renderText({
  sum(datos_dia()$gasto, na.rm = TRUE) %>%
      fmt_dolar()
  })

  output$kpi_gasto_promedio <- renderText({
  mean(datos_dia()$gasto, na.rm = TRUE) %>%
      fmt_dolar_2()
  })

  output$kpi_tasa <- renderText({
  df <- datos_dia() %>%
      mutate(
      compro = !is.na(gasto)
      )
  mean(df$compro) %>%
      fmt_pct()
  })

  output$grafico_dia <- renderPlot({
  resumen <- datos_dia() %>%
      group_by(dia_semana) %>%
      summarise(
      visitas    = n(),
      total      = sum(gasto, na.rm = TRUE),
      gasto      = mean(gasto, na.rm = TRUE),
      conversion = mean(compro),
      .groups = "drop"
      )

  if (input$metrica_dia == "visitas") {
      resumen %>%
      ggplot() +
      aes(x = factor(dia_semana, map_dia_semana), y = visitas) +
      geom_col(fill = azul, width = 0.7) +
      labs(
          title = "Distribución de visitas por día de la semana",
          x = NULL, y = "Visitas"
      ) +
      scale_y_continuous(
          labels = fmt_n
      ) +
      tema_app()
  }
  else if (input$metrica_dia == "total") {
      resumen %>%
      ggplot() +
      aes(x = factor(dia_semana, map_dia_semana), y = total) +
      geom_col(fill = verde, width = 0.7) +
      labs(
          title = "Gasto total por día de la semana",
          x = NULL, y = "Gasto total (USD)"
      ) +
      scale_y_continuous(
          labels = fmt_dolar
      ) +
      tema_app()
  }
  else if (input$metrica_dia == "gasto") {
      resumen %>%
      ggplot() +
      aes(x = factor(dia_semana, map_dia_semana), y = gasto) +
      geom_col(fill = amarillo, width = 0.7) +
      labs(
          title = "Gasto promedio por día de la semana",
          x = NULL, y = "Gasto promedio (USD)"
      ) +
      scale_y_continuous(
          labels = fmt_dolar
      ) +
      tema_app()
  }
  else {
      resumen %>%
      ggplot() +
      aes(x = factor(dia_semana, map_dia_semana), y = conversion) +
      geom_col(fill = rojo, width = 0.7) +
      labs(
          title = "Tasa de conversión por día de la semana",
          x = NULL, y = "Tasa de conversión"
      ) +
      scale_y_continuous(
          labels = fmt_pct
      ) +
      tema_app()
  }
  })

  # Tabla resumen
  output$tabla_dia <- renderDT({
  df <- datos_dia()
  req(nrow(df) > 0)
  formatear_tabla_dia(
      df %>%
      group_by(Día = dia_semana) %>%
      summarise(
          Visitas = n(),
          `% del total` = n() / nrow(df),
          `Gasto total` = sum(gasto, na.rm = TRUE),
          `Gasto medio` = mean(gasto, na.rm = TRUE),
          `Tasa de conversión` = mean(compro),
          .groups = "drop"
      ) %>%
      arrange(factor(Día, map_dia_semana))
  )
  })
}