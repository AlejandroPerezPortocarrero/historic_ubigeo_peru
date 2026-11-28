# historic_ubigeo_peru (R package historicubigeo): Peruvian Territorial Units in the 1981-2025 Population Censuses

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24353044.svg)](https://doi.org/10.5281/zenodo.24353044)

Departments, provinces and districts of Peru across the 1981, 1993, 2007, 2017 and 2025 population censuses: their UBIGEO code in each census and in 2025, their date and legal instrument of creation, their population by sex and area (urban/rural) in each census, a crosswalk to compare censuses on the same boundaries, and the name and coordinates of their capital.

![Districts of Peru in each population census](man/figures/districts_by_census.png)

## Installation

This package is not on CRAN. You can install it with `devtools`:

```r
devtools::install_github("AlejandroPerezPortocarrero/historic_ubigeo_peru")
```

## Note

If you would rather use CSV files, they are in [`inst/extdata/`](inst/extdata).

## Motivation

Peru's political-administrative division has changed a lot over the last four decades. Many districts and provinces were created between censuses, and some UBIGEO codes changed when a district moved to a new province. Linking census data across years (for example, building district panels for 1981–2025) therefore requires knowing **which units existed in each census** and **when each unit was created**.

The package uses the units of the **2025 Census** as its reference frame and their INEI UBIGEO as the identifier. For each unit it records:

- **Date and legal instrument of creation**: the law, decree or regional law that created the unit, or whether it dates from the Independence era.
- **Presence in each census**: whether the unit existed at the date of the 1981, 1993, 2007, 2017 and 2025 censuses, inferred from the creation dates. This coding reproduces exactly INEI's national counts of provinces and districts for every census, and its department counts at 31/12/2021.
- **The district in each census's own data**: whether each census's data have a record for the district (`enumerated_YYYY`), with the census's own code (`code_YYYY`), from the census microdata (1981–2017) and REDATAM tables (2025).
- **Population in each census**: total, male, female, urban and rural population of every district, province and department (`census_population`, `census_population_totals`), and a crosswalk that links each census district to the 2025 districts and gives harmonised units to compare censuses on the same boundaries (`ubigeo_crosswalk`).
- **Capital**: name, populated-place code and coordinates (WGS 84) of the capital of every department, province and district, from INEI's 2023 digital cartography.

The construction steps and sources are documented in the vignette `vignette("construction", package = "historicubigeo")`.

## Coverage and known limitations

- **Units:** all 25 departments, 196 provinces and 1,892 districts of the 2025 Census.
- **Creation data:** date and legal instrument for every unit except four (Callao province; Urcos, Anco and Magdalena de Cao districts), from INEI 1997–2022, JNE, Congreso and PCM-SDOT (GEOSDOT). Where sources disagree, this is recorded in `note`.
- **Census presence:** reproduces INEI's national counts of provinces and districts for every census, and its department counts at 31/12/2021.
- **Population and crosswalk:** 1993, 2007, 2017 and 2025 are complete. 1981 is a weighted sample and leaves out Apurímac, Loreto and San Martín.
- **Parents of new districts:** 191 of 195 come from the creation laws. Four are inferred: three districts created after 2021, and La Peca, an identity case.
- **Capitals:** every unit except Santa Rosa de Loreto (created in 2025, after INEI's 2023 cartography). They are the capitals in 2023, not at each census date.

## Data structure

### For Departments (`departments`)

| Field | Description |
|---|---|
| inei | UBIGEO (INEI, 2025 Census) |
| department | Name of the department |
| created_date | Date of creation (`NA` when only the year is known) |
| created_year | Year of creation |
| legal_instrument | Type and number of the legal instrument of creation |
| independence_era | `TRUE` if the unit dates from the Independence era (no instrument) |
| creation_source | Source(s) of the creation data (`INEI 1997`, `INEI 1999`, `INEI 2020`, `INEI 2022`, `JNE 2021`, `Congreso 2025`, `GEOSDOT`) |
| note | Warnings about the data |
| census_1981 … census_2025 | 1 if the unit existed at the census date, 0 if it was created afterwards |
| capital | Name of the capital (populated place), INEI 2023 |
| capital_ccpp | INEI code of the capital's populated place (*centro poblado*) |
| capital_lon, capital_lat | Coordinates of the capital, WGS 84 (EPSG:4326) |

The department count (25) includes the Constitutional Province of Callao (`070000`). Lima (`150000`) includes both Metropolitan Lima (province `150100`) and the provinces of Lima.

### For Provinces (`provinces`)

| Field | Description |
|---|---|
| inei | UBIGEO (INEI, 2025 Census) |
| department | Name of the department |
| province | Name of the province |
| created_date … capital_lat | As for departments |

### For Districts (`districts`)

| Field | Description |
|---|---|
| inei | UBIGEO (INEI, 2025 Census) |
| department | Name of the department |
| province | Name of the province |
| district | Name of the district |
| created_date … capital_lat | As for departments |
| enumerated_1981 … enumerated_2025 | 1 if that census's data have a record linked to the district, 0 if not, `NA` where the census is not available (1981: Apurímac, Loreto, San Martín) |
| code_1981 … code_2017 | UBIGEO code(s) used by that census for the district |

### Census population (`census_population`)

One row per district and census.

| Field | Description |
|---|---|
| census | Census year (1981, 1993, 2007, 2017, 2025) |
| ubigeo_census | District code in that census |
| inei | UBIGEO (INEI, 2025) of the linked 2025 district |
| department, province, district | Names in that census |
| total | Population (*población censada*) |
| male, female | Population by sex |
| urban, rural | Population by area of residence (INEI's classification of the populated place) |

`census_population_totals` has the province, department and national rows of each census. The 1981 data are a weighted sample of the census and leave out Apurímac, Loreto and San Martín.

### Crosswalk (`ubigeo_crosswalk`)

One row per district and census. It links each census district to a 2025 district (`inei`) and, for every 2025 district, gives the district of each earlier census it descends from (`unit_1981` … `unit_2017`). To compare two censuses on the same boundaries, aggregate both by the `unit_YYYY` of the earlier one:

```r
library(historicubigeo)
x <- merge(ubigeo_crosswalk, census_population, by = c("census", "ubigeo_census"))
x <- subset(x, census %in% c(1993, 2017))
aggregate(total ~ unit_1993 + census, data = x, FUN = sum)
```

The parents of new districts come from their creation laws (`law_origins`), except for four districts created after 2021 or treated as identity cases. `unit_YYYY` follows each district's main origin; `unit_YYYY_strict` merges all origins of districts carved from several, which is exact but coarser. Use the strict units where exact comparability matters.

### Legal creation of districts, INEI 1999 (`inei1999_districts`)

The source table, parsed and matched to the 2025 UBIGEO.

| Field | Description |
|---|---|
| inei | UBIGEO (INEI, 2025 Census) of the matching district |
| dept | Two-digit department code |
| province_1999, district_1999 | Names as published in 1999 |
| instrument_type | LEY, DECRETO, DECRETO LEY, LEY REGIONAL |
| instrument_number | Number of the instrument (`S/N` = unnumbered) |
| date_text | Date as published |
| created_date | Date of creation (ISO 8601) |
| independence_era | `TRUE` if published as "EPOCA INDEP." |
| pop_1998 | Total population at 30/06/1998 |
| surface | Surface in km² |
| pop_density_1998 | Population density (inhabitants per km²) |
| electoral_pop_1999 | Electoral population at 04/01/1999 |
| note | Warnings about the data |

### Source tables

| Dataset | Content | Source |
|---|---|---|
| `inei1997_departments` | 25 departments: instrument and date of creation, surface and population (1997), footnotes on renamings | INEI 1997 |
| `inei1997_provinces` | 11 provinces created 1990–97: law number and date, legal capital and its category, 1997 region | INEI 1997 |
| `inei1997_districts` | 34 districts created 1990–97: law number and date, legal capital and its category, 1997 region | INEI 1997 |
| `division_counts` | Number of departments, provinces and districts at each census (national and by department), 1940–2017, and at 31/12/2019 and 31/12/2021 | INEI 2020; INEI 2022 |
| `inei_provinces_created` | 43 provinces created 1981–2021: law, publication date, UBIGEO | INEI 2020; INEI 2022 |
| `inei_districts_created` | 210 districts created 1981–2021: law, year | INEI 2020; INEI 2022 |
| `inei_district_origins` | Districts each new district was carved from ("procedencia territorial") | INEI 2020; INEI 2022 |
| `geosdot_norms` | 4,788 legal instruments of creation, modification and cancellation of 2,091 departments, provinces and districts | PCM-SDOT (GEOSDOT) |
| `districts_created_2020_2025` | 18 districts created 2020–2025: law, exact date | JNE 2021; Congreso 2025 |
| `census_population`, `census_population_totals` | Population by sex and area of every district, province and department in each census, 1981–2025 | INEI census microdata (1981–2017) and REDATAM (2025) |
| `ubigeo_crosswalk` | Census district codes linked to the 2025 districts, with harmonised units | Built from the census data |

Census presence refers to the unit as identified in 2025. A district later split from another still counts as present in earlier censuses, with a larger territory; units abolished before 2025 are not included. See `vignette("construction", package = "historicubigeo")`.

## Rebuilding the data

```r
# needs readxl, pdftools, sf, stringi, tibble, usethis
source("data-raw/make_datasets.R")
devtools::document()
```

## Sources

- **INEI 2025**: Instituto Nacional de Estadística e Informática (2025). *Censos Nacionales 2025: listado de ubigeos*. Lima: INEI.
- **INEI 1997**: Instituto Nacional de Estadística e Informática (1997). *Compendio Estadístico 1996-97*. Lima: INEI. Cuadros 1.16 ("Superficie, población, densidad poblacional y dispositivo de creación, según departamento, 1997"), 1.18 and 1.19 ("Categoría de la capital legal y ley de creación de nuevas provincias / nuevos distritos, 1990 - 97"). <https://proyectos.inei.gob.pe/web/biblioineipub/bancopub/Est/LIB0170/n00.htm>
- **INEI 1999**: Instituto Nacional de Estadística e Informática (1999). *Perú: Directorio Nacional de Municipalidades Provinciales y Distritales 1999*. Lima: INEI. <https://proyectos.inei.gob.pe/web/biblioineipub/bancopub/Est/Lib0362/indice.htm>
- **INEI 2020**: Instituto Nacional de Estadística e Informática (2020). *Perú: Proyecciones de Población por Departamento, Provincia y Distrito, 2018 - 2020*. Boletín Especial Nº 26. Lima: INEI. Chapter 2, "División política y administrativa al 31 de diciembre del 2019". <https://www.inei.gob.pe/media/MenuRecursivo/publicaciones_digitales/Est/Lib1715/libro.pdf>
- **INEI 2022**: Instituto Nacional de Estadística e Informática (2022). *Perú: Proyecciones de Población Total según Departamento, Provincia y Distrito, 2018 – 2022*. Boletín Especial Nº 27. Lima: INEI. Anexo 2, "División política y administrativa al 31 de diciembre de 2021". <https://www.inei.gob.pe/media/MenuRecursivo/publicaciones_digitales/Est/Lib1860/libro.pdf>
- **Census data**: Instituto Nacional de Estadística e Informática. Microdata of the Censos Nacionales de Población y Vivienda 1981 (sample), 1993, 2007 (XI de Población y VI de Vivienda) and 2017 (XII de Población, VII de Vivienda y III de Comunidades Indígenas); Censos Nacionales 2025, REDATAM district tables (<https://redatamcpv2025.inei.gob.pe/>). Population files and crosswalk built by the author; see `data-raw/census_population/README_crosswalk_ubigeo_2025.txt`.
- **GEOSDOT**: Presidencia del Consejo de Ministros, Secretaría de Demarcación y Organización Territorial (2026). *Sistema de consultas de información de naturaleza demarcatoria (GEOSDOT)*, módulo Circunscripciones. Consulted on 08/11/2026. <https://geosdot.servicios.gob.pe/consultas/#/circunscripcion>
- **JNE 2021**: Jurado Nacional de Elecciones (2021). *Resolución N.° 0913-2021-JNE*, 22 de noviembre de 2021. <https://portal.jne.gob.pe/portal_documentos/files/72803f45-044d-4c92-841b-6b2dbe8efc0a.pdf>
- **Congreso 2025**: Congreso de la República (2025). *Leyes de creación de distritos*. Área de Estadística Parlamentaria. <https://www.congreso.gob.pe/Docs/DGP/GestionInformacionEstadistica/files/publicaciones-25/leyes-declarativas-creaci%C3%93n-distritos.pdf>
- **INEI 2023 (capitals)**: Instituto Nacional de Estadística e Informática (2023). *Cartografía digital*: capitales de departamento, provincia y distrito. Downloaded from GEOPERÚ, Plataforma Nacional de Datos Georreferenciados, Presidencia del Consejo de Ministros, Secretaría de Gobierno y Transformación Digital, on 28/11/2026. <https://visor.geoperu.gob.pe/>

## Versions and citation

Each release is a fixed version of the data; changes are listed in [`NEWS.md`](NEWS.md). Corrections (a creation date, a crosswalk link, updated population figures) go into a new release, so results can always be traced to the version used. To install a specific version:

```r
devtools::install_github("AlejandroPerezPortocarrero/historic_ubigeo_peru@v1.1.0")
packageVersion("historicubigeo")
```

Please cite the version you used. `citation("historicubigeo")` gives the reference, and GitHub's "Cite this repository" button uses [`CITATION.cff`](CITATION.cff).

Each release is archived on Zenodo. The DOI [10.5281/zenodo.24353044](https://doi.org/10.5281/zenodo.24353044) always resolves to the latest version; the Zenodo record lists a separate DOI for each version, which is the one to cite for exact reproducibility.

## License

MIT
