# === Interrogante 2: eficiencia de navegación ================================

question2_server <- function(input, output) {

  datos_nav <- reactive({
    if (input$disp_nav == "Todos") cookies
    else cookies %>% filter(dispositivo == input$disp_nav)
  })

  output$grafico_dispersion <- renderPlot({
    df <- datos_nav() %>% filter(!is.na(gasto))

    g <- ggplot(df, aes(paginas, gasto)) +
      geom_jitter(alpha = 0.3, size = 1.2, color = azul) +
      labs(
        title = "Páginas navegadas vs gasto",
        x = "Páginas navegadas",
        y = if (input$log_nav) "Gasto (escala log.)" else "Gasto (USD)"
      ) +
      tema_app()

    if (input$log_nav) g + scale_y_log10(labels = fmt_dolar)
    else g + scale_y_continuous(labels = fmt_dolar)
  })

  output$grafico_boxplot <- renderPlot({
    df <- datos_nav() %>%
      mutate(grupo = if_else(compro, "Hubo compra", "No hubo compra"))

    g <- ggplot(df, aes(grupo, paginas, fill = grupo)) +
      geom_boxplot(width = 0.6, outlier.alpha = 0.2, show.legend = FALSE) +
      scale_fill_manual(values = c("Hubo compra" = azul,
                                   "No hubo compra" = rojo)) +
      labs(title = "Páginas navegadas según compra",
           x = NULL, y = "Páginas navegadas") +
      tema_app()

    if (input$log_nav) g + scale_y_log10() else g
  })
}