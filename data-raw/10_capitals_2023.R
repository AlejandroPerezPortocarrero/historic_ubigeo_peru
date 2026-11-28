# Capitals of departments, provinces and districts, with their coordinates.
# Source: INEI, Cartografía digital 2023, layers "Capital de departamento",
# "Capital de provincia" and "Capital de distrito", downloaded from GEOPERÚ
# (PCM-SGTD, https://visor.geoperu.gob.pe/) on 28/11/2026. Terms of use of
# GEOPERÚ: data-raw/capitals_2023/geoperu_terms.pdf.
# Needs the sf package.

capitals_dir <- "data-raw/capitals_2023"

read_capitals <- function(layer, code_field, pad) {
  x <- sf::st_read(file.path(capitals_dir, paste0("peru_cart_capital_", layer, "_.shp")),
                   quiet = TRUE, options = "ENCODING=UTF-8")
  stopifnot(sf::st_crs(x)$epsg == 4326,
            all(x$FUENTE == "Instituto Nacional de Estadística e Informática (INEI). Cartografía digital, 2023"))
  xy <- sf::st_coordinates(x)
  out <- data.frame(
    inei         = paste0(x[[code_field]], pad),
    capital      = x$NOMBCCPP,
    capital_ccpp = x$COD_CCPP,
    capital_lon  = round(xy[, "X"], 6),
    capital_lat  = round(xy[, "Y"], 6),
    stringsAsFactors = FALSE
  )
  stopifnot(!anyDuplicated(out$inei))
  out
}

capitals_2023 <- rbind(
  read_capitals("dpto", "COD_DPTO", "0000"),
  read_capitals("prov", "COD_PROV", "00"),
  read_capitals("dist", "COD_DIST", "")
)

# Checks: every province and department capital is also the capital of a
# district, at the same point, and the coordinates fall inside Peru.
upper    <- capitals_2023[grepl("00$", capitals_2023$inei), ]   # departments and provinces
dist_cap <- capitals_2023[!grepl("00$", capitals_2023$inei), ]  # districts
k <- match(upper$capital_ccpp, dist_cap$capital_ccpp)
stopifnot(!anyNA(k),
          all(upper$capital_lon == dist_cap$capital_lon[k]),
          all(upper$capital_lat == dist_cap$capital_lat[k]),
          all(capitals_2023$capital_lon > -82 & capitals_2023$capital_lon < -68),
          all(capitals_2023$capital_lat > -19 & capitals_2023$capital_lat < 0))
rm(dist_cap, upper, k)
