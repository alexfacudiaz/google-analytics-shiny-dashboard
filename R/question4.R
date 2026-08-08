# === Interrogante 4: concentración del gasto y geografía ===================

question4_server <- function(input, output) {

  top_paises <- reactive({
    cookies %>%
      filter(compro, gasto > 0) %>%
      group_by(pais) %>%
      summarise(gasto_total = sum(gasto), .groups = "drop") %>%
      slice_max(gasto_total, n = input$top_paises) %>%
      pull(pais)
  })

  output$grafico_geo <- renderPlot({
    if (input$vista_geo == "lorenz") {
      comp <- cookies %>%
        filter(gasto > 0) %>%
        group_by(ID) %>%
        summarise(gasto_total = sum(gasto), .groups = "drop") %>%
        arrange(desc(gasto_total)) %>%
        mutate(
          rank_pct = row_number() / n(),
          gasto_acum_pct = cumsum(gasto_total) / sum(gasto_total)
        )

      pct_top10 <- comp$gasto_acum_pct[which.min(abs(comp$rank_pct - 0.10))]
      pct_top20 <- comp$gasto_acum_pct[which.min(abs(comp$rank_pct - 0.20))]

      comp %>%
      ggplot() +
        aes(rank_pct, gasto_acum_pct) +
        geom_area(fill = azul, alpha = 0.4) +
        geom_line(color = azul, linewidth = 1) +
        geom_abline(
          slope = 1,
          intercept = 0,
          linetype = "dashed",
          color = "grey50"
        ) +
        geom_vline(
          xintercept = c(0.10, 0.20),
          linetype = "dotted",
          color = rojo
        ) +
        annotate(
          "text",
          x = 0.10,
          y = pct_top10 + 0.06,
          label = paste0("Top 10%\naporta ", fmt_pct(pct_top10)),
          size = 3.6,
          hjust = -0.05,
          color = rojo
        ) +
        annotate(
          "text",
          x = 0.20,
          y = pct_top20 + 0.06,
          label = paste0("Top 20%\naporta ", fmt_pct(pct_top20)),
          size = 3.6,
          hjust = -0.05,
          color = rojo
        ) +
        scale_x_continuous(labels = fmt_pct) +
        scale_y_continuous(labels = fmt_pct) +
        labs(
          title = "Concentración del gasto entre compradores",
          subtitle = "Curva de Lorenz: % acumulado de gasto vs % de compradores",
          x = "Compradores ordenados de mayor a menor gasto",
          y = "% acumulado del gasto total"
        ) +
        tema_app()
    }
    else if (input$vista_geo == "ranking") {
      cookies %>%
        filter(compro, gasto > 0, pais %in% top_paises()) %>%
        group_by(pais) %>%
        summarise(gasto_total = sum(gasto), .groups = "drop") %>%
        mutate(pais = fct_reorder(pais, gasto_total)) %>%
        ggplot() +
        aes(pais, gasto_total) +
        geom_col(fill = azul, width = 0.7) +
        geom_text(
          aes(label = fmt_dolar(gasto_total)),
          hjust = -0.1,
          size = 3.4
        ) +
        scale_y_continuous(labels = fmt_dolar) +
        coord_flip() +
        labs(
          title = paste0("Top ", input$top_paises, " países por gasto total"),
          x = NULL, y = "Gasto total acumulado"
        ) +
        tema_app()
    }
    else {
      perfil <- cookies %>%
        group_by(pais) %>%
        summarise(
          visitas = n(),
          compradores = sum(compro & gasto > 0),
          tasa_conv = compradores / visitas,
          ticket_medio = mean(gasto, na.rm = TRUE),
          gasto_total = sum(gasto, na.rm = TRUE),
          .groups = "drop"
        ) %>%
        slice_max(ticket_medio, n = input$top_paises)

      perfil %>%
      ggplot() +
        aes(tasa_conv, ticket_medio, size = gasto_total) +
        geom_point(alpha = 0.5, color = azul) +
        geom_text(
          data = perfil %>% slice_max(gasto_total, n = input$top_paises),
          aes(label = pais),
          size = 3.4,
          vjust = -1.1,
          color = "black"
        ) +
        scale_x_log10(labels = fmt_pct) +
        scale_y_continuous(labels = fmt_dolar) +
        scale_size_continuous(labels = fmt_dolar, name = "Gasto total") +
        labs(
          title = "Perfil de países según conversión y ticket medio",
          subtitle = paste0("Top ", input$top_paises, " con mayor ticket medio (eje x en escala logarítmica)"),
          x = "Tasa de conversión", y = "Ticket medio (USD)"
        ) +
        tema_app()
    }
  })

  # Tabla resumen
  output$tabla_geo <- renderDT({
    gasto_total_global <- sum(cookies$gasto, na.rm = TRUE)
    formatear_tabla_geo(
      cookies %>%
        filter(compro, gasto > 0, pais %in% top_paises()) %>%
        group_by(País = pais) %>%
        summarise(
          Compras = n(),
          `Compradores únicos` = n_distinct(ID),
          `Ticket medio` = mean(gasto),
          `Ticket mediano` = median(gasto),
          `Gasto total` = sum(gasto),
          `% del gasto total` = sum(gasto) / gasto_total_global,
          .groups = "drop"
        ) %>%
        arrange(desc(`Gasto total`))
    )
  })
}