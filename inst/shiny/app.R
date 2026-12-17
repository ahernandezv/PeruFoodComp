# ==============================================================================
# PeruFoodComp Explorer — Interactive Bilingual (ES/EN) Shiny Dashboard
# Uses PeruFoodComp package functions exclusively as its calculation engine.
# Zero telemetry; 100% local dietary file processing; permanent TPCA attribution.
# ==============================================================================

suppressPackageStartupMessages(suppressWarnings({
  library(shiny)
  library(bslib)
  library(DT)
  library(ggplot2)
  library(plotly)
  library(dplyr)
  library(PeruFoodComp)
}))

# Prepare static choice vectors from validated package datasets
all_df <- PeruFoodComp::tpca2023
comp_df <- PeruFoodComp::tpca_components
grp_df <- PeruFoodComp::tpca_groups
meta_ls <- PeruFoodComp::tpca_metadata

food_choices <- stats::setNames(
  all_df$record_id,
  paste0(
    all_df$record_id, " | ", all_df$food_code, " - ", all_df$food_name_clean,
    ifelse(is.na(all_df$stratum), "", paste0(" [Estrato ", all_df$stratum, "]"))
  )
)

nut_choices_es <- stats::setNames(
  comp_df$variable_name,
  paste0(comp_df$spanish_name, " (", comp_df$unit_display, ")")
)
nut_choices_en <- stats::setNames(
  comp_df$variable_name,
  paste0(comp_df$english_name, " (", comp_df$unit_display, ")")
)
grp_choices <- stats::setNames(
  grp_df$food_group_code,
  paste0(grp_df$food_group_code, " - ", grp_df$food_group)
)

# Bilingual UI dictionary helper
tr <- function(lang, es, en) {
  if (identical(lang, "en")) en else es
}

# Built-in realistic example 24-hour dietary recall dataset
example_recall_data <- function() {
  data.frame(
    participant_id = c(
      "PER001", "PER001", "PER001", "PER001",
      "PER001", "PER001", "PER002", "PER002",
      "PER002", "PER003", "PER003", "PER003",
      "PER004", "PER004", "PER004", "PER004"
    ),
    day = c(1L, 1L, 1L, 1L, 2L, 2L, 1L, 1L, 1L, 1L, 1L, 1L, 1L, 1L, 2L, 2L),
    meal = c(
      "Desayuno", "Almuerzo", "Almuerzo", "Cena",
      "Desayuno", "Almuerzo", "Desayuno", "Almuerzo",
      "Cena", "Desayuno", "Almuerzo", "Cena",
      "Desayuno", "Almuerzo", "Desayuno", "Almuerzo"
    ),
    food_code = c(
      "A 1", "F 29", "U 3", "C 5",
      "A 56", "T 2", "G 14", "E 32",
      "B 1", "A 3", "F 83", NA_character_,
      "A 58", "SE1_A", "J 5", "T 61"
    ),
    food_name = c(
      "Kiwicha, achita o achis o amaranto",
      "Pollo, sangre de, sancochada sin sal",
      "Camote amarillo sin cáscara",
      "Aguaymanto",
      "Quinua dulce, blanca (Puno)",
      "Arveja fresca",
      "Queso fresco de vaca",
      "Pescado bonito, seco salado",
      "Acelga, hojas de",
      "Arroz blanco corriente",
      "Pollo, pechuga de, sin piel, frita en aceite vegetal, sin sal",
      "Cebiche de pescado",
      "Quinua, harina de",
      "Aguadito de pollo",
      "Huevo de gallina, yema de",
      "Arveja verde partida, sancochada sin sal"
    ),
    grams = c(55, 90, 160, 80, 65, 110, 45, 85, 70, 130, 120, 220, 50, 280, 35, 140),
    stringsAsFactors = FALSE
  )
}

init_lang <- tryCatch(
  getFromNamespace(".get_dashboard_lang", "PeruFoodComp")(),
  error = function(e) "es"
)

app_theme <- bslib::bs_theme(
  version = 5,
  bg = "#F8FAFC",
  fg = "#1B263B",
  primary = "#1B263B",
  secondary = "#415A77",
  success = "#2A9D8F",
  info = "#0072B2",
  warning = "#E09F3E",
  danger = "#C81D25"
)

footer_banner <- tags$footer(
  style = "border-top: 1px solid rgba(148,163,184,0.35); padding: 12px 20px; margin-top: 24px; font-size: 0.82rem; opacity: 0.92;",
  div(
    class = "d-flex flex-wrap justify-content-between align-items-center gap-2",
    div(
      tags$strong("Fuente primaria de los datos / Primary Data Source: "),
      "Reyes Garc\u00eda, M. M., G\u00f3mez S\u00e1nchez Prieto, V. I., & Espinoza Barrientos, C. M. (2023). ",
      tags$em("Tablas peruanas de composici\u00f3n de alimentos"),
      " (11.\u00aa ed. digital, marzo 2025; ISBN 978-612-310-178-7). INS / MINSA / CENAN (",
      tags$a("www.ins.gob.pe", href = "https://www.ins.gob.pe", target = "_blank"), ")."
    ),
    div(
      tags$strong("Software: "),
      "PeruFoodComp v0.1.0 (Akram Hern\u00e1ndez-V\u00e1squez). ",
      tags$span(
        class = "badge bg-secondary",
        "Desarrollo cient\u00edfico independiente — no implica respaldo oficial del INS o MINSA"
      )
    )
  )
)

# Helper UI widget for figure downloads (PNG / SVG / PDF)
fig_download_bar <- function(prefix) {
  div(
    class = "d-flex flex-wrap gap-2 mt-2",
    downloadButton(paste0(prefix, "_png"), "PNG", class = "btn-sm btn-outline-primary"),
    downloadButton(paste0(prefix, "_svg"), "SVG", class = "btn-sm btn-outline-secondary"),
    downloadButton(paste0(prefix, "_pdf"), "PDF", class = "btn-sm btn-outline-dark")
  )
}

register_fig_downloads <- function(output, prefix, plot_reactive, filename_base, w = 9, h = 5.6) {
  output[[paste0(prefix, "_png")]] <- downloadHandler(
    filename = function() paste0(filename_base, ".png"),
    content = function(file) ggplot2::ggsave(file, plot = plot_reactive(), device = "png", width = w, height = h, dpi = 300)
  )
  output[[paste0(prefix, "_svg")]] <- downloadHandler(
    filename = function() paste0(filename_base, ".svg"),
    content = function(file) {
      grDevices::svg(file, width = w, height = h)
      print(plot_reactive())
      grDevices::dev.off()
    }
  )
  output[[paste0(prefix, "_pdf")]] <- downloadHandler(
    filename = function() paste0(filename_base, ".pdf"),
    content = function(file) {
      grDevices::pdf(file, width = w, height = h)
      print(plot_reactive())
      grDevices::dev.off()
    }
  )
}

ui <- bslib::page_navbar(
  id = "main_nav",
  title = span(
    tags$img(src = "logo.png", height = "34px", style = "margin-right:8px; vertical-align:middle;"),
    tags$strong("PeruFoodComp"),
    tags$span(" Explorer", style = "color:#0E7C82; font-weight:600;")
  ),
  theme = app_theme,
  window_title = "PeruFoodComp Explorer | Peruvian Food Composition Data",
  header = tags$head(
    tags$link(rel = "icon", type = "image/png", href = "logo.png")
  ),
  footer = footer_banner,

  # 1. OVERVIEW ----------------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_1", inline = TRUE),
    value = "tab_overview",
    bslib::layout_column_wrap(
      width = 1 / 4,
      bslib::value_box(
        title = uiOutput("vb1_title"),
        value = "1,125",
        p(uiOutput("vb1_sub"))
      ),
      bslib::value_box(
        title = uiOutput("vb2_title"),
        value = "567",
        p(uiOutput("vb2_sub"))
      ),
      bslib::value_box(
        title = uiOutput("vb3_title"),
        value = "15",
        p(uiOutput("vb3_sub"))
      ),
      bslib::value_box(
        title = uiOutput("vb4_title"),
        value = "22",
        p(uiOutput("vb4_sub"))
      )
    ),
    bslib::layout_column_wrap(
      width = 1 / 2,
      bslib::card(
        bslib::card_header(uiOutput("ov_card1_hdr")),
        plotly::plotlyOutput("ov_groups_plotly", height = "430px")
      ),
      bslib::card(
        bslib::card_header(uiOutput("ov_card2_hdr")),
        plotly::plotlyOutput("ov_missing_plotly", height = "430px")
      )
    )
  ),

  # 2. FOOD EXPLORER -----------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_2", inline = TRUE),
    value = "tab_explorer",
    bslib::layout_sidebar(
      sidebar = bslib::sidebar(
        width = 330,
        textInput("exp_query", "Buscar alimento / Search food", value = "", placeholder = "Ej. quinua, kiwicha, sangrecita..."),
        textInput("exp_code", "Consulta por c\u00f3digo / Code lookup", value = "", placeholder = "Ej. A 1, F 29, SE1_A"),
        selectInput("exp_type", "Tipo / Record type",
                    choices = c("Todos / All" = "all", "Alimentos (A-U)" = "food", "Preparaciones (S)" = "preparation")),
        selectizeInput("exp_groups", "Grupos / Food groups", choices = grp_choices, multiple = TRUE),
        checkboxInput("exp_fuzzy", "B\u00fasqueda aproximada / Fuzzy search", value = FALSE),
        hr(),
        selectInput("exp_filter_nut", "Filtro nutricional / Nutrient filter", choices = c("Ninguno / None" = "", nut_choices_es)),
        conditionalPanel(
          condition = "input.exp_filter_nut != ''",
          numericInput("exp_min_val", "M\u00ednimo / Min (per 100 g)", value = 0),
          numericInput("exp_max_val", "M\u00e1ximo / Max (per 100 g)", value = 10000)
        ),
        selectizeInput(
          "exp_cols",
          "Columnas / Columns",
          choices = names(all_df),
          selected = c("record_id", "food_code", "food_name_clean", "food_group_code",
                       "stratum", "energy_kcal", "protein", "fat",
                       "carbohydrate_total", "fiber", "calcium", "iron", "zinc", "vitamin_c"),
          multiple = TRUE
        ),
        div(
          class = "d-flex gap-2",
          downloadButton("exp_dl_xlsx", "Excel (.xlsx)", class = "btn-sm btn-success"),
          downloadButton("exp_dl_csv", "CSV (.csv)", class = "btn-sm btn-outline-primary")
        )
      ),
      bslib::card(
        bslib::card_header(uiOutput("exp_hdr")),
        DT::DTOutput("exp_table")
      ),
      bslib::card(
        bslib::card_header("C\u00f3digo R Reproducible / Reproducible R Code"),
        verbatimTextOutput("exp_rcode")
      )
    )
  ),

  # 3. NUTRIENT CALCULATOR -----------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_3", inline = TRUE),
    value = "tab_calc",
    bslib::layout_sidebar(
      sidebar = bslib::sidebar(
        width = 330,
        selectizeInput("calc_food", "Alimento o preparaci\u00f3n / Food item", choices = NULL),
        numericInput("calc_grams", "Cantidad comestible (g) / Edible grams", value = 100, min = 0.1, step = 10),
        selectInput("calc_basis", "Base de c\u00e1lculo / Basis",
                    choices = c("Gramos consumidos / Consumed grams" = "grams",
                                "Por 100 g / Per 100 g" = "100g",
                                "Por 100 kcal / Per 100 kcal" = "100kcal",
                                "Por 1000 kcal / Per 1000 kcal" = "1000kcal")),
        div(
          class = "d-flex gap-2",
          downloadButton("calc_dl_xlsx", "Excel (.xlsx)", class = "btn-sm btn-success"),
          downloadButton("calc_dl_csv", "CSV", class = "btn-sm btn-outline-primary")
        )
      ),
      bslib::layout_column_wrap(
        width = 1 / 2,
        bslib::card(
          bslib::card_header("Perfil Nutricional / Nutrient Profile"),
          plotOutput("calc_plot_food", height = "420px"),
          fig_download_bar("calc_fig1")
        ),
        bslib::card(
          bslib::card_header("Energ\u00eda Reportada vs. Atwater & Distribuci\u00f3n (%)"),
          plotOutput("calc_plot_energy", height = "220px"),
          DT::DTOutput("calc_energy_tbl")
        )
      ),
      bslib::card(
        bslib::card_header("Resultados Completos (22 Componentes; NA = dato no reportado)"),
        DT::DTOutput("calc_table")
      ),
      bslib::card(
        bslib::card_header("C\u00f3digo R Reproducible / Reproducible R Code"),
        verbatimTextOutput("calc_rcode")
      )
    )
  ),

  # 4. FOOD COMPARISON ---------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_4", inline = TRUE),
    value = "tab_compare",
    bslib::layout_sidebar(
      sidebar = bslib::sidebar(
        width = 330,
        selectizeInput("cmp_foods", "Alimentos a comparar (2-8) / Foods", choices = NULL, multiple = TRUE),
        selectizeInput("cmp_nuts", "Nutrientes / Nutrients", choices = nut_choices_es,
                       selected = c("protein", "fat", "carbohydrate_total", "fiber", "calcium", "iron", "zinc", "vitamin_c"),
                       multiple = TRUE),
        selectInput("cmp_basis", "Base / Basis",
                    choices = c("100 g" = "100g", "100 kcal" = "100kcal", "1000 kcal" = "1000kcal")),
        downloadButton("cmp_dl_xlsx", "Exportar Comparaci\u00f3n (.xlsx)", class = "btn-sm btn-success")
      ),
      bslib::navset_card_tab(
        bslib::nav_panel(
          "Barras / Bar Chart",
          plotly::plotlyOutput("cmp_bar_plotly", height = "450px"),
          fig_download_bar("cmp_fig_bar")
        ),
        bslib::nav_panel(
          "Mapa de calor / Heatmap",
          plotOutput("cmp_heatmap", height = "430px"),
          fig_download_bar("cmp_fig_heat")
        ),
        bslib::nav_panel(
          "Perfil Radial / Radar",
          plotOutput("cmp_radar", height = "450px"),
          fig_download_bar("cmp_fig_rad")
        ),
        bslib::nav_panel(
          "Tabla & Similitud Multivariada",
          DT::DTOutput("cmp_table"),
          hr(),
          tags$h6("Alimentos con perfil similar al primer alimento seleccionado (food_similar):"),
          tags$p(class = "text-muted small",
                 "Nota metodol\u00f3gica: La similitud multivariada refleja proximidad matem\u00e1tica y NO equivale a sustituci\u00f3n cl\u00ednica o diet\u00e9tica."),
          DT::DTOutput("cmp_sim_table")
        )
      ),
      bslib::card(
        bslib::card_header("C\u00f3digo R Reproducible / Reproducible R Code"),
        verbatimTextOutput("cmp_rcode")
      )
    )
  ),

  # 5. NUTRIENT RANKING --------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_5", inline = TRUE),
    value = "tab_ranking",
    bslib::layout_sidebar(
      sidebar = bslib::sidebar(
        width = 320,
        selectInput("rk_nut", "Nutriente / Nutrient", choices = nut_choices_es, selected = "iron"),
        sliderInput("rk_n", "N\u00famero de alimentos / Top N", min = 5, max = 50, value = 15, step = 1),
        selectInput("rk_type", "Tipo / Record type",
                    choices = c("Alimentos (A-U)" = "food", "Todos (A-S)" = "all", "Preparaciones (S)" = "preparation")),
        selectizeInput("rk_groups", "Filtrar grupos / Groups", choices = grp_choices, multiple = TRUE),
        selectInput("rk_basis", "Base de comparaci\u00f3n / Basis",
                    choices = c("Por 100 g" = "100g", "Por 100 kcal" = "100kcal", "Por 1000 kcal" = "1000kcal")),
        radioButtons("rk_dir", "Orden / Direction",
                     choices = c("Mayor contenido (Top)" = "desc", "Menor contenido (Bottom)" = "asc")),
        downloadButton("rk_dl_xlsx", "Exportar Ranking (.xlsx)", class = "btn-sm btn-success")
      ),
      bslib::card(
        bslib::card_header("Gr\u00e1fico de Ranking Nutricional"),
        plotly::plotlyOutput("rk_plotly", height = "480px"),
        fig_download_bar("rk_fig")
      ),
      bslib::card(
        bslib::card_header("Tabla Ordenada"),
        DT::DTOutput("rk_table")
      ),
      bslib::card(
        bslib::card_header("C\u00f3digo R Reproducible / Reproducible R Code"),
        verbatimTextOutput("rk_rcode")
      )
    )
  ),

  # 6. RECIPE BUILDER ----------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_6", inline = TRUE),
    value = "tab_recipe",
    bslib::layout_sidebar(
      sidebar = bslib::sidebar(
        width = 340,
        textInput("rec_name", "Nombre de la receta / Recipe name", value = "Guiso andino de quinua y sangrecita"),
        selectizeInput("rec_add_food", "Ingrediente TPCA / Ingredient", choices = NULL),
        numericInput("rec_add_grams", "Cantidad comestible (g) / Edible g", value = 80, min = 1, step = 5),
        div(
          class = "d-flex gap-2",
          actionButton("rec_btn_add", "Agregar / Actualizar", class = "btn-sm btn-primary"),
          actionButton("rec_btn_clear", "Limpiar", class = "btn-sm btn-outline-danger")
        ),
        hr(),
        numericInput("rec_servings", "N\u00famero de porciones / Servings", value = 2, min = 1, step = 1),
        numericInput("rec_final_wt", "Peso final cocido opcional (g, NA = suma cruda)", value = NA, min = 1),
        downloadButton("rec_dl_xlsx", "Exportar Receta (.xlsx)", class = "btn-sm btn-success")
      ),
      uiOutput("rec_missing_alert"),
      bslib::card(
        bslib::card_header("Ingredientes de la Receta (seleccione una fila para eliminar)"),
        div(
          class = "mb-2",
          actionButton("rec_btn_rm_sel", "Eliminar ingrediente seleccionado / Remove selected", class = "btn-sm btn-outline-secondary")
        ),
        DT::DTOutput("rec_ing_tbl")
      ),
      bslib::navset_card_tab(
        bslib::nav_panel("Total, Por Porci\u00f3n y Por 100 g Final", DT::DTOutput("rec_summary_tbl")),
        bslib::nav_panel("Contribuci\u00f3n por Ingrediente (%)", DT::DTOutput("rec_contrib_tbl")),
        bslib::nav_panel("Cobertura de Datos por Nutriente", DT::DTOutput("rec_miss_tbl"))
      ),
      bslib::card(
        bslib::card_header("C\u00f3digo R Reproducible / Reproducible R Code"),
        verbatimTextOutput("rec_rcode")
      )
    )
  ),

  # 7. DIETARY ASSESSMENT ------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_7", inline = TRUE),
    value = "tab_diet",
    bslib::layout_sidebar(
      sidebar = bslib::sidebar(
        width = 340,
        div(
          class = "alert alert-info py-2 small",
          tags$strong("Privacidad local: "),
          "Los archivos de consumo se procesan exclusivamente en su sesi\u00f3n local de R (sin telemetr\u00eda ni env\u00edo externo)."
        ),
        fileInput("diet_file", "Cargar encuesta (.csv, .xlsx)", accept = c(".csv", ".xlsx", ".xls")),
        actionButton("diet_btn_demo", "Cargar Recordatorio 24h de Ejemplo", class = "btn-sm btn-outline-primary w-100 mb-2"),
        uiOutput("diet_col_selectors"),
        hr(),
        tags$h6("Revisi\u00f3n manual de coincidencias / Manual review"),
        uiOutput("diet_manual_ui"),
        hr(),
        selectInput("diet_src_nut", "Nutriente para fuentes alimentarias:", choices = nut_choices_es, selected = "iron"),
        downloadButton("diet_dl_xlsx", "Exportar Ingesta Individual (.xlsx)", class = "btn-sm btn-success w-100")
      ),
      uiOutput("diet_warning_banner"),
      bslib::navset_card_tab(
        bslib::nav_panel("1. Vinculaci\u00f3n TPCA & Cobertura", DT::DTOutput("diet_match_tbl"), hr(), DT::DTOutput("diet_cov_tbl")),
        bslib::nav_panel("2. Resumen Participante-D\u00eda", DT::DTOutput("diet_pday_tbl")),
        bslib::nav_panel("3. Resumen por Participante", DT::DTOutput("diet_pers_tbl")),
        bslib::nav_panel("4. Consumo por Grupos", DT::DTOutput("diet_grp_tbl")),
        bslib::nav_panel(
          "5. Principales Fuentes Alimentarias",
          plotOutput("diet_src_plot", height = "390px"),
          fig_download_bar("diet_fig_src"),
          hr(),
          DT::DTOutput("diet_src_tbl")
        ),
        bslib::nav_panel("6. Control de Calidad (intake_check)", DT::DTOutput("diet_qc_tbl"))
      ),
      bslib::card(
        bslib::card_header("C\u00f3digo R Reproducible / Reproducible R Code"),
        verbatimTextOutput("diet_rcode")
      )
    )
  ),

  # 8. FOOD ANALYTICS ----------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_8", inline = TRUE),
    value = "tab_analytics",
    bslib::layout_sidebar(
      sidebar = bslib::sidebar(
        width = 320,
        selectInput("an_type", "Subconjunto / Record scope",
                    choices = c("Alimentos (A-U)" = "food", "Todos (A-S)" = "all", "Preparaciones (S)" = "preparation")),
        selectizeInput("an_groups", "Grupos / Groups", choices = grp_choices, multiple = TRUE),
        selectInput("an_dist_nut", "Nutriente (Distribuci\u00f3n):", choices = nut_choices_es, selected = "protein"),
        checkboxInput("an_log", "Escala log(x+1) en distribuci\u00f3n", value = FALSE),
        selectizeInput("an_multi_nuts", "Nutrientes (Correlaci\u00f3n / PCA / Cl\u00faster):",
                       choices = nut_choices_es,
                       selected = c("protein", "fat", "carbohydrate_total", "fiber",
                                    "calcium", "phosphorus", "zinc", "iron"),
                       multiple = TRUE),
        selectInput("an_cor_method", "M\u00e9todo de correlaci\u00f3n:", choices = c("Spearman" = "spearman", "Pearson" = "pearson")),
        sliderInput("an_k", "N\u00famero de cl\u00fasteres (k):", min = 2, max = 8, value = 4)
      ),
      bslib::navset_card_tab(
        bslib::nav_panel("Estad\u00edsticas Descriptivas", DT::DTOutput("an_stats_tbl")),
        bslib::nav_panel(
          "Distribuci\u00f3n por Grupo",
          plotOutput("an_dist_plot", height = "440px"),
          fig_download_bar("an_fig_dist")
        ),
        bslib::nav_panel(
          "Correlaciones",
          plotOutput("an_cor_plot", height = "440px"),
          fig_download_bar("an_fig_cor"),
          hr(),
          DT::DTOutput("an_cor_tbl")
        ),
        bslib::nav_panel(
          "PCA Multivariado",
          plotOutput("an_pca_plot", height = "440px"),
          fig_download_bar("an_fig_pca"),
          hr(),
          DT::DTOutput("an_pca_var_tbl")
        ),
        bslib::nav_panel(
          "Agrupamiento (Clustering)",
          DT::DTOutput("an_clust_cent"),
          hr(),
          DT::DTOutput("an_clust_items")
        )
      ),
      bslib::card(
        bslib::card_header("C\u00f3digo R Reproducible / Reproducible R Code"),
        verbatimTextOutput("an_rcode")
      )
    )
  ),

  # 9. DATA QUALITY ------------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_9", inline = TRUE),
    value = "tab_quality",
    bslib::navset_card_tab(
      bslib::nav_panel(
        "Cobertura por Nutriente y Grupo",
        plotOutput("dq_heat_plot", height = "430px"),
        fig_download_bar("dq_fig_heat"),
        hr(),
        DT::DTOutput("dq_missing_tbl")
      ),
      bslib::nav_panel(
        "Validaci\u00f3n Interna & Energ\u00eda",
        DT::DTOutput("dq_val_sum"),
        hr(),
        tags$h6("Auditor\u00eda Energ\u00e9tica (kcal vs. kJ y Atwater):"),
        DT::DTOutput("dq_energy_tbl")
      ),
      bslib::nav_panel(
        "Resultados de Auditor\u00eda PDF vs. Excel",
        tags$p(
          class = "small text-muted",
          "Verificaci\u00f3n independiente sobre las 49,016 celdas nutricionales (2,228 registros x 22 nutrientes): ",
          tags$strong("0 discrepancias entre el PDF oficial (INS/CENAN 2023) y el Excel redondeado a la precisi\u00f3n de la Tabla 6."),
          " Las inconsistencias matem\u00e1ticas internas del documento oficial se conservan sin modificaci\u00f3n silenciosa."
        ),
        DT::DTOutput("dq_audit_sum"),
        hr(),
        DT::DTOutput("dq_audit_flags")
      )
    )
  ),

  # 10. DATA DOWNLOAD ----------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_10", inline = TRUE),
    value = "tab_download",
    bslib::layout_column_wrap(
      width = 1 / 2,
      bslib::card(
        bslib::card_header("Base Oficial Validada (tpca2023 — 2,228 registros)"),
        p("Incluye los 1,125 alimentos (Grupos A-U) y las 567 preparaciones / 1,103 registros estratificados (Grupo S), con metadatos completos de atribuci\u00f3n a INS/MINSA/CENAN."),
        div(
          class = "d-flex flex-wrap gap-2",
          downloadButton("dl_full_xlsx", "Descargar Excel (.xlsx + Metadatos)", class = "btn-success"),
          downloadButton("dl_full_csv", "Descargar CSV (.csv)", class = "btn-primary"),
          downloadButton("dl_full_rds", "Descargar R Binary (.rds)", class = "btn-secondary")
        )
      ),
      bslib::card(
        bslib::card_header("Diccionario Biling\u00fce, Referencia y Metadatos"),
        p("Diccionario de las 35 variables y 22 componentes FAO/INFOODS, factores espec\u00edficos de Atwater (Tabla 4), factores de conversi\u00f3n (Tabla 5) y referencias bibliogr\u00e1ficas oficiales."),
        div(
          class = "d-flex flex-wrap gap-2",
          downloadButton("dl_dict_xlsx", "Diccionario de Variables (.xlsx)", class = "btn-outline-success"),
          downloadButton("dl_cit_bib", "Citaci\u00f3n Oficial (.bib / APA)", class = "btn-outline-primary"),
          downloadButton("dl_meta_txt", "Metadatos y SHA-256 (.txt)", class = "btn-outline-dark")
        )
      )
    ),
    bslib::card(
      bslib::card_header("Vista Previa del Diccionario Biling\u00fce de Variables"),
      DT::DTOutput("dl_dict_preview")
    )
  ),

  # 11. ABOUT AND CREDITS ------------------------------------------------------
  bslib::nav_panel(
    title = uiOutput("tab_lbl_11", inline = TRUE),
    value = "tab_credits",
    bslib::layout_column_wrap(
      width = 1 / 2,
      bslib::card(
        bslib::card_header("1. Autor\u00eda Intelectual de los Datos Originales (TPCA 2023)"),
        tags$ul(
          tags$li(tags$strong("Publicaci\u00f3n original: "), meta_ls$source_title_header),
          tags$li(tags$strong("Autores originales: "), paste(meta_ls$authors, collapse = "; ")),
          tags$li(tags$strong("Instituciones responsables: "),
                  "Ministerio de Salud del Per\u00fa (MINSA); Instituto Nacional de Salud (INS); Centro Nacional de Alimentaci\u00f3n, Nutrici\u00f3n y Vida Saludable (CENAN) — Subdirecci\u00f3n de Laboratorios de Control de Calidad de Alimentos y Nutrici\u00f3n."),
          tags$li(tags$strong("Edici\u00f3n y fecha digital: "), meta_ls$edition),
          tags$li(tags$strong("ISBN: "), meta_ls$isbn, " | ", tags$strong("Dep\u00f3sito Legal BNP: "), meta_ls$legal_deposit_bnp),
          tags$li(tags$strong("Derechos de autor: "), paste(meta_ls$copyright_holders, collapse = " / ")),
          tags$li(tags$strong("URL oficial: "), tags$a(meta_ls$official_urls[["ins"]], href = meta_ls$official_urls[["ins"]], target = "_blank")),
          tags$li(tags$strong("Condiciones oficiales de reproducci\u00f3n (PDF p. 2): "),
                  tags$em(meta_ls$reproduction_terms_es))
        )
      ),
      bslib::card(
        bslib::card_header("2. Desarrollo del Software & Declaraci\u00f3n de Independencia"),
        tags$ul(
          tags$li(tags$strong("Paquete R y Dashboard: "), "PeruFoodComp v0.1.0 & PeruFoodComp Explorer"),
          tags$li(tags$strong("Desarrollador y mantenedor del software: "), "Akram Hern\u00e1ndez-V\u00e1squez"),
          tags$li(tags$strong("Diferenciaci\u00f3n de contribuciones: "),
                  "(a) Datos primarios: autores originales e instituciones (INS/MINSA/CENAN, e INEI en encuesta ENCONUT del Grupo S); ",
                  "(b) Arquitectura del paquete, auditor\u00eda PDF vs. Excel, estandarizaci\u00f3n FAO/INFOODS, funciones bioestad\u00edsticas/epidemiol\u00f3gicas y aplicaci\u00f3n Shiny: Akram Hern\u00e1ndez-V\u00e1squez."),
          tags$li(tags$strong("Licencia del software: "),
                  "MIT License (aplicable exclusivamente al c\u00f3digo fuente R, funciones, pruebas y dashboard; no asigna una licencia de software a los datos originales del INS/MINSA).")
        ),
        div(
          class = "alert alert-warning mt-2 mb-0",
          tags$strong("Declaraci\u00f3n de Independencia Institucional: "),
          meta_ls$package_attribution$independence_disclaimer_es
        )
      )
    ),
    bslib::card(
      bslib::card_header("Citaci\u00f3n Recomendada / Recommended Citation — citation('PeruFoodComp')"),
      verbatimTextOutput("cred_citation_box")
    )
  ),

  bslib::nav_spacer(),
  bslib::nav_item(
    radioButtons(
      "ui_lang", label = NULL,
      choices = c("ES" = "es", "EN" = "en"),
      selected = init_lang,
      inline = TRUE
    )
  ),
  bslib::nav_item(
    bslib::input_dark_mode(id = "dark_mode", mode = "light")
  )
)

server <- function(input, output, session) {
  lang <- reactive({
    if (is.null(input$ui_lang)) "es" else input$ui_lang
  })

  # Populate heavy selectize inputs server-side for instant startup
  updateSelectizeInput(session, "calc_food", choices = food_choices, selected = "A1", server = TRUE)
  updateSelectizeInput(session, "cmp_foods", choices = food_choices,
                       selected = c("A1", "A56", "F29", "T2", "U3"), server = TRUE)
  updateSelectizeInput(session, "rec_add_food", choices = food_choices, selected = "A56", server = TRUE)

  # Bilingual tab labels
  output$tab_lbl_1  <- renderUI(tr(lang(), "1. Resumen", "1. Overview"))
  output$tab_lbl_2  <- renderUI(tr(lang(), "2. Explorador", "2. Food Explorer"))
  output$tab_lbl_3  <- renderUI(tr(lang(), "3. Calculadora", "3. Calculator"))
  output$tab_lbl_4  <- renderUI(tr(lang(), "4. Comparaci\u00f3n", "4. Comparison"))
  output$tab_lbl_5  <- renderUI(tr(lang(), "5. Ranking", "5. Ranking"))
  output$tab_lbl_6  <- renderUI(tr(lang(), "6. Recetas", "6. Recipes"))
  output$tab_lbl_7  <- renderUI(tr(lang(), "7. Ingesta Dietaria", "7. Dietary Intake"))
  output$tab_lbl_8  <- renderUI(tr(lang(), "8. Anal\u00edtica", "8. Analytics"))
  output$tab_lbl_9  <- renderUI(tr(lang(), "9. Calidad", "9. Data Quality"))
  output$tab_lbl_10 <- renderUI(tr(lang(), "10. Descargas", "10. Download"))
  output$tab_lbl_11 <- renderUI(tr(lang(), "11. Cr\u00e9ditos", "11. Credits"))

  # 1. OVERVIEW ----------------------------------------------------------------
  output$vb1_title <- renderUI(tr(lang(), "Alimentos Individuales", "Individual Foods"))
  output$vb1_sub   <- renderUI(tr(lang(), "Grupos A al U (100% validados)", "Groups A to U (100% validated)"))
  output$vb2_title <- renderUI(tr(lang(), "Preparaciones (Grupo S)", "Preparations (Group S)"))
  output$vb2_sub   <- renderUI(tr(lang(), "1,103 registros por estrato A-E / lab", "1,103 records across strata A-E / lab"))
  output$vb3_title <- renderUI(tr(lang(), "Grupos Alimentarios", "Food Groups"))
  output$vb3_sub   <- renderUI(tr(lang(), "14 grupos de alimentos + Grupo S", "14 food groups + Group S"))
  output$vb4_title <- renderUI(tr(lang(), "Componentes Nutricionales", "Nutritional Components"))
  output$vb4_sub   <- renderUI(tr(lang(), "Energ\u00eda, proximales, minerales y vitaminas", "Energy, proximates, minerals & vitamins"))
  output$ov_card1_hdr <- renderUI(tr(lang(), "Distribuci\u00f3n de Alimentos y Preparaciones por Grupo", "Foods and Preparations by Group"))
  output$ov_card2_hdr <- renderUI(tr(lang(), "Datos Faltantes por Componente Nutricional (%)", "Missing Data Profile by Component (%)"))

  output$ov_groups_plotly <- plotly::renderPlotly({
    plotly::ggplotly(PeruFoodComp::plot_groups(lang = lang()))
  })
  output$ov_missing_plotly <- plotly::renderPlotly({
    plotly::ggplotly(PeruFoodComp::plot_missing(type = "all", lang = lang()))
  })

  # 2. FOOD EXPLORER -----------------------------------------------------------
  explorer_df <- reactive({
    if (nzchar(trimws(input$exp_code))) {
      codes <- trimws(strsplit(input$exp_code, ",")[[1L]])
      res <- tryCatch(PeruFoodComp::food_get(codes), error = function(e) PeruFoodComp::tpca2023[0, ])
      return(res)
    }
    df <- if (nzchar(trimws(input$exp_query))) {
      PeruFoodComp::food_search(
        query = input$exp_query,
        type = input$exp_type,
        groups = if (length(input$exp_groups) > 0) input$exp_groups else NULL,
        fuzzy = isTRUE(input$exp_fuzzy),
        limit = NULL
      )
    } else {
      PeruFoodComp::food_data(
        type = input$exp_type,
        groups = if (length(input$exp_groups) > 0) input$exp_groups else NULL
      )
    }

    if (!is.null(input$exp_filter_nut) && nzchar(input$exp_filter_nut)) {
      mn <- if (is.na(input$exp_min_val)) -Inf else input$exp_min_val
      mx <- if (is.na(input$exp_max_val)) Inf else input$exp_max_val
      con <- stats::setNames(list(c(mn, mx)), input$exp_filter_nut)
      # Apply range on already-searched rows
      v <- df[[input$exp_filter_nut]]
      df <- df[!is.na(v) & v >= mn & v <= mx, , drop = FALSE]
    }
    df
  })

  output$exp_hdr <- renderUI({
    sprintf("%s: %d", tr(lang(), "Registros encontrados", "Matching records"), nrow(explorer_df()))
  })

  output$exp_table <- DT::renderDT({
    df <- explorer_df()
    cols <- intersect(input$exp_cols, names(df))
    if (length(cols) == 0L) cols <- names(df)[1:8]
    DT::datatable(df[, cols, drop = FALSE], rownames = FALSE,
                  options = list(pageLength = 15, scrollX = TRUE))
  })

  output$exp_rcode <- renderText({
    grp_arg <- if (length(input$exp_groups) > 0) {
      sprintf(", groups = c(%s)", paste(sprintf('"%s"', input$exp_groups), collapse = ", "))
    } else ""
    if (nzchar(trimws(input$exp_code))) {
      sprintf('library(PeruFoodComp)\nfood_get("%s")', trimws(input$exp_code))
    } else if (nzchar(trimws(input$exp_query))) {
      sprintf('library(PeruFoodComp)\nfood_search("%s", type = "%s"%s, fuzzy = %s)',
              input$exp_query, input$exp_type, grp_arg, isTRUE(input$exp_fuzzy))
    } else {
      sprintf('library(PeruFoodComp)\nfood_data(type = "%s"%s)', input$exp_type, grp_arg)
    }
  })

  output$exp_dl_xlsx <- downloadHandler(
    filename = function() "PeruFoodComp_explorer.xlsx",
    content = function(file) PeruFoodComp::data_export(explorer_df(), path = file, format = "xlsx")
  )
  output$exp_dl_csv <- downloadHandler(
    filename = function() "PeruFoodComp_explorer.csv",
    content = function(file) PeruFoodComp::data_export(explorer_df(), path = file, format = "csv", include_metadata = FALSE)
  )

  # 3. NUTRIENT CALCULATOR -----------------------------------------------------
  calc_item <- reactive({
    req(input$calc_food)
    input$calc_food
  })

  calc_res <- reactive({
    g <- if (is.na(input$calc_grams) || input$calc_grams <= 0) 100 else input$calc_grams
    PeruFoodComp::food_calculate(calc_item(), grams = g, basis = input$calc_basis)
  })

  calc_fig1_obj <- reactive({
    g <- if (is.na(input$calc_grams) || input$calc_grams <= 0) 100 else input$calc_grams
    PeruFoodComp::plot_food(calc_item(), grams = g, lang = lang())
  })

  output$calc_plot_food <- renderPlot(calc_fig1_obj())
  register_fig_downloads(output, "calc_fig1", calc_fig1_obj, "PeruFoodComp_profile")

  output$calc_plot_energy <- renderPlot({
    PeruFoodComp::plot_energy(calc_item(), lang = lang())
  })

  output$calc_energy_tbl <- DT::renderDT({
    g <- if (is.na(input$calc_grams) || input$calc_grams <= 0) 100 else input$calc_grams
    en <- PeruFoodComp::food_energy(calc_item(), grams = g)
    DT::datatable(en[, c("grams", "reported_kcal", "reported_kj", "atwater_general_kcal", "diff_reported_vs_atwater_kcal")],
                  rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })

  output$calc_table <- DT::renderDT({
    DT::datatable(calc_res(), rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })

  output$calc_rcode <- renderText({
    g <- if (is.na(input$calc_grams) || input$calc_grams <= 0) 100 else input$calc_grams
    sprintf(
      'library(PeruFoodComp)\nfood_calculate("%s", grams = %g, basis = "%s")\nfood_energy("%s", grams = %g)\nfood_energy_distribution("%s")\nplot_food("%s", grams = %g)',
      calc_item(), g, input$calc_basis, calc_item(), g, calc_item(), calc_item(), g
    )
  })

  output$calc_dl_xlsx <- downloadHandler(
    filename = function() paste0("PeruFoodComp_calc_", calc_item(), ".xlsx"),
    content = function(file) PeruFoodComp::data_export(calc_res(), path = file, format = "xlsx")
  )
  output$calc_dl_csv <- downloadHandler(
    filename = function() paste0("PeruFoodComp_calc_", calc_item(), ".csv"),
    content = function(file) PeruFoodComp::data_export(calc_res(), path = file, format = "csv", include_metadata = FALSE)
  )

  # 4. FOOD COMPARISON ---------------------------------------------------------
  cmp_valid <- reactive({
    req(length(input$cmp_foods) >= 2L, length(input$cmp_nuts) >= 2L)
    list(foods = input$cmp_foods, nuts = input$cmp_nuts, basis = input$cmp_basis)
  })

  cmp_bar_obj <- reactive({
    v <- cmp_valid()
    PeruFoodComp::plot_compare(v$foods, nutrients = v$nuts, basis = v$basis, lang = lang())
  })
  cmp_heat_obj <- reactive({
    v <- cmp_valid()
    PeruFoodComp::plot_heatmap(v$foods, nutrients = v$nuts, lang = lang())
  })
  cmp_rad_obj <- reactive({
    v <- cmp_valid()
    nuts_r <- if (length(v$nuts) >= 3L) v$nuts else unique(c(v$nuts, "energy_kcal", "protein", "iron"))[1:3]
    PeruFoodComp::plot_radar(v$foods, nutrients = nuts_r, lang = lang())
  })

  output$cmp_bar_plotly <- plotly::renderPlotly(plotly::ggplotly(cmp_bar_obj()))
  output$cmp_heatmap    <- renderPlot(cmp_heat_obj())
  output$cmp_radar      <- renderPlot(cmp_rad_obj())

  register_fig_downloads(output, "cmp_fig_bar", cmp_bar_obj, "PeruFoodComp_comparison_bars")
  register_fig_downloads(output, "cmp_fig_heat", cmp_heat_obj, "PeruFoodComp_comparison_heatmap")
  register_fig_downloads(output, "cmp_fig_rad", cmp_rad_obj, "PeruFoodComp_comparison_radar")

  output$cmp_table <- DT::renderDT({
    v <- cmp_valid()
    DT::datatable(PeruFoodComp::food_compare(v$foods, nutrients = v$nuts, basis = v$basis),
                  rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })

  output$cmp_sim_table <- DT::renderDT({
    v <- cmp_valid()
    sim <- tryCatch(
      PeruFoodComp::food_similar(v$foods[1L], nutrients = v$nuts, n = 6),
      error = function(e) tibble::tibble(note = e$message)
    )
    DT::datatable(sim, rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })

  output$cmp_rcode <- renderText({
    req(length(input$cmp_foods) >= 2L)
    f_str <- paste(sprintf('"%s"', input$cmp_foods), collapse = ", ")
    n_str <- paste(sprintf('"%s"', input$cmp_nuts), collapse = ", ")
    sprintf(
      'library(PeruFoodComp)\nfoods <- c(%s)\nnuts <- c(%s)\nfood_compare(foods, nutrients = nuts, basis = "%s")\nplot_compare(foods, nutrients = nuts, basis = "%s")\nplot_heatmap(foods, nutrients = nuts)\nplot_radar(foods, nutrients = nuts)',
      f_str, n_str, input$cmp_basis, input$cmp_basis
    )
  })

  output$cmp_dl_xlsx <- downloadHandler(
    filename = function() "PeruFoodComp_comparison.xlsx",
    content = function(file) {
      v <- cmp_valid()
      PeruFoodComp::data_export(PeruFoodComp::food_compare(v$foods, nutrients = v$nuts, basis = v$basis),
                                path = file, format = "xlsx")
    }
  )

  # 5. NUTRIENT RANKING --------------------------------------------------------
  rk_fig_obj <- reactive({
    PeruFoodComp::plot_rank(
      nutrient = input$rk_nut,
      n = input$rk_n,
      groups = if (length(input$rk_groups) > 0) input$rk_groups else NULL,
      type = input$rk_type,
      basis = input$rk_basis,
      decreasing = identical(input$rk_dir, "desc"),
      lang = lang()
    )
  })

  output$rk_plotly <- plotly::renderPlotly(plotly::ggplotly(rk_fig_obj()))
  register_fig_downloads(output, "rk_fig", rk_fig_obj, "PeruFoodComp_ranking")

  rk_data <- reactive({
    PeruFoodComp::food_rank(
      nutrient = input$rk_nut,
      n = input$rk_n,
      groups = if (length(input$rk_groups) > 0) input$rk_groups else NULL,
      type = input$rk_type,
      basis = input$rk_basis,
      decreasing = identical(input$rk_dir, "desc")
    )
  })

  output$rk_table <- DT::renderDT({
    DT::datatable(rk_data(), rownames = FALSE, options = list(pageLength = 15, scrollX = TRUE))
  })

  output$rk_rcode <- renderText({
    grp_arg <- if (length(input$rk_groups) > 0) {
      sprintf(", groups = c(%s)", paste(sprintf('"%s"', input$rk_groups), collapse = ", "))
    } else ""
    sprintf(
      'library(PeruFoodComp)\nfood_rank("%s", n = %d, type = "%s", basis = "%s", decreasing = %s%s)\nplot_rank("%s", n = %d, type = "%s", basis = "%s", decreasing = %s%s)',
      input$rk_nut, input$rk_n, input$rk_type, input$rk_basis, identical(input$rk_dir, "desc"), grp_arg,
      input$rk_nut, input$rk_n, input$rk_type, input$rk_basis, identical(input$rk_dir, "desc"), grp_arg
    )
  })

  output$rk_dl_xlsx <- downloadHandler(
    filename = function() paste0("PeruFoodComp_ranking_", input$rk_nut, ".xlsx"),
    content = function(file) PeruFoodComp::data_export(rk_data(), path = file, format = "xlsx")
  )

  # 6. RECIPE BUILDER ----------------------------------------------------------
  rec_rv <- reactiveValues(
    items = data.frame(
      record_id = c("A56", "F29", "U3", "B1"),
      grams = c(80, 100, 150, 60),
      stringsAsFactors = FALSE
    )
  )

  observeEvent(input$rec_btn_add, {
    req(input$rec_add_food, !is.na(input$rec_add_grams), input$rec_add_grams > 0)
    cur <- rec_rv$items
    if (input$rec_add_food %in% cur$record_id) {
      cur$grams[cur$record_id == input$rec_add_food] <- input$rec_add_grams
    } else {
      cur <- rbind(cur, data.frame(record_id = input$rec_add_food, grams = input$rec_add_grams, stringsAsFactors = FALSE))
    }
    rec_rv$items <- cur
  })

  observeEvent(input$rec_btn_rm_sel, {
    sel <- input$rec_ing_tbl_rows_selected
    if (length(sel) > 0L && nrow(rec_rv$items) > 1L) {
      rec_rv$items <- rec_rv$items[-sel, , drop = FALSE]
    }
  })

  observeEvent(input$rec_btn_clear, {
    rec_rv$items <- data.frame(record_id = "A1", grams = 100, stringsAsFactors = FALSE)
  })

  rec_obj <- reactive({
    req(nrow(rec_rv$items) >= 1L)
    fw <- if (is.null(input$rec_final_wt) || is.na(input$rec_final_wt) || input$rec_final_wt <= 0) NULL else input$rec_final_wt
    sv <- if (is.na(input$rec_servings) || input$rec_servings <= 0) 1 else input$rec_servings
    suppressWarnings(PeruFoodComp::recipe_calculate(
      ingredients = rec_rv$items$record_id,
      grams = rec_rv$items$grams,
      servings = sv,
      final_weight_g = fw,
      recipe_name = input$rec_name
    ))
  })

  output$rec_missing_alert <- renderUI({
    ro <- rec_obj()
    pm <- ro$missing_summary$nutrient[ro$missing_summary$partial_missing]
    if (length(pm) == 0L) return(NULL)
    div(
      class = "alert alert-warning py-2 small",
      tags$strong("Advertencia de datos incompletos / Missing nutrient warning: "),
      sprintf("Uno o m\u00e1s ingredientes no reportan valor en TPCA 2023 para: %s. Los totales representan la suma de los ingredientes con dato reportado.",
              paste(pm, collapse = ", "))
    )
  })

  output$rec_ing_tbl <- DT::renderDT({
    ro <- rec_obj()
    DT::datatable(
      ro$ingredients[, c("record_id", "food_code", "food_name_clean", "grams", "weight_pct", "energy_kcal", "protein", "iron")],
      selection = "single", rownames = FALSE, options = list(dom = "t", scrollX = TRUE)
    )
  })

  output$rec_summary_tbl <- DT::renderDT({
    DT::datatable(rec_obj()$summary, rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })
  output$rec_contrib_tbl <- DT::renderDT({
    DT::datatable(PeruFoodComp::recipe_contribution(rec_obj()), rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })
  output$rec_miss_tbl <- DT::renderDT({
    DT::datatable(rec_obj()$missing_summary, rownames = FALSE, options = list(pageLength = 12, scrollX = TRUE))
  })

  output$rec_rcode <- renderText({
    it <- rec_rv$items
    fw_str <- if (is.null(input$rec_final_wt) || is.na(input$rec_final_wt) || input$rec_final_wt <= 0) "NULL" else as.character(input$rec_final_wt)
    sprintf(
      'library(PeruFoodComp)\nrec <- recipe_calculate(\n  ingredients = c(%s),\n  grams = c(%s),\n  servings = %g,\n  final_weight_g = %s,\n  recipe_name = "%s"\n)\nrec$summary\nrecipe_contribution(rec)',
      paste(sprintf('"%s"', it$record_id), collapse = ", "),
      paste(it$grams, collapse = ", "),
      ifelse(is.na(input$rec_servings), 1, input$rec_servings),
      fw_str,
      input$rec_name
    )
  })

  output$rec_dl_xlsx <- downloadHandler(
    filename = function() "PeruFoodComp_recipe.xlsx",
    content = function(file) PeruFoodComp::data_export(rec_obj()$summary, path = file, format = "xlsx")
  )

  # 7. DIETARY ASSESSMENT ------------------------------------------------------
  diet_rv <- reactiveValues(
    raw = example_recall_data(),
    manual_overrides = character(0)
  )

  observeEvent(input$diet_btn_demo, {
    diet_rv$raw <- example_recall_data()
    diet_rv$manual_overrides <- character(0)
  })

  observeEvent(input$diet_file, {
    req(input$diet_file)
    ext <- tolower(tools::file_ext(input$diet_file$name))
    df_up <- if (ext %in% c("xlsx", "xls")) {
      as.data.frame(readxl::read_excel(input$diet_file$datapath))
    } else {
      utils::read.csv(input$diet_file$datapath, fileEncoding = "UTF-8", stringsAsFactors = FALSE)
    }
    diet_rv$raw <- df_up
    diet_rv$manual_overrides <- character(0)
  })

  output$diet_col_selectors <- renderUI({
    cols <- names(diet_rv$raw)
    pick_def <- function(cands) {
      h <- intersect(cands, cols)
      if (length(h) > 0L) h[1L] else cols[1L]
    }
    tagList(
      selectInput("d_id", "Columna Participante / ID:", choices = cols, selected = pick_def(c("participant_id", "id", "ID"))),
      selectInput("d_day", "Columna D\u00eda / Day:", choices = cols, selected = pick_def(c("day", "dia"))),
      selectInput("d_code", "Columna C\u00f3digo TPCA:", choices = c("(Ninguna)" = "", cols),
                  selected = if ("food_code" %in% cols) "food_code" else ""),
      selectInput("d_name", "Columna Nombre Alimento:", choices = c("(Ninguna)" = "", cols),
                  selected = if ("food_name" %in% cols) "food_name" else ""),
      selectInput("d_grams", "Columna Gramos / Grams:", choices = cols, selected = pick_def(c("grams", "gramos", "peso"))),
      selectInput("d_meal", "Columna Tiempo Comida:", choices = c("(Ninguna)" = "", cols),
                  selected = if ("meal" %in% cols) "meal" else "")
    )
  })

  diet_matched <- reactive({
    req(input$d_id, input$d_grams)
    cc <- if (nzchar(input$d_code)) input$d_code else NULL
    fc <- if (nzchar(input$d_name)) input$d_name else NULL
    req(!is.null(cc) || !is.null(fc))
    mm <- if (length(diet_rv$manual_overrides) > 0L) diet_rv$manual_overrides else NULL
    PeruFoodComp::food_match(diet_rv$raw, food_col = fc, code_col = cc, manual_map = mm)
  })

  output$diet_manual_ui <- renderUI({
    m <- diet_matched()
    unm <- m[is.na(m$matched_record_id), , drop = FALSE]
    if (nrow(unm) == 0L) {
      return(tags$p(class = "text-success small", "100% de registros vinculados sin ambig\u00fcedad."))
    }
    raw_lbls <- if (nzchar(input$d_name)) as.character(unm[[input$d_name]]) else as.character(unm[[input$d_code]])
    raw_lbls <- unique(raw_lbls[!is.na(raw_lbls) & nzchar(raw_lbls)])
    tagList(
      selectInput("d_man_raw", "Registro pendiente / Unlinked item:", choices = raw_lbls),
      selectizeInput("d_man_target", "Asignar c\u00f3digo TPCA:", choices = food_choices),
      actionButton("d_btn_apply_map", "Vincular manualmente / Apply", class = "btn-sm btn-warning w-100")
    )
  })

  observeEvent(input$d_btn_apply_map, {
    req(input$d_man_raw, input$d_man_target)
    cur <- diet_rv$manual_overrides
    cur[[input$d_man_raw]] <- input$d_man_target
    diet_rv$manual_overrides <- cur
  })

  diet_intake <- reactive({
    m <- diet_matched()
    mc <- if (!is.null(input$d_meal) && nzchar(input$d_meal)) input$d_meal else NULL
    suppressWarnings(PeruFoodComp::intake_calculate(
      m,
      id_col = input$d_id,
      day_col = input$d_day,
      grams_col = input$d_grams,
      meal_col = mc
    ))
  })

  output$diet_warning_banner <- renderUI({
    ik <- diet_intake()
    n_un <- sum(!ik$.linked)
    if (n_un == 0L) return(NULL)
    div(
      class = "alert alert-warning py-2 small",
      tags$strong("Atenci\u00f3n epidemiol\u00f3gica: "),
      sprintf("%d registro(s) a\u00fan no est\u00e1n vinculados a un c\u00f3digo TPCA \u00fanico. Utilice el panel lateral de revisi\u00f3n manual antes de interpretar los totales.", n_un)
    )
  })

  output$diet_match_tbl <- DT::renderDT({
    DT::datatable(diet_matched(), rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
  })
  output$diet_cov_tbl <- DT::renderDT({
    DT::datatable(PeruFoodComp::intake_coverage(diet_intake())$linkage_coverage,
                  rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })
  output$diet_pday_tbl <- DT::renderDT({
    DT::datatable(suppressWarnings(PeruFoodComp::intake_summary(diet_intake(), by = "person_day")),
                  rownames = FALSE, options = list(pageLength = 12, scrollX = TRUE))
  })
  output$diet_pers_tbl <- DT::renderDT({
    DT::datatable(suppressWarnings(PeruFoodComp::intake_summary(diet_intake(), by = "person")),
                  rownames = FALSE, options = list(pageLength = 12, scrollX = TRUE))
  })
  output$diet_grp_tbl <- DT::renderDT({
    DT::datatable(PeruFoodComp::intake_groups(diet_intake(), by = "sample"),
                  rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })

  diet_src_fig_obj <- reactive({
    PeruFoodComp::plot_sources(diet_intake(), nutrient = input$diet_src_nut, lang = lang())
  })
  output$diet_src_plot <- renderPlot(diet_src_fig_obj())
  register_fig_downloads(output, "diet_fig_src", diet_src_fig_obj, "PeruFoodComp_dietary_sources")

  output$diet_src_tbl <- DT::renderDT({
    DT::datatable(PeruFoodComp::intake_sources(diet_intake(), nutrient = input$diet_src_nut),
                  rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
  })
  output$diet_qc_tbl <- DT::renderDT({
    cc <- if (!is.null(input$d_code) && nzchar(input$d_code)) input$d_code else NULL
    fc <- if (!is.null(input$d_name) && nzchar(input$d_name)) input$d_name else NULL
    qc <- PeruFoodComp::intake_check(diet_rv$raw, id_col = input$d_id, day_col = input$d_day,
                                     code_col = cc, food_col = fc, grams_col = input$d_grams)
    DT::datatable(qc$summary, rownames = FALSE, options = list(dom = "t"))
  })

  output$diet_rcode <- renderText({
    req(input$d_id, input$d_grams)
    sprintf(
      'library(PeruFoodComp)\nmatched <- food_match(survey_df, food_col = "%s", code_col = "%s")\nintk <- intake_calculate(matched, id_col = "%s", day_col = "%s", grams_col = "%s")\nintake_summary(intk, by = "person_day")\nintake_sources(intk, nutrient = "%s")\nplot_sources(intk, nutrient = "%s")',
      ifelse(nzchar(input$d_name), input$d_name, "food_name"),
      ifelse(nzchar(input$d_code), input$d_code, "food_code"),
      input$d_id, input$d_day, input$d_grams, input$diet_src_nut, input$diet_src_nut
    )
  })

  output$diet_dl_xlsx <- downloadHandler(
    filename = function() "PeruFoodComp_dietary_intake.xlsx",
    content = function(file) {
      PeruFoodComp::data_export(
        suppressWarnings(PeruFoodComp::intake_summary(diet_intake(), by = "person_day")),
        path = file, format = "xlsx"
      )
    }
  )

  # 8. FOOD ANALYTICS ----------------------------------------------------------
  an_grps <- reactive(if (length(input$an_groups) > 0) input$an_groups else NULL)

  output$an_stats_tbl <- DT::renderDT({
    req(length(input$an_multi_nuts) >= 1L)
    st <- PeruFoodComp::food_stats(nutrients = input$an_multi_nuts, by_group = TRUE,
                                   type = input$an_type, groups = an_grps())
    DT::datatable(st, rownames = FALSE, options = list(pageLength = 15, scrollX = TRUE))
  })

  an_dist_obj <- reactive({
    PeruFoodComp::plot_density(nutrient = input$an_dist_nut, groups = an_grps(),
                               type = input$an_type, log_scale = isTRUE(input$an_log), lang = lang())
  })
  output$an_dist_plot <- renderPlot(an_dist_obj())
  register_fig_downloads(output, "an_fig_dist", an_dist_obj, "PeruFoodComp_distribution")

  an_cor_obj <- reactive({
    req(length(input$an_multi_nuts) >= 2L)
    PeruFoodComp::plot_correlation(nutrients = input$an_multi_nuts, method = input$an_cor_method,
                                   type = input$an_type, groups = an_grps(), lang = lang())
  })
  output$an_cor_plot <- renderPlot(an_cor_obj())
  register_fig_downloads(output, "an_fig_cor", an_cor_obj, "PeruFoodComp_correlations")

  output$an_cor_tbl <- DT::renderDT({
    req(length(input$an_multi_nuts) >= 2L)
    cr <- PeruFoodComp::food_correlation(nutrients = input$an_multi_nuts, method = input$an_cor_method,
                                         type = input$an_type, groups = an_grps())
    DT::datatable(cr$pairs, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
  })

  an_pca_res <- reactive({
    req(length(input$an_multi_nuts) >= 3L)
    PeruFoodComp::food_pca(nutrients = input$an_multi_nuts, type = input$an_type, groups = an_grps())
  })
  an_pca_obj <- reactive({
    PeruFoodComp::plot_pca(an_pca_res(), lang = lang())
  })
  output$an_pca_plot <- renderPlot(an_pca_obj())
  register_fig_downloads(output, "an_fig_pca", an_pca_obj, "PeruFoodComp_pca")

  output$an_pca_var_tbl <- DT::renderDT({
    DT::datatable(an_pca_res()$variance, rownames = FALSE, options = list(dom = "t"))
  })

  an_clust_res <- reactive({
    req(length(input$an_multi_nuts) >= 2L)
    PeruFoodComp::food_cluster(nutrients = input$an_multi_nuts, k = input$an_k,
                               type = input$an_type, groups = an_grps())
  })
  output$an_clust_cent <- DT::renderDT({
    DT::datatable(an_clust_res()$centroids, rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })
  output$an_clust_items <- DT::renderDT({
    DT::datatable(an_clust_res()$assignments, rownames = FALSE, options = list(pageLength = 10, scrollX = TRUE))
  })

  output$an_rcode <- renderText({
    n_str <- paste(sprintf('"%s"', input$an_multi_nuts), collapse = ", ")
    sprintf(
      'library(PeruFoodComp)\nnuts <- c(%s)\nfood_stats(nutrients = nuts, type = "%s")\nplot_correlation(nutrients = nuts, method = "%s", type = "%s")\npca <- food_pca(nutrients = nuts, type = "%s")\nplot_pca(pca)\nfood_cluster(nutrients = nuts, k = %d, type = "%s")$centroids',
      n_str, input$an_type, input$an_cor_method, input$an_type, input$an_type, input$an_k, input$an_type
    )
  })

  # 9. DATA QUALITY ------------------------------------------------------------
  dq_heat_obj <- reactive(PeruFoodComp::plot_missing(by_group = TRUE, type = "all", lang = lang()))
  output$dq_heat_plot <- renderPlot(dq_heat_obj())
  register_fig_downloads(output, "dq_fig_heat", dq_heat_obj, "PeruFoodComp_coverage_heatmap")

  output$dq_missing_tbl <- DT::renderDT({
    DT::datatable(PeruFoodComp::data_missing(type = "all"), rownames = FALSE,
                  options = list(pageLength = 22, scrollX = TRUE))
  })
  output$dq_val_sum <- DT::renderDT({
    DT::datatable(PeruFoodComp::data_validate()$summary, rownames = FALSE, options = list(dom = "t"))
  })
  output$dq_energy_tbl <- DT::renderDT({
    DT::datatable(PeruFoodComp::data_check_energy(), rownames = FALSE,
                  options = list(pageLength = 12, scrollX = TRUE))
  })

  output$dq_audit_sum <- DT::renderDT({
    p <- system.file("extdata", "audit_discrepancy_summary.csv", package = "PeruFoodComp")
    if (!nzchar(p) && file.exists("../../inst/extdata/audit_discrepancy_summary.csv")) {
      p <- "../../inst/extdata/audit_discrepancy_summary.csv"
    }
    df_a <- if (nzchar(p) && file.exists(p)) utils::read.csv(p, fileEncoding = "UTF-8") else data.frame()
    DT::datatable(df_a, rownames = FALSE, options = list(dom = "t", scrollX = TRUE))
  })

  output$dq_audit_flags <- DT::renderDT({
    p <- system.file("extdata", "audit_flagged_records.csv", package = "PeruFoodComp")
    if (!nzchar(p) && file.exists("../../inst/extdata/audit_flagged_records.csv")) {
      p <- "../../inst/extdata/audit_flagged_records.csv"
    }
    df_f <- if (nzchar(p) && file.exists(p)) utils::read.csv(p, fileEncoding = "UTF-8") else data.frame()
    DT::datatable(df_f, rownames = FALSE, options = list(pageLength = 12, scrollX = TRUE))
  })

  # 10. DATA DOWNLOAD ----------------------------------------------------------
  output$dl_dict_preview <- DT::renderDT({
    DT::datatable(PeruFoodComp::data_dictionary("both"), rownames = FALSE,
                  options = list(pageLength = 15, scrollX = TRUE))
  })

  output$dl_full_xlsx <- downloadHandler(
    filename = function() "PeruFoodComp_tpca2023.xlsx",
    content = function(file) PeruFoodComp::data_export(PeruFoodComp::tpca2023, path = file, format = "xlsx")
  )
  output$dl_full_csv <- downloadHandler(
    filename = function() "PeruFoodComp_tpca2023.csv",
    content = function(file) PeruFoodComp::data_export(PeruFoodComp::tpca2023, path = file, format = "csv", include_metadata = FALSE)
  )
  output$dl_full_rds <- downloadHandler(
    filename = function() "PeruFoodComp_tpca2023.rds",
    content = function(file) PeruFoodComp::data_export(PeruFoodComp::tpca2023, path = file, format = "rds")
  )
  output$dl_dict_xlsx <- downloadHandler(
    filename = function() "PeruFoodComp_data_dictionary.xlsx",
    content = function(file) PeruFoodComp::data_export(PeruFoodComp::data_dictionary("both"), path = file, format = "xlsx")
  )
  output$dl_cit_bib <- downloadHandler(
    filename = function() "PeruFoodComp_TPCA2023_citations.bib",
    content = function(file) writeLines(PeruFoodComp::food_citation("bibtex", print = FALSE), con = file)
  )
  output$dl_meta_txt <- downloadHandler(
    filename = function() "PeruFoodComp_TPCA2023_metadata.txt",
    content = function(file) {
      txt <- utils::capture.output(utils::str(PeruFoodComp::food_metadata()))
      writeLines(c(PeruFoodComp::food_citation("both", print = FALSE), "", txt), con = file)
    }
  )

  # 11. ABOUT AND CREDITS ------------------------------------------------------
  output$cred_citation_box <- renderText({
    PeruFoodComp::food_citation("both", print = FALSE)
  })
}

shinyApp(ui = ui, server = server)
