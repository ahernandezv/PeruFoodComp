# ==============================================================================
# 04_generate_visual_identity.R
# Generates vector SVG visual identity assets for PeruFoodComp matching the
# Peruvian Food Composition Data aesthetic (Peru map silhouette, Andean corn,
# potato, quinoa grains, avocado, nutrient composition matrix E-P-F-C-Fi-Fe,
# trend line & bar chart, "PeruFoodComp" + "Peruvian Food Composition Data",
# strictly WITHOUT any year). Also processes transparent-background PNG assets.
# ==============================================================================

options(encoding = "UTF-8")

dir.create("man/figures", recursive = TRUE, showWarnings = FALSE)
dir.create("inst/shiny/www", recursive = TRUE, showWarnings = FALSE)

# Stylized geographic vector path of Peru (scaled inside viewBox 500x560)
peru_map_path <- paste(
  "M 176,72 L 191,64 L 200,76 L 214,83 L 228,82 L 236,92 L 225,104",
  "L 234,118 L 221,132 L 215,146 L 228,162 L 232,179 L 244,191",
  "L 239,208 L 248,224 L 236,242 L 221,254 L 204,246 L 188,230",
  "L 172,208 L 158,186 L 147,162 L 138,144 L 131,126 L 141,114",
  "L 150,122 L 159,112 L 156,96 L 167,85 Z"
)

make_hex_svg <- function(dark = FALSE) {
  bg_fill    <- if (dark) "#0D1B2A" else "#FFFFFF"
  border_col <- if (dark) "#D62828" else "#C8102E"
  map_col    <- if (dark) "#2B9EB3" else "#76D1D0"
  arc_col    <- if (dark) "#38BDF8" else "#76D1D0"
  hdr_bg     <- if (dark) "#134E5E" else "#0D4A52"
  word_p1    <- if (dark) "#F8FAFC" else "#0D2C40"
  word_p2    <- if (dark) "#2EC4B6" else "#0E7C82"
  sub_col    <- if (dark) "#E2E8F0" else "#0D2C40"

  # 4 rows x 6 cols heatmap cells (x from 232 to 392, y from 148 to 236)
  cell_shades_light <- c(
    "#9ADBD9", "#BCEAE8", "#189E9A", "#0E9490", "#6BC8C6", "#9ADBD9",
    "#D4F2F0", "#9ADBD9", "#6BC8C6", "#9ADBD9", "#6BC8C6", "#D4F2F0",
    "#189E9A", "#12A59E", "#BCEAE8", "#D4F2F0", "#BCEAE8", "#EAF9F8",
    "#9ADBD9", "#CBEFED", "#EAF9F8", "#EAF9F8", "#F2FBFB", "#F7FDFD"
  )
  cell_shades_dark <- c(
    "#1E6B7B", "#164E63", "#2EC4B6", "#14B8A6", "#227C8D", "#1E6B7B",
    "#123849", "#1E6B7B", "#227C8D", "#1E6B7B", "#227C8D", "#123849",
    "#2EC4B6", "#14B8A6", "#164E63", "#123849", "#164E63", "#0F293A",
    "#1E6B7B", "#153E52", "#102C3E", "#102C3E", "#0E2434", "#0D1F2E"
  )
  shades <- if (dark) cell_shades_dark else cell_shades_light

  hdr_labels <- c("E", "P", "F", "C", "Fi", "Fe")
  hdr_svg <- paste(vapply(seq_along(hdr_labels), function(j) {
    xj <- 228 + (j - 1) * 28
    paste0(
      '<rect x="', xj, '" y="120" width="26" height="22" rx="3" fill="', hdr_bg, '"/>',
      '<text x="', xj + 13, '" y="135" text-anchor="middle" font-family="Segoe UI, Roboto, Arial, sans-serif" font-weight="700" font-size="12" fill="#FFFFFF">', hdr_labels[j], '</text>'
    )
  }, character(1)), collapse = "")

  grid_svg <- ""
  idx <- 1L
  for (r in 1:4) {
    yr <- 145 + (r - 1) * 22
    for (j in 1:6) {
      xj <- 228 + (j - 1) * 28
      grid_svg <- paste0(
        grid_svg,
        '<rect x="', xj, '" y="', yr, '" width="26" height="20" fill="', shades[idx], '"/>'
      )
      idx <- idx + 1L
    }
  }

  # Quinoa grain cluster dots
  qx <- c(186, 196, 206, 216, 179, 190, 201, 212, 223, 173, 184, 195, 206, 217, 228)
  qy <- c(278, 276, 278, 281, 288, 286, 287, 289, 291, 298, 297, 298, 298, 299, 299)
  quinoa_svg <- paste(
    sprintf('<circle cx="%d" cy="%d" r="4.2" fill="#E09F3E" stroke="#FFFFFF" stroke-width="1"/>', qx, qy),
    collapse = ""
  )

  paste0(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 500 560" width="500" height="560">',
    '<defs>',
    '<linearGradient id="barGrad" x1="0%" y1="0%" x2="0%" y2="100%">',
    '<stop offset="0%" stop-color="#19A7A0"/>',
    '<stop offset="100%" stop-color="#0B6468"/>',
    '</linearGradient>',
    '<linearGradient id="ruleGrad" x1="0%" y1="0%" x2="100%" y2="0%">',
    '<stop offset="0%" stop-color="#1CA7A6"/>',
    '<stop offset="50%" stop-color="#0D4A52"/>',
    '<stop offset="100%" stop-color="#1CA7A6"/>',
    '</linearGradient>',
    '</defs>',

    # Rounded Vertical Hexagon Badge
    '<path d="M 232,16 Q 250,6 268,16 L 446,119 Q 464,129 464,150 L 464,410 Q 464,431 446,441 L 268,544 Q 250,554 232,544 L 54,441 Q 36,431 36,410 L 36,150 Q 36,129 54,119 Z" ',
    'fill="', bg_fill, '" stroke="', border_col, '" stroke-width="20" stroke-linejoin="round"/>',

    # Soft decorative left arc
    '<path d="M 82,250 A 135,135 0 0,1 132,150 L 122,166 A 118,118 0 0,0 95,250 Z" fill="', arc_col, '" opacity="0.55"/>',

    # Silhouette Map of Peru
    '<path d="', peru_map_path, '" fill="', map_col, '" opacity="0.88"/>',

    # Food Composition Heatmap Table (E, P, F, C, Fi, Fe)
    hdr_svg,
    grid_svg,

    # Rising Analytical Bar Chart (right)
    '<rect x="314" y="264" width="20" height="26" rx="2" fill="#67C7C5"/>',
    '<rect x="340" y="251" width="20" height="39" rx="2" fill="#29ABA7"/>',
    '<rect x="366" y="236" width="20" height="54" rx="2" fill="url(#barGrad)"/>',
    '<rect x="392" y="216" width="20" height="74" rx="2" fill="url(#barGrad)"/>',

    # Ascending Trend Line with Nodes
    '<polyline points="274,244 296,225 318,233 342,204 370,213 398,180" fill="none" stroke="#0E7C82" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
    '<circle cx="274" cy="244" r="6" fill="#0E7C82"/>',
    '<circle cx="296" cy="225" r="8" fill="#0E7C82"/>',
    '<circle cx="318" cy="233" r="8" fill="#0E7C82"/>',
    '<circle cx="342" cy="204" r="9" fill="#14969B"/>',
    '<circle cx="370" cy="213" r="9" fill="#0E7C82"/>',
    '<circle cx="398" cy="180" r="10" fill="#17A5A3"/>',

    # Smooth Teal Wave Base under Chart
    '<path d="M 262,296 Q 305,278 352,292 T 422,288 Q 392,308 346,300 T 262,296 Z" fill="#0E8A8B"/>',

    # Andean Corn Cob (Choclo) + Green Husk Leaves
    '<g transform="translate(152,175) rotate(-14)">',
    '<ellipse cx="0" cy="36" rx="20" ry="44" fill="#FBBF24"/>',
    '<line x1="-8" y1="-2" x2="-8" y2="74" stroke="#FEF3C7" stroke-width="2"/>',
    '<line x1="0" y1="-5" x2="0" y2="76" stroke="#FEF3C7" stroke-width="2"/>',
    '<line x1="8" y1="-2" x2="8" y2="74" stroke="#FEF3C7" stroke-width="2"/>',
    '<line x1="-18" y1="12" x2="18" y2="12" stroke="#FEF3C7" stroke-width="2"/>',
    '<line x1="-20" y1="26" x2="20" y2="26" stroke="#FEF3C7" stroke-width="2"/>',
    '<line x1="-20" y1="40" x2="20" y2="40" stroke="#FEF3C7" stroke-width="2"/>',
    '<line x1="-18" y1="54" x2="18" y2="54" stroke="#FEF3C7" stroke-width="2"/>',
    '</g>',
    '<path d="M 112,198 Q 138,214 156,262 Q 126,252 112,198 Z" fill="#2D8A25"/>',
    '<path d="M 78,252 Q 112,232 146,266 Q 108,276 78,252 Z" fill="#3FA133"/>',
    '<path d="M 192,194 Q 198,232 184,268 Q 168,242 192,194 Z" fill="#23761C"/>',

    # Halved Peruvian Avocado (Palta)
    '<g transform="translate(236,252) rotate(-28)">',
    '<ellipse cx="0" cy="0" rx="31" ry="44" fill="#1E6B24"/>',
    '<ellipse cx="3" cy="0" rx="26" ry="39" fill="#DCE775"/>',
    '<ellipse cx="3" cy="0" rx="22" ry="34" fill="#E6EE9C"/>',
    '<ellipse cx="4" cy="7" rx="13" ry="17" fill="#7C471E"/>',
    '<ellipse cx="1" cy="3" rx="4" ry="6" fill="#A46331" opacity="0.65"/>',
    '</g>',

    # Peruvian Native Potato (Papa)
    '<g transform="translate(154,276) rotate(-18)">',
    '<ellipse cx="0" cy="0" rx="45" ry="26" fill="#DEA04E" stroke="#C58333" stroke-width="2"/>',
    '<ellipse cx="0" cy="6" rx="42" ry="20" fill="#CD8B3B" opacity="0.35"/>',
    '<ellipse cx="-22" cy="-6" rx="3" ry="2" fill="#8D551A"/>',
    '<ellipse cx="-6" cy="4" rx="3.2" ry="2" fill="#8D551A"/>',
    '<ellipse cx="12" cy="-8" rx="3" ry="2" fill="#8D551A"/>',
    '<ellipse cx="24" cy="3" rx="3" ry="2" fill="#8D551A"/>',
    '<ellipse cx="-14" cy="11" rx="2.8" ry="1.8" fill="#8D551A"/>',
    '</g>',

    # Quinoa / Kiwicha Golden Seeds
    quinoa_svg,

    # Wordmark: PeruFoodComp
    '<text x="250" y="366" text-anchor="middle" font-family="Segoe UI, Montserrat, Roboto, Helvetica, Arial, sans-serif" font-weight="800" font-size="47" letter-spacing="-0.5">',
    '<tspan fill="', word_p1, '">PeruFood</tspan><tspan fill="', word_p2, '">Comp</tspan>',
    '</text>',

    # Divider Rule
    '<rect x="122" y="384" width="256" height="4" rx="2" fill="url(#ruleGrad)"/>',

    # Subtitle in English (NO YEAR!)
    '<text x="250" y="422" text-anchor="middle" font-family="Segoe UI, Montserrat, Roboto, Helvetica, Arial, sans-serif" font-weight="700" font-size="25" fill="', sub_col, '">Peruvian Food</text>',
    '<text x="250" y="453" text-anchor="middle" font-family="Segoe UI, Montserrat, Roboto, Helvetica, Arial, sans-serif" font-weight="700" font-size="25" fill="', sub_col, '">Composition Data</text>',
    '</svg>'
  )
}

make_horizontal_svg <- function(dark = FALSE) {
  bg_card   <- if (dark) "#0D1B2A" else "#FFFFFF"
  border_c  <- if (dark) "#334155" else "#E2E8F0"
  word_p1   <- if (dark) "#F8FAFC" else "#0D2C40"
  word_p2   <- if (dark) "#2EC4B6" else "#0E7C82"
  sub_col   <- if (dark) "#CBD5E1" else "#1E3A5F"
  hex_bg    <- if (dark) "#112236" else "#FFFFFF"

  paste0(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 680 160" width="680" height="160">',
    '<rect x="3" y="3" width="674" height="154" rx="16" fill="', bg_card, '" stroke="', border_c, '" stroke-width="2"/>',
    # Left Hexagon Icon Badge (scaled illustration)
    '<g transform="translate(18,10) scale(0.25)">',
    '<path d="M 232,16 Q 250,6 268,16 L 446,119 Q 464,129 464,150 L 464,410 Q 464,431 446,441 L 268,544 Q 250,554 232,544 L 54,441 Q 36,431 36,410 L 36,150 Q 36,129 54,119 Z" fill="', hex_bg, '" stroke="#C8102E" stroke-width="24"/>',
    '<path d="', peru_map_path, '" fill="#76D1D0" transform="translate(0,30) scale(1.05)"/>',
    '<rect x="245" y="180" width="28" height="120" rx="4" fill="#67C7C5"/>',
    '<rect x="285" y="140" width="28" height="160" rx="4" fill="#29ABA7"/>',
    '<rect x="325" y="95" width="28" height="205" rx="4" fill="#0E7C82"/>',
    '<ellipse cx="170" cy="330" rx="65" ry="38" fill="#DEA04E" transform="rotate(-15 170 330)"/>',
    '<ellipse cx="275" cy="320" rx="42" ry="56" fill="#2D8A25" transform="rotate(-24 275 320)"/>',
    '<ellipse cx="278" cy="320" rx="33" ry="46" fill="#E6EE9C" transform="rotate(-24 275 320)"/>',
    '<circle cx="280" cy="328" r="16" fill="#7C471E"/>',
    '</g>',
    # Right Typography (NO YEAR!)
    '<text x="176" y="74" font-family="Segoe UI, Montserrat, Roboto, Helvetica, Arial, sans-serif" font-weight="800" font-size="46">',
    '<tspan fill="', word_p1, '">PeruFood</tspan><tspan fill="', word_p2, '">Comp</tspan>',
    '</text>',
    '<rect x="178" y="88" width="450" height="3.5" rx="1.75" fill="#0E7C82"/>',
    '<text x="178" y="124" font-family="Segoe UI, Montserrat, Roboto, Helvetica, Arial, sans-serif" font-weight="700" font-size="23" fill="', sub_col, '">Peruvian Food Composition Data</text>',
    '</svg>'
  )
}

make_favicon_svg <- function() {
  paste0(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">',
    '<polygon points="32,3 58,18 58,46 32,61 6,46 6,18" fill="#FFFFFF" stroke="#C8102E" stroke-width="5" stroke-linejoin="round"/>',
    '<rect x="28" y="28" width="6" height="16" rx="1" fill="#67C7C5"/>',
    '<rect x="37" y="21" width="6" height="23" rx="1" fill="#29ABA7"/>',
    '<rect x="46" y="14" width="6" height="30" rx="1" fill="#0E7C82"/>',
    '<ellipse cx="20" cy="38" rx="10" ry="6.5" fill="#DEA04E" transform="rotate(-18 20 38)"/>',
    '<ellipse cx="28" cy="37" rx="6.5" ry="9" fill="#2D8A25" transform="rotate(-22 28 37)"/>',
    '<ellipse cx="28" cy="37" rx="4.8" ry="7" fill="#E6EE9C" transform="rotate(-22 28 37)"/>',
    '<circle cx="28.5" cy="38.5" r="2.6" fill="#7C471E"/>',
    '</svg>'
  )
}

writeLines(make_hex_svg(FALSE),        "man/figures/logo.svg", useBytes = TRUE)
writeLines(make_hex_svg(TRUE),         "man/figures/logo-dark.svg", useBytes = TRUE)
writeLines(make_horizontal_svg(FALSE), "man/figures/logo-horizontal.svg", useBytes = TRUE)
writeLines(make_horizontal_svg(TRUE),  "man/figures/logo-horizontal-dark.svg", useBytes = TRUE)
writeLines(make_favicon_svg(),         "man/figures/favicon.svg", useBytes = TRUE)

file.copy("man/figures/logo.svg",            "inst/shiny/www/logo.svg", overwrite = TRUE)
file.copy("man/figures/logo-dark.svg",       "inst/shiny/www/logo-dark.svg", overwrite = TRUE)
file.copy("man/figures/logo-horizontal.svg", "inst/shiny/www/logo-horizontal.svg", overwrite = TRUE)
file.copy("man/figures/favicon.svg",         "inst/shiny/www/favicon.svg", overwrite = TRUE)

cat("Updated all SVG logos (without year; English subtitle 'Peruvian Food Composition Data').\n")
