# ==============================================================================
# 04_generate_visual_identity.R
# Generates original scientific visual identity assets for PeruFoodComp:
# - Hexagonal R package logo (light & dark variants, SVG & PNG)
# - Horizontal banner logo (light & dark variants, SVG & PNG)
# - Favicon (SVG & PNG)
# Copies web assets to inst/shiny/www/ for PeruFoodComp Explorer.
# ==============================================================================

options(encoding = "UTF-8")
suppressPackageStartupMessages({
  library(ggplot2)
  library(grid)
})

dir.create("man/figures", recursive = TRUE, showWarnings = FALSE)
dir.create("inst/shiny/www", recursive = TRUE, showWarnings = FALSE)

# 1. Clean Vector SVG Generators -----------------------------------------------
make_hex_svg <- function(dark = FALSE) {
  bg_fill    <- if (dark) "#0F172A" else "#1B263B"
  rim_stroke <- if (dark) "#E09F3E" else "#C81D25"
  inner_rim  <- if (dark) "#2A9D8F" else "#E09F3E"
  txt_main   <- "#F8FAFC"
  txt_sub    <- "#E09F3E"

  paste0(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 278" width="240" height="278">',
    '<defs>',
    '<linearGradient id="hexGrad" x1="0%" y1="0%" x2="100%" y2="100%">',
    '<stop offset="0%" stop-color="', bg_fill, '"/>',
    '<stop offset="100%" stop-color="#1E3A5F"/>',
    '</linearGradient>',
    '</defs>',
    # Outer Hexagon
    '<polygon points="120,6 232,71 232,207 120,272 8,207 8,71" fill="url(#hexGrad)" stroke="', rim_stroke, '" stroke-width="8" stroke-linejoin="round"/>',
    '<polygon points="120,16 223,76 223,202 120,262 17,202 17,76" fill="none" stroke="', inner_rim, '" stroke-width="2" stroke-opacity="0.65"/>',
    # Andean agricultural terraces & data distribution curves
    '<path d="M 38 158 Q 80 128 120 144 T 202 132" fill="none" stroke="#2A9D8F" stroke-width="3.5" stroke-linecap="round"/>',
    '<path d="M 46 170 Q 86 146 120 158 T 194 148" fill="none" stroke="#E09F3E" stroke-width="2.5" stroke-opacity="0.85" stroke-linecap="round"/>',
    # Data science bar & molecular node motif (nutrition + analytics)
    '<rect x="68" y="96" width="14" height="44" rx="3" fill="#2A9D8F"/>',
    '<rect x="92" y="76" width="14" height="64" rx="3" fill="#E09F3E"/>',
    '<rect x="116" y="58" width="14" height="82" rx="3" fill="#C81D25"/>',
    '<rect x="140" y="82" width="14" height="58" rx="3" fill="#56B4E9"/>',
    '<rect x="164" y="102" width="14" height="38" rx="3" fill="#2A9D8F"/>',
    # Connected molecular / correlation nodes
    '<polyline points="75,90 99,70 123,52 147,76 171,96" fill="none" stroke="#F8FAFC" stroke-width="2"/>',
    '<circle cx="75" cy="90" r="4" fill="#F8FAFC"/>',
    '<circle cx="99" cy="70" r="4" fill="#E09F3E"/>',
    '<circle cx="123" cy="52" r="4.8" fill="#F8FAFC" stroke="#C81D25" stroke-width="2"/>',
    '<circle cx="147" cy="76" r="4" fill="#56B4E9"/>',
    '<circle cx="171" cy="96" r="4" fill="#F8FAFC"/>',
    # Typography
    '<text x="120" y="202" text-anchor="middle" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-weight="800" font-size="22" fill="', txt_main, '" letter-spacing="0.5">PeruFoodComp</text>',
    '<text x="120" y="223" text-anchor="middle" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-weight="600" font-size="10.5" fill="', txt_sub, '" letter-spacing="1.4">NUTRITION &amp; DATA SCIENCE</text>',
    '<text x="120" y="242" text-anchor="middle" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-weight="500" font-size="9.5" fill="#94A3B8">TPCA 2023 \u2022 R</text>',
    '</svg>'
  )
}

make_horizontal_svg <- function(dark = FALSE) {
  bg_card   <- if (dark) "#0F172A" else "#FFFFFF"
  txt_title <- if (dark) "#F8FAFC" else "#1B263B"
  txt_sub   <- if (dark) "#CBD5E1" else "#415A77"
  border_c  <- if (dark) "#334155" else "#E2E8F0"

  paste0(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 620 130" width="620" height="130">',
    '<rect x="2" y="2" width="616" height="126" rx="14" fill="', bg_card, '" stroke="', border_c, '" stroke-width="2"/>',
    # Mini Hex emblem on the left
    '<polygon points="68,14 114,40 114,90 68,116 22,90 22,40" fill="#1B263B" stroke="#C81D25" stroke-width="4.5"/>',
    '<rect x="42" y="58" width="8" height="24" rx="2" fill="#2A9D8F"/>',
    '<rect x="55" y="46" width="8" height="36" rx="2" fill="#E09F3E"/>',
    '<rect x="68" y="34" width="8" height="48" rx="2" fill="#C81D25"/>',
    '<rect x="81" y="50" width="8" height="32" rx="2" fill="#56B4E9"/>',
    '<path d="M 34 90 Q 68 78 102 86" fill="none" stroke="#E09F3E" stroke-width="2.5"/>',
    # Brand Text
    '<text x="138" y="54" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-weight="800" font-size="32" fill="', txt_title, '">PeruFood<tspan fill="#C81D25">Comp</tspan></text>',
    '<text x="140" y="81" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-weight="600" font-size="14.5" fill="', txt_sub, '">Peruvian Food Composition Data and Analysis Tools</text>',
    '<text x="140" y="103" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-weight="500" font-size="11.5" fill="#2A9D8F">TPCA 2023 \u2022 Nutritional Epidemiology \u2022 PeruFoodComp Explorer</text>',
    '</svg>'
  )
}

make_favicon_svg <- function() {
  paste0(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">',
    '<polygon points="32,3 58,18 58,46 32,61 6,46 6,18" fill="#1B263B" stroke="#C81D25" stroke-width="4"/>',
    '<rect x="16" y="28" width="6" height="16" rx="1.5" fill="#2A9D8F"/>',
    '<rect x="25" y="20" width="6" height="24" rx="1.5" fill="#E09F3E"/>',
    '<rect x="34" y="13" width="6" height="31" rx="1.5" fill="#C81D25"/>',
    '<rect x="43" y="23" width="6" height="21" rx="1.5" fill="#56B4E9"/>',
    '<path d="M 13 48 Q 32 41 51 46" fill="none" stroke="#E09F3E" stroke-width="2.5"/>',
    '</svg>'
  )
}

writeLines(make_hex_svg(FALSE),        "man/figures/logo.svg", useBytes = TRUE)
writeLines(make_hex_svg(TRUE),         "man/figures/logo-dark.svg", useBytes = TRUE)
writeLines(make_horizontal_svg(FALSE), "man/figures/logo-horizontal.svg", useBytes = TRUE)
writeLines(make_horizontal_svg(TRUE),  "man/figures/logo-horizontal-dark.svg", useBytes = TRUE)
writeLines(make_favicon_svg(),         "man/figures/favicon.svg", useBytes = TRUE)

# Copy web SVG assets to inst/shiny/www/
file.copy("man/figures/logo.svg", "inst/shiny/www/logo.svg", overwrite = TRUE)
file.copy("man/figures/logo-dark.svg", "inst/shiny/www/logo-dark.svg", overwrite = TRUE)
file.copy("man/figures/logo-horizontal.svg", "inst/shiny/www/logo-horizontal.svg", overwrite = TRUE)
file.copy("man/figures/favicon.svg", "inst/shiny/www/favicon.svg", overwrite = TRUE)

# 2. High-Resolution PNG Renderers via native ggplot2/grid ---------------------
render_hex_png <- function(path, dark = FALSE, width_px = 600, height_px = 695) {
  bg_fill <- if (dark) "#0F172A" else "#1B263B"
  rim_col <- if (dark) "#E09F3E" else "#C81D25"
  in_col  <- if (dark) "#2A9D8F" else "#E09F3E"

  angles <- seq(pi / 2, 2 * pi + pi / 2, length.out = 7)
  hex_outer <- data.frame(x = cos(angles), y = sin(angles))
  hex_inner <- data.frame(x = 0.93 * cos(angles), y = 0.93 * sin(angles))

  bars <- data.frame(
    xmin = c(-0.46, -0.25, -0.04, 0.17, 0.38) - 0.06,
    xmax = c(-0.46, -0.25, -0.04, 0.17, 0.38) + 0.06,
    ymin = rep(-0.08, 5),
    ymax = c(0.24, 0.40, 0.56, 0.35, 0.20),
    col  = c("#2A9D8F", "#E09F3E", "#C81D25", "#56B4E9", "#2A9D8F")
  )
  nodes <- data.frame(
    x = c(-0.46, -0.25, -0.04, 0.17, 0.38),
    y = c(0.30, 0.46, 0.62, 0.41, 0.26)
  )
  curve_x <- seq(-0.68, 0.68, length.out = 80)
  curve1 <- data.frame(x = curve_x, y = -0.17 + 0.06 * sin(curve_x * 3.5))
  curve2 <- data.frame(x = curve_x * 0.92, y = -0.25 + 0.05 * sin(curve_x * 3.5 + 0.5))

  p <- ggplot() +
    geom_polygon(data = hex_outer, aes(x, y), fill = bg_fill, color = rim_col, linewidth = 3.2) +
    geom_polygon(data = hex_inner, aes(x, y), fill = NA, color = in_col, linewidth = 0.8, alpha = 0.7) +
    geom_rect(data = bars, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = I(col))) +
    geom_line(data = nodes, aes(x, y), color = "#F8FAFC", linewidth = 0.9) +
    geom_point(data = nodes, aes(x, y), color = "#F8FAFC", size = 2.6) +
    geom_line(data = curve1, aes(x, y), color = "#2A9D8F", linewidth = 1.4) +
    geom_line(data = curve2, aes(x, y), color = "#E09F3E", linewidth = 1.0) +
    annotate("text", x = 0, y = -0.44, label = "PeruFoodComp", color = "#F8FAFC",
             fontface = "bold", size = 6.2) +
    annotate("text", x = 0, y = -0.59, label = "NUTRITION & DATA SCIENCE", color = "#E09F3E",
             fontface = "bold", size = 2.6) +
    annotate("text", x = 0, y = -0.72, label = "TPCA 2023 | R", color = "#94A3B8", size = 2.4) +
    coord_equal(xlim = c(-1.06, 1.06), ylim = c(-1.08, 1.08), expand = FALSE) +
    theme_void()

  ggsave(path, plot = p, width = width_px / 150, height = height_px / 150, dpi = 150, bg = "transparent")
}

render_horiz_png <- function(path, dark = FALSE) {
  bg_c  <- if (dark) "#0F172A" else "#FFFFFF"
  txt_c <- if (dark) "#F8FAFC" else "#1B263B"
  sub_c <- if (dark) "#CBD5E1" else "#415A77"
  brd_c <- if (dark) "#334155" else "#CBD5E1"

  angles <- seq(pi / 2, 2 * pi + pi / 2, length.out = 7)
  hex_df <- data.frame(x = 0.65 + 0.42 * cos(angles), y = 0.5 + 0.42 * sin(angles))
  bars <- data.frame(
    xmin = c(0.45, 0.56, 0.67, 0.78),
    xmax = c(0.52, 0.63, 0.74, 0.85),
    ymin = rep(0.36, 4),
    ymax = c(0.54, 0.64, 0.75, 0.58),
    col  = c("#2A9D8F", "#E09F3E", "#C81D25", "#56B4E9")
  )

  p <- ggplot() +
    annotate("rect", xmin = 0.02, xmax = 4.98, ymin = 0.02, ymax = 0.98, fill = bg_c, color = brd_c, linewidth = 1) +
    geom_polygon(data = hex_df, aes(x, y), fill = "#1B263B", color = "#C81D25", linewidth = 1.6) +
    geom_rect(data = bars, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = I(col))) +
    annotate("text", x = 1.25, y = 0.66, label = "PeruFoodComp", hjust = 0,
             color = txt_c, fontface = "bold", size = 7.5) +
    annotate("text", x = 1.25, y = 0.42, label = "Peruvian Food Composition Data and Analysis Tools",
             hjust = 0, color = sub_c, fontface = "bold", size = 3.6) +
    annotate("text", x = 1.25, y = 0.22, label = "TPCA 2023  |  Nutritional Epidemiology  |  PeruFoodComp Explorer",
             hjust = 0, color = "#2A9D8F", size = 3.0) +
    coord_equal(xlim = c(0, 5), ylim = c(0, 1), expand = FALSE) +
    theme_void()

  ggsave(path, plot = p, width = 6.2, height = 1.3, dpi = 150, bg = "transparent")
}

render_hex_png("man/figures/logo.png", dark = FALSE, width_px = 360, height_px = 417)
render_hex_png("man/figures/logo-dark.png", dark = TRUE, width_px = 360, height_px = 417)
render_hex_png("man/figures/favicon.png", dark = FALSE, width_px = 96, height_px = 110)
render_horiz_png("man/figures/logo-horizontal.png", dark = FALSE)
render_horiz_png("man/figures/logo-horizontal-dark.png", dark = TRUE)

file.copy("man/figures/logo.png", "inst/shiny/www/logo.png", overwrite = TRUE)
file.copy("man/figures/favicon.png", "inst/shiny/www/favicon.png", overwrite = TRUE)

cat("Generated all SVG and PNG visual identity assets in man/figures/ and inst/shiny/www/.\n")
