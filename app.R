# === Datos y configuración ===================================================

source("R/data.R")

# === Interfaz de usuario =====================================================

ui <- page_navbar(
  title = "Análisis · shop.merch.google",
  collapsible = TRUE,
  theme = bs_theme(
    version = 5,
    bootswatch = "flatly",
    primary = azul,
    success = verde,
    warning = amarillo,
    danger = rojo,
    bg = "#FFFFFF",
    fg = "#222222",
    base_font = font_google("Roboto")
  ),
  
  fillable = FALSE,

  # Header y carga del CSS
  header = tags$head(
    tags$link(
      rel = "stylesheet",
      type = "text/css",
      href = "styles.css"
    )
  ),

  # Footer
  footer = div(
    class = "footer-app",
    
    hr(),
    
    div(
      class = "container",
      
      p(strong("Trabajo Práctico N°3 - Análisis Exploratorio de Datos")),
      
      p("Autores: Alex Diaz, Valentín Dalmau"),
      
      p(
        "Fuente: ",
        tags$a(
          href = "https://shop.merch.google/",
          "shop.merch.google",
          target = "_blank"
        )
      ),
      
      p("UNR FCEyE 2026")
    )
  ),

  # === Pagina inicio =========================================================
  nav_panel(
    title = "Inicio",
    icon = icon("house"),
    
    div(
      class = "container",
      style = "max-width: 900px; margin-top: 25px;",
      
      h2("Análisis exploratorio del sitio shop.merch.google"),
      
      p(
        class = "lead",
        "Datos de Google Analytics correspondientes al primer semestre de 2017."
      ),
      
      hr(),
      
      p(
        "Esta aplicación presenta un análisis exploratorio de la tienda online
        de merchandising de Google (shop.merch.google), construido a partir de
        los registros de navegación de Google Analytics del primer semestre de
        2017. Cada fila de la base representa una visita al sitio e incluye la
        fecha, un identificador de usuario, el país de origen, el dispositivo
        utilizado, la cantidad de páginas navegadas y el gasto realizado (cuando
        la visita derivó en una compra)."
      ),
      
      p(
        "El recorrido se organiza en torno a cuatro interrogantes que retoman
        los ejes trabajados en el Trabajo Práctico N° 2. Cada sección incorpora
        elementos interactivos que permiten al usuario filtrar registros,
        seleccionar variables, delimitar fechas o ajustar el nivel de detalle de
        las visualizaciones, de manera de explorar los datos desde distintos
        ángulos."
      ),
      
      tags$ul(
        tags$li(
          strong("Comportamiento según el día de la semana: "),
          "cómo varían el tráfico, el gasto y la conversión a lo largo de la
          semana."
        ),
        
        tags$li(
          strong("Eficiencia de navegación: "),
          "relación entre las páginas navegadas, el gasto y el dispositivo."
        ),
        
        tags$li(
          strong("El visitante que regresa: "),
          "comportamiento de los usuarios recurrentes frente a los ocasionales."
        ),
        
        tags$li(
          strong("Concentración del gasto y perfil geográfico: "),
          "qué tan repartido está el gasto y de qué países provienen los
          ingresos."
        )
      ),
      
      hr(),
      
      p(
        class = "text-muted",
        sprintf(
          "Período analizado: %s al %s · %s visitas registradas.",
          format(fecha_min, "%d/%m/%Y"),
          format(fecha_max, "%d/%m/%Y"),
          format(nrow(cookies), big.mark = ".", decimal.mark = ",")
        )
      )
    )
  ),

  # === Interrogante 1: comportamiento semanal ================================
  nav_panel(
    title = "Día de la semana",
    icon = icon("calendar-week"),
    
    layout_sidebar(
      sidebar = sidebar(
        title = "Controles",
        width = 300,
        
        radioButtons(
          "metrica_dia",
          "Métrica a visualizar:",
          choices = c(
            "Visitas" = "visitas",
            "Gasto total" = "total",
            "Gasto promedio" = "gasto",
            "Tasa de conversión" = "conversion"
          ),
          selected = "visitas"
        ),
        
        checkboxGroupInput(
          "disp_dia",
          "Dispositivos:",
          choices = dispositivos,
          selected = dispositivos
        ),
        
        dateRangeInput(
          "fechas_dia",
          "Rango de fechas:",
          start = fecha_min, end = fecha_max,
          min = fecha_min, max = fecha_max,
          format = "dd/mm/yyyy", separator = " a ",
          language = "es"
        )
      ),
      
      layout_columns(
        
        value_box(
          "Visitas",
          textOutput("kpi_visitas"),
          theme = "primary",
          showcase = bs_icon("eye")
        ),
        
        value_box(
          "Gasto total",
          textOutput("kpi_gasto_total"),
          theme = "success",
          showcase = bs_icon("piggy-bank")
        ),
        
        value_box(
          "Gasto promedio",
          textOutput("kpi_gasto_promedio"),
          theme = "warning",
          showcase = bs_icon("cash-stack")
        ),
        
        value_box(
          "Tasa de conversión",
          textOutput("kpi_tasa"),
          theme = "danger",
          showcase = bs_icon("percent")
        ),
      ),
      
      h3("Comportamiento según el día de la semana"),
      
      p(
        "¿Existen diferencias en el volumen de visitas, el gasto promedio y la
        tasa de conversión según el día de la semana? Los controles de la
        izquierda permiten elegir la métrica, filtrar por dispositivo y
        delimitar el período analizado."
      ),
      
      plotOutput("grafico_dia", height = "420px"),
      
      br(),
      
      uiOutput("texto_dia"),
      
      hr(),
      
      h4("Resumen por día"),
      
      DTOutput("tabla_dia")
    )
  ),

  # === Interrogante 2: eficiencia de navegacion ==============================
  nav_panel(
    title = "Navegación",
    icon = icon("computer-mouse"),
    
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        title = "Controles",
        selectInput(
          "disp_nav", "Dispositivo:",
          choices = c("Todos", dispositivos),
          selected = "Todos"
        ),
        
        checkboxInput(
          "log_nav",
          "Escala logarítmica en el eje y",
          value = TRUE
        ),
        
        helpText(
          "El gráfico de dispersión relaciona las páginas navegadas con el
          gasto; el boxplot compara las páginas navegadas según si la visita
          terminó o no en una compra."
        )
      ),
      
      h3("Eficiencia de navegación"),
      
      p(
        "¿Los usuarios que navegan más páginas por visita terminan gastando más?
        ¿Quienes compran exploran más el sitio que quienes no lo hacen? El
        selector permite analizar el conjunto completo o un dispositivo en
        particular."
      ),
      
      layout_columns(
        col_widths = c(7, 5),
        plotOutput("grafico_dispersion", height = "420px"),
        plotOutput("grafico_boxplot", height = "420px")
      )
    )
  ),

  # === Interrogante 3: el visitante que regresa ==============================
  nav_panel(
    title = "Recurrencia",
    icon = icon("repeat"),
    
    layout_sidebar(
      sidebar = sidebar(
        title = "Controles",
        width = 300,
        
        radioButtons(
          "metrica_rec",
          "Métrica a visualizar:",
          choices = c(
            "Cantidad de usuarios" = "usuarios",
            "Tasa de compra" = "conversion",
            "Gasto acumulado (compradores)" = "gasto"
          ),
          selected = "usuarios"
        ),
        
        helpText(
          "Cada usuario se agrupa según la cantidad total de visitas que realizó
          al sitio durante el semestre."
        )
      ),
      
      h3("El visitante que regresa"),
      
      p(
        "¿Qué porcentaje de los usuarios vuelve al sitio? ¿Existe una curva de
        fidelización donde, a mayor cantidad de visitas, mayor probabilidad de
        compra? La métrica seleccionada se muestra para cada grupo de
        recurrencia."
      ),
      
      plotOutput("grafico_recurrencia", height = "440px"),
      
      hr(),
      
      h4("Resumen por recurrencia"),
      
      DTOutput("tabla_rec")
    )
  ),

  # === Interrogante 4: concentracion del gasto y geografia ===================
  nav_panel(
    title = "Gasto y geografía",
    icon = icon("globe"),
    
    layout_sidebar(
      fillable = FALSE, # Evita que aparezca un segundo scroll
      
      sidebar = sidebar(
        title = "Controles",
        width = 300,
        
        sliderInput(
          "top_paises",
          "Cantidad de países a mostrar:",
          min = 5,
          max = 10,
          value = 5,
          step = 1
        ),
        
        selectInput(
          "vista_geo",
          "Visualización:",
          choices = c(
            "Concentración del gasto (Lorenz)" = "lorenz",
            "Ranking de países por gasto" = "ranking",
            "Perfil de países (conversión vs ticket)" = "perfil"
          ),
          selected = "lorenz"
        )
      ),
      
      h3("Concentración del gasto y perfil geográfico"),
      
      p(
        "¿Cuán concentrado está el gasto entre los compradores? ¿De dónde
        provienen los ingresos del sitio? El selector permite alternar entre la
        curva de concentración, el ranking de países y un perfil que cruza la
        tasa de conversión con el ticket promedio."
      ),
      
      plotOutput("grafico_geo", height = "460px"),
      
      hr(),
      
      h4("Resumen de los principales países con más gasto"),
      
      DTOutput("tabla_geo")
    )
  ),
)

#
# === Lógica de la aplicación =================================================

server <- function(input, output, session) {

  # === Interrogante 1: comportamiento semanal ================================
  question1_server(input, output)

  # === Interrogante 2: eficiencia de navegación ==============================
  question2_server(input, output)

  # === Interrogante 3: el visitante que regresa ==============================
  question3_server(input, output)

  # === Interrogante 4: concentración del gasto y geografía ===================
  question4_server(input, output)

}

# === Ejecución de la app =====================================================

shinyApp(ui, server)
