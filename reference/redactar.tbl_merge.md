# Redactar tablas unidas con tbl_merge()

Redacta el párrafo de resultados de una tabla de regresión creada con
[`gtsummary::tbl_merge()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_merge.html).
Las cifras se toman de la propia tabla. Admite dos casos:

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
  estrato = "estrato",
  ic = FALSE,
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
  y
  [`tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html)
  (crudo y ajustado), o de varias
  [`tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html)
  (estratificado). Con `exponentiate = TRUE` para la regresión
  logística, de Poisson y de Cox, y sin él para la lineal.

- desenlace:

  Nombre del desenlace para el texto, por ejemplo
  `"bajo peso al nacer"`. Si se omite, se usa el nombre de la variable
  del modelo (en Cox, la variable del evento).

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

  Nombre de la medida. Por defecto `"OR"` para la logística, `"RP"` para
  Poisson, `"HR"` para Cox y beta (\\\beta\\) para la regresión lineal.
  En tablas con crudo y ajustado, con un nombre, por ejemplo `"RP"`, se
  escribe "RPc" y "RPa"; con dos, por ejemplo `c("RPcr", "RPaj")`, se
  usan tal cual.

- estrato:

  Solo para tablas estratificadas: según qué se estratificó, para la
  primera oración, por ejemplo `"periodo"` ("...estratificados por
  periodo"). Por defecto, `"estrato"`.

- ic:

  Solo para tablas estratificadas: si `TRUE`, escribe el intervalo de
  confianza de cada estrato. Por defecto `FALSE`, para que la oración no
  sea muy larga: los intervalos están en la tabla.

- alfa:

  Nivel de significancia. Por defecto, 0,05.

- idioma:

  `"es"` o `"en"`.

- ...:

  No se usa.

## Value

Texto con el párrafo de resultados.

## Details

- **Crudo y ajustado:** un análisis crudo
  ([`gtsummary::tbl_uvregression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_uvregression.html))
  y uno ajustado
  ([`gtsummary::tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html)),
  en ese orden. Cada variable se redacta con su medida cruda y la
  ajustada.

- **Estratificado:** el mismo modelo
  ([`gtsummary::tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html))
  ajustado en cada estrato, por ejemplo en cada periodo. Cada variable
  se redacta con su medida en cada estrato. Los nombres de los estratos
  se toman de `tab_spanner`.

Por defecto solo se redactan las variables con asociación
estadísticamente significativa en al menos uno de los análisis. Con
`incluir = "todas"` se redactan todas, y con `terminos` eliges cuáles.

## Examples

``` r
# \donttest{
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
#> La tabla 5 presenta los modelos de regresión de Poisson crudo y ajustado para
#> anemia. Se encontró una asociación estadísticamente significativa entre grupo
#> de estudio (intervención frente a control) y anemia, tanto en el análisis
#> crudo (RPcr = 0,52; IC95%: 0,36 a 0,74; p < 0,001) como en el ajustado (RPaj
#> = 0,52; IC95%: 0,36 a 0,73; p < 0,001). Se encontró una asociación
#> estadísticamente significativa entre zona de residencia (rural frente a
#> urbana) y anemia, tanto en el análisis crudo (RPcr = 1,50; IC95%: 1,06 a
#> 2,12; p = 0,022) como en el ajustado (RPaj = 1,50; IC95%: 1,07 a 2,13; p =
#> 0,021).
#> 

# Estratificado: el mismo modelo en cada zona de residencia
por_zona <- lapply(c("Urbana", "Rural"), function(z) {
  gtsummary::tbl_regression(
    x = glm(formula = an ~ grupo + edad, family = poisson,
            data = gestantes[gestantes$zona == z, ]),
    exponentiate = TRUE
  )
})
tabla_6 <- gtsummary::tbl_merge(tbls = por_zona,
                                tab_spanner = c("Urbana", "Rural"))
redactar(x = tabla_6, desenlace = "anemia", numero = 6, estrato = "zona")
#> La tabla 6 presenta los modelos de regresión de Poisson para anemia,
#> estratificados por zona. En cuanto a grupo, frente a control, la categoría
#> intervención se asoció con menor prevalencia de anemia en urbana y rural (RP
#> = 0,54 en urbana y 0,51 en rural; p = 0,030 y p = 0,005, respectivamente).
#> 
# }
```
