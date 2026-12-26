# Redactar una tabla descriptiva de gtsummary

Redacta el párrafo de resultados de una tabla creada con
[`gtsummary::tbl_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_summary.html).
Solo redacta cifras; la interpretación queda a cargo del autor.

## Usage

``` r
redactar.tbl_summary(
  x,
  numero = NULL,
  contenido = NULL,
  unidad = NULL,
  niveles = 2,
  grupo = NULL,
  unidades = NULL,
  alfa = 0.05,
  idioma = c("es", "en"),
  ...
)

redactar.tbl_stack(
  x,
  numero = NULL,
  contenido = NULL,
  unidad = NULL,
  niveles = 2,
  unidades = NULL,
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

- unidades:

  Unidades de medida de las variables numéricas, para escribirlas junto
  a la media o la mediana. Es un vector con nombres: el nombre de la
  variable y su unidad, por ejemplo
  `c(edad = "años", hemoglobina = "g/dL")` ("26,0 años"). Si la unidad
  termina en un espacio, se escribe antes del número, como en
  `c(gasto = "S/ ")` ("S/ 3,2"). No confundir con `unidad`, que es la
  unidad de análisis.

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
#> Se analizó a un total de 20 pacientes. La tabla 1 presenta las
#> características de la muestra de estudio. En cuanto a sexo, predominó la
#> categoría hombre (65,0%; n = 13). La media de edad fue de 45,0 (DE = 11,7).
#> 

tabla_sexo <- gtsummary::add_p(gtsummary::tbl_summary(datos, by = sexo))
redactar(tabla_sexo, numero = 2, grupo = "el sexo")
#> La tabla 2 presenta la distribución de las variables según el sexo. La
#> mediana de edad fue de 45,0 (Q1-Q3: 33,0-52,0) en hombre y 44,0 (Q1-Q3:
#> 37,0-55,0) en mujer, sin diferencias estadísticamente significativas según el
#> sexo (U de Mann-Whitney, p = 0,757).
#> 
```
