# === Interrogante 3: el visitante que regresa ==============================

question3_server <- function(input, output) {
  
  visitas_por_usuario <- reactive({
    cookies %>%
      group_by(ID) %>%
      summarise(
        n_visitas = n(),
        gasto_total = sum(gasto, na.rm = TRUE),
        compro = any(compro),
        .groups = "drop"
      ) %>%
      mutate(
        categoria = case_when(
          n_visitas == 1 ~ "1 visita",
          n_visitas == 2 ~ "2 visitas",
          n_visitas == 3 ~ "3 visitas",
          n_visitas %in% 4:5 ~ "4-5 visitas",
          n_visitas %in% 6:10 ~ "6-10 visitas",
          TRUE ~ "Más de 10"
        ),
        categoria = factor(
          categoria,
          levels = c(
            "1 visita",
            "2 visitas",
            "3 visitas",
            "4-5 visitas",
            "6-10 visitas",
            "Más de 10"
          )
        )
      )
  })

  output$grafico_recurrencia <- renderPlot({
    vpu <- visitas_por_usuario()

    if (input$metrica_rec == "usuarios") {
      vpu %>%
        count(categoria) %>%
        mutate(porc = n / sum(n)) %>%
        ggplot() +
        aes(categoria, porc) +
        geom_col(fill = azul, width = 0.7) +
        geom_text(
          aes(label = fmt_pct(porc)),
          vjust = -0.4,
          size = 4
        ) +
        scale_y_continuous(labels = fmt_pct) +
        labs(
          title = "Distribución de usuarios según cantidad de visitas",
          x = "Cantidad de visitas al sitio", y = "Porcentaje de usuarios"
        ) +
        tema_app()

    }
    else if (input$metrica_rec == "conversion") {
      vpu %>%
        group_by(categoria) %>%
        summarise(tasa = mean(compro), .groups = "drop") %>%
        ggplot() +
        aes(categoria, tasa) +
        geom_col(fill = verde, width = 0.7) +
        geom_text(
          aes(label = fmt_pct(tasa)),
          vjust = -0.4,
          size = 4
        ) +
        scale_y_continuous(labels = fmt_pct) +
        labs(
          title = "Porcentaje de usuarios que compraron al menos una vez",
          subtitle = "según cantidad total de visitas al sitio",
          x = "Cantidad de visitas al sitio", y = "Porcentaje de compradores"
        ) +
        tema_app()
    }
    else {
      vpu %>%
        filter(compro) %>%
        ggplot() +
        aes(categoria, gasto_total, fill = categoria) +
        geom_boxplot(outlier.alpha = 0.3, show.legend = FALSE) +
        scale_y_log10(labels = fmt_dolar) +
        scale_fill_brewer(palette = "Blues") +
        labs(
          title = "Gasto total acumulado por usuario comprador",
          subtitle = "según cantidad de visitas al sitio (escala logarítmica)",
          x = "Cantidad de visitas al sitio", y = "Gasto total acumulado"
        ) +
        tema_app()
    }
  })

  # Tabla resumen
  output$tabla_rec <- renderDT({
    vpu <- visitas_por_usuario()
    total <- nrow(vpu)
    formatear_tabla_recurrencia(
      vpu %>%
        group_by(`Visitas al sitio` = categoria) %>%
        summarise(
          Usuarios = n(),
          `% del total` = n() / total,
          `Tasa de compra` = mean(compro),
          `Gasto mediano (compradores)` = median(gasto_total[compro]),
          `Gasto promedio (compradores)` = mean(gasto_total[compro]),
          `Gasto total aportado` = sum(gasto_total),
          .groups = "drop"
        ) %>%
        arrange(`Visitas al sitio`)
    )
  })
}