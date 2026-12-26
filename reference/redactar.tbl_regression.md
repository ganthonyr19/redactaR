# Redactar una tabla de regresión de gtsummary

Redacta el párrafo de resultados de una tabla creada con
[`gtsummary::tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html)
a partir de una regresión logística (OR), de Poisson (RP), de Cox (HR,
con [`survival::coxph()`](https://rdrr.io/pkg/survival/man/coxph.html))
o lineal (coeficientes \\\beta\\; la tabla se crea sin `exponentiate`).
Las cifras (medida, intervalo de confianza y valor p) se toman de la
propia tabla, así que el texto siempre coincide con ella: si la tabla se
hizo con varianza robusta, el texto también.

## Usage

``` r
# S3 method for class 'tbl_regression'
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
  [`gtsummary::tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html):
  con `exponentiate = TRUE` para la regresión logística, de Poisson y de
  Cox, y sin él para la lineal.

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

  Nombre de la medida: por defecto `"OR"` para la logística, `"RP"` para
  Poisson, `"HR"` para Cox y beta (\\\beta\\) para la regresión lineal.
  Puede cambiarse, por ejemplo a `"RPaj"`.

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
estadísticamente significativa, como se acostumbra en tesis y artículos.
Con `incluir = "todas"` se redactan todas, y con `terminos` eliges
cuáles.

Para una regresión de Poisson con varianza robusta, crea la tabla así:
`tbl_regression(modelo, exponentiate = TRUE, tidy_fun = \(x, ...) tidy_robust(x, vcov = "HC0", ...))`.

## Examples

``` r
# \donttest{
gestantes$bpn <- as.integer(gestantes$bajo_peso != "No")
modelo <- glm(formula = bpn ~ anemia + zona + edad, family = poisson,
              data = gestantes)
tabla_3 <- gtsummary::tbl_regression(
  x = modelo,
  exponentiate = TRUE,
  tidy_fun = function(x, ...) gtsummary::tidy_robust(x, vcov = "HC0", ...)
)
redactar(x = tabla_3, desenlace = "bajo peso al nacer", numero = 3)
#> La tabla 3 presenta el modelo de regresión de Poisson para bajo peso al
#> nacer. En cuanto a anemia, su presencia se asoció con mayor prevalencia de
#> bajo peso al nacer (RP = 1,77; IC95%: 1,01 a 3,09; p = 0,047).
#> 
# }
```
