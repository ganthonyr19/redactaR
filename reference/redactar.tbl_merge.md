# Redactar tablas unidas con tbl_merge()

Redacta el párrafo de resultados de una tabla creada con
[`gtsummary::tbl_merge()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_merge.html)
que une un análisis crudo
([`gtsummary::tbl_uvregression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_uvregression.html))
y uno ajustado
([`gtsummary::tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html)),
en ese orden. Cada variable se redacta con su medida cruda y la
ajustada, tomadas de la propia tabla.

## Usage

``` r
# S3 method for class 'tbl_merge'
redactar(
  x,
  desenlace = NULL,
  numero = NULL,
  terminos = NULL,
  incluir = c("significativas", "todas"),
  medida = NULL,
  alfa = 0.05,
  idioma = c("es", "en"),
  ...
)
```

## Arguments

- x:

  Tabla creada con
  [`gtsummary::tbl_merge()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_merge.html)
  a partir de
  [`tbl_uvregression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_uvregression.html)
  (crudo) y
  [`tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html)
  (ajustado), ambas con `exponentiate = TRUE`.

- desenlace:

  Nombre del desenlace para el texto, por ejemplo
  `"bajo peso al nacer"`. Si se omite, se usa el nombre de la variable
  del modelo.

- numero:

  Número de la tabla para el texto, por ejemplo `3`. Si se omite, se
  escribe "La tabla presenta...".

- terminos:

  Variables que se quieren redactar, por ejemplo `c("anemia", "zona")`.
  Si se indican, se redactan aunque no sean significativas.

- incluir:

  `"significativas"` (por defecto) para redactar solo las variables con
  p menor que `alfa`, o `"todas"`.

- medida:

  Nombre de la medida. Con un nombre, por ejemplo `"RP"`, se escribe
  "RPc" para la cruda y "RPa" para la ajustada. Con dos, por ejemplo
  `c("RPcr", "RPaj")`, se usan tal cual. Por defecto `"OR"` para la
  logística y `"RP"` para Poisson.

- alfa:

  Nivel de significancia. Por defecto, 0,05.

- idioma:

  `"es"` o `"en"`.

- ...:

  No se usa.

## Value

Texto con el párrafo de resultados.

## Details

Por defecto solo se redactan las variables con asociación
estadísticamente significativa en el análisis crudo, en el ajustado o en
ambos. Con `incluir = "todas"` se redactan todas, y con `terminos`
eliges cuáles.

## Examples

``` r
gestantes$an <- as.integer(gestantes$anemia != "No")
crudo <- gtsummary::tbl_uvregression(
  data = gestantes,
  y = an,
  include = c(grupo, zona),
  method = glm,
  method.args = list(family = poisson),
  exponentiate = TRUE
)
ajustado <- gtsummary::tbl_regression(
  x = glm(formula = an ~ grupo + zona, family = poisson, data = gestantes),
  exponentiate = TRUE
)
tabla_5 <- gtsummary::tbl_merge(
  tbls = list(crudo, ajustado),
  tab_spanner = c("Crudo", "Ajustado")
)
redactar(x = tabla_5, desenlace = "anemia", numero = 5,
         medida = c("RPcr", "RPaj"))
#> [1] "La tabla 5 presenta los modelos de regresión de Poisson crudo y ajustado para anemia. Se encontró una asociación estadísticamente significativa entre grupo de estudio (intervención frente a control) y anemia, tanto en el análisis crudo (RPcr = 0,52; IC95%: 0,36 a 0,74; p < 0,001) como en el ajustado (RPaj = 0,52; IC95%: 0,36 a 0,73; p < 0,001). Se encontró una asociación estadísticamente significativa entre zona de residencia (rural frente a urbana) y anemia, tanto en el análisis crudo (RPcr = 1,50; IC95%: 1,06 a 2,12; p = 0,022) como en el ajustado (RPaj = 1,50; IC95%: 1,07 a 2,13; p = 0,021)."
```
