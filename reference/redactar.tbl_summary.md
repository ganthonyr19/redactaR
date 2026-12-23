# Redactar una tabla descriptiva de gtsummary

Redacta el párrafo de resultados de una tabla creada con
[`gtsummary::tbl_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_summary.html).
Solo redacta cifras; la interpretación queda a cargo del autor.

## Usage

``` r
# S3 method for class 'tbl_summary'
redactar(
  x,
  numero = NULL,
  contenido = NULL,
  unidad = NULL,
  niveles = 2,
  grupo = NULL,
  alfa = 0.05,
  idioma = c("es", "en"),
  ...
)

# S3 method for class 'tbl_stack'
redactar(
  x,
  numero = NULL,
  contenido = NULL,
  unidad = NULL,
  niveles = 2,
  idioma = c("es", "en"),
  ...
)
```

## Arguments

- x:

  Tabla creada con
  [`gtsummary::tbl_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_summary.html)
  (con o sin `by`) o con
  [`gtsummary::tbl_stack()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_stack.html).

- numero:

  Número de la tabla para el texto, por ejemplo `1`. Si se omite, se
  escribe "La tabla presenta...".

- contenido:

  Qué presenta la tabla, por ejemplo
  `"las características sociodemográficas de los jefes de hogar"`.

- unidad:

  Unidad de análisis en plural, por ejemplo `"hogares"`.

- niveles:

  Número de categorías que se mencionan en las variables con tres o más
  categorías. Por defecto, 2 (la más frecuente y la siguiente). Solo se
  usa en tablas sin `by`.

- grupo:

  Solo para tablas con `by`: cómo nombrar la variable de grupo en el
  texto, por ejemplo `"el periodo de estudio"`. Si se omite, se usa su
  etiqueta o su nombre.

- alfa:

  Nivel de significancia para las tablas con `by` y
  [`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html).
  Por defecto, 0,05.

- idioma:

  `"es"` o `"en"`.

- ...:

  No se usa.

## Value

Texto con el párrafo de resultados.

## Details

Sin `by` (tabla descriptiva): el total de la muestra, la categoría más
frecuente de cada variable categórica, la media o mediana de cada
variable numérica y los datos perdidos.

Con `by` (tabla bivariada): para cada variable, sus valores en cada
grupo y, si la tabla tiene
[`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html),
la prueba usada y su valor p.

También acepta tablas unidas con
[`gtsummary::tbl_stack()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_stack.html).

## Examples

``` r
datos <- data.frame(
  sexo = c(rep("Hombre", 13), rep("Mujer", 7)),
  edad = c(25, 31, 45, 52, 38, 61, 47, 33, 58, 40,
           29, 66, 51, 44, 37, 55, 48, 62, 35, 42)
)
tabla <- gtsummary::tbl_summary(
  datos,
  label = list(sexo ~ "Sexo", edad ~ "Edad"),
  statistic = list(gtsummary::all_continuous() ~ "{mean} ({sd})")
)
redactar(tabla, numero = 1, unidad = "pacientes")
#> [1] "Se analizó a un total de 20 pacientes. La tabla 1 presenta las características de la muestra de estudio. En cuanto a sexo, predominó la categoría hombre (65,0%; n = 13). La media de edad fue de 45,0 (DE = 11,7)."

tabla_sexo <- gtsummary::add_p(gtsummary::tbl_summary(datos, by = sexo))
#> The following errors were returned during `add_p()`:
#> ✖ For variable `edad` (`sexo`) and "estimate", "std.error", "parameter",
#>   "statistic", "conf.low", "conf.high", and "p.value" statistics: The package
#>   "broom" (>= 1.0.8) is required.
redactar(tabla_sexo, numero = 2, grupo = "el sexo")
#> [1] "La tabla 2 presenta la distribución de las variables según el sexo. La mediana de edad fue de 45,0 (Q1-Q3: 33,0-52,0) en hombre y 44,0 (Q1-Q3: 37,0-55,0) en mujer."
```
