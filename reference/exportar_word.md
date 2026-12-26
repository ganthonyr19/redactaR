# Exportar textos y tablas a Word

Crea un documento de Word (.docx) con los elementos que le pases, en el
mismo orden: los textos (por ejemplo, lo que devuelve
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md))
se agregan como párrafos, los títulos creados con
[`titulo()`](https://ganthonyr19.github.io/redactaR/reference/titulo.md)
se centran encima de la tabla que les sigue y las tablas se agregan como
tablas de Word editables.

## Usage

``` r
exportar_word(
  archivo,
  ...,
  formato = formato_word(),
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

  Elementos del documento, en orden: textos, títulos creados con
  [`titulo()`](https://ganthonyr19.github.io/redactaR/reference/titulo.md),
  subtítulos creados con
  [`subtitulo()`](https://ganthonyr19.github.io/redactaR/reference/subtitulo.md),
  el apartado de métodos creado con
  [`redactar_metodos()`](https://ganthonyr19.github.io/redactaR/reference/redactar_metodos.md),
  tablas de gtsummary, tablas de flextable o data frames. Los espacios
  marcados como `[COMPLETAR: ...]` se resaltan en amarillo.

- formato:

  Formato del documento, creado con
  [`formato_word()`](https://ganthonyr19.github.io/redactaR/reference/formato_word.md).
  Con `NULL`, los textos usan el estilo normal de Word y las tablas se
  exportan sin cambios.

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

Por defecto, el documento usa el formato de
[`formato_word()`](https://ganthonyr19.github.io/redactaR/reference/formato_word.md):
párrafos en Arial 11 con interlineado 1,5 y justificados, y tablas en
Arial 9 con notas al pie en Arial 8 en una sola línea.

## Examples

``` r
archivo <- tempfile(fileext = ".docx")
prueba  <- chisq.test(x = matrix(data = c(30, 10, 15, 25), nrow = 2))
tabla   <- data.frame(Grupo = c("A", "B"), n = c(40, 40))

exportar_word(
  archivo = archivo,
  redactar(x = prueba, variables = c("anemia", "sexo")),  # parrafo
  titulo(texto = "Tabla 1. Participantes por grupo"),     # titulo
  tabla                                                    # tabla
)

# \donttest{
# Con otro formato
exportar_word(
  archivo = archivo,
  titulo(texto = "Tabla 1. Participantes por grupo"),
  tabla,
  formato = formato_word(fuente = "Times New Roman", tamano_texto = 12),
  sobrescribir = TRUE
)
# }
```
