# === Funciones auxiliares ====================================================

tema_app <- function() {
  theme_minimal(base_size = 13) +
    theme(
      plot.title = element_text(
        size = 18,
        face = "bold",
        color = "black"
      ),
      plot.subtitle = element_text(
        size = 12,
        color = "grey40"
      ),
      legend.position = "bottom",
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank(),
      axis.title = element_text(face = "bold"),
      axis.text = element_text(color = "#333333")
    )
}

formatear_tabla_dia <- function(df) {
  df %>%
    datatable(
      rownames = FALSE,
      options = list(dom = "t", pageLength = 7)
    ) %>%
    formatRound("Visitas", digits = 0, mark = ".", dec.mark = ",") %>%
    formatPercentage(c("% del total", "Tasa de conversión"), digits = 1, mark = ".", dec.mark = ",") %>%
    formatCurrency("Gasto total", currency = "$", digits = 0, mark = ".", dec.mark = ",") %>%
    formatCurrency("Gasto medio", currency = "$", digits = 2, mark = ".", dec.mark = ",")
}

formatear_tabla_recurrencia <- function(df) {
  df %>%
    datatable(
      rownames = FALSE,
      width = "100%",
      options = list(
        dom = "t",
        pageLength = 6,
        scrollX = TRUE,
        autoWidth = FALSE
      )
    ) %>%
    formatRound("Usuarios", digits = 0, mark = ".", dec.mark = ",") %>%
    formatPercentage(c("% del total", "Tasa de compra"), digits = 1, mark = ".", dec.mark = ",") %>%
    formatCurrency(
      c("Gasto mediano (compradores)", "Gasto promedio (compradores)"),
      currency = "$", digits = 2, mark = ".", dec.mark = ","
    ) %>%
    formatCurrency(
      "Gasto total aportado",
      currency = "$", digits = 0, mark = ".", dec.mark = ","
    )
}

formatear_tabla_geo <- function(df) {
  df %>%
    datatable(
      rownames = FALSE,
      width = "100%",
      options = list(
        dom = "t",
        pageLength = 15,
        scrollX = TRUE,
        autoWidth = FALSE
      )
    ) %>%
    formatRound(c("Compras", "Compradores únicos"), digits = 0, mark = ".", dec.mark = ",") %>%
    formatCurrency(c("Ticket medio", "Ticket mediano"), currency = "$", digits = 2, mark = ".", dec.mark = ",") %>%
    formatCurrency("Gasto total", currency = "$", digits = 0, mark = ".", dec.mark = ",") %>%
    formatPercentage("% del gasto total", digits = 1, mark = ".", dec.mark = ",")
}