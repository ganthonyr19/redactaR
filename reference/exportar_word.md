# Exportar textos y tablas a Word

Crea un documento de Word (.docx) con los elementos que le pases, en el
mismo orden: los textos (por ejemplo, lo que devuelve
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md))
se agregan como párrafos y las tablas como tablas de Word editables.

## Usage

``` r
exportar_word(
  archivo,
  ...,
  agregar = FALSE,
  plantilla = NULL,
  sobrescribir = FALSE
)
```

## Arguments

- archivo:

  Ruta del archivo .docx que se va a crear, por ejemplo
  `"resultados.docx"`.

- ...:

  Elementos del documento, en orden: textos, tablas de gtsummary, tablas
  de flextable o data frames.

- agregar:

  Si `TRUE` y el archivo ya existe, agrega los elementos al final de ese
  documento en lugar de crear uno nuevo. Por defecto `FALSE`.

- plantilla:

  Ruta opcional de un .docx cuyo formato (estilos, márgenes) se usa como
  base del documento nuevo.

- sobrescribir:

  Si `TRUE`, reemplaza el archivo si ya existe. Por defecto `FALSE`,
  para no borrar un documento por error.

## Value

La ruta del archivo, de forma invisible.

## Details

Acepta como tablas: objetos de gtsummary
([`tbl_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_summary.html),
[`tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html),
etc.), objetos de flextable y data frames. Para las tablas de gtsummary
se necesita tener instalado ese paquete.

## Examples

``` r
archivo <- tempfile(fileext = ".docx")
prueba  <- chisq.test(matrix(c(30, 10, 15, 25), nrow = 2))
tabla   <- data.frame(Grupo = c("A", "B"), n = c(40, 40))

exportar_word(
  archivo,
  "Tabla 1. Participantes por grupo",
  tabla,
  redactar(prueba, variables = c("anemia", "sexo"))
)
```
