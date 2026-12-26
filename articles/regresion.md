# Regresión

``` r

library(redactaR)
```

Con modelos de regresión logística (OR) y de Poisson (RP, con varianza
robusta por defecto),
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
escribe una oración por variable. Con `terminos` eliges cuáles redactar:

Por ejemplo, con los datos simulados `gestantes`, la asociación entre
anemia y bajo peso al nacer, ajustada por zona de residencia y edad:

``` r

modelo <- glm(
  formula = (bajo_peso == "Sí") ~ anemia + zona + edad,
  family = poisson,
  data = gestantes
)
redactar(x = modelo, terminos = "anemia", desenlace = "bajo peso al nacer")
#> Se encontró una asociación estadísticamente significativa entre anemia (Sí
#> frente a No) y bajo peso al nacer (RP = 1,77; IC95%: 1,01 a 3,09; p = 0,047).
```

Con `crudos = TRUE` se redactan juntas la medida cruda y la ajustada:

``` r

redactar(x = modelo, terminos = "anemia", desenlace = "bajo peso al nacer",
         crudos = TRUE)
#> Se encontró una asociación estadísticamente significativa entre anemia (Sí
#> frente a No) y bajo peso al nacer, tanto en el análisis crudo (RPc = 1,84;
#> IC95%: 1,05 a 3,21; p = 0,032) como en el ajustado (RPa = 1,77; IC95%: 1,01 a
#> 3,09; p = 0,047).
```

## Tablas de regresión de gtsummary

Si presentas el modelo con
[`tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html),
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
escribe el párrafo de la tabla con las cifras que ella muestra. Por
defecto solo redacta las variables con asociación estadísticamente
significativa; con `incluir = "todas"` redacta todas.

Para que la tabla use varianza robusta, como se recomienda en la
regresión de Poisson para razones de prevalencia, usa
[`tidy_robust()`](https://www.danieldsjoberg.com/gtsummary/reference/custom_tidiers.html)
de gtsummary (necesita el paquete parameters):

``` r

library(gtsummary)

modelo_anemia <- glm(
  formula = (anemia == "Sí") ~ grupo + zona + nivel_educativo + edad_gestacional,
  family = poisson,
  data = gestantes
)

tabla_4 <- tbl_regression(
  x = modelo_anemia,
  exponentiate = TRUE,
  tidy_fun = \(x, ...) tidy_robust(x, vcov = "HC0", ...)
)

redactar(x = tabla_4, desenlace = "anemia", numero = 4, medida = "RPaj")
#> La tabla 4 presenta el modelo de regresión de Poisson para anemia. En cuanto
#> a grupo de estudio, frente a control, la categoría intervención se asoció con
#> menor prevalencia de anemia (RPaj = 0,52; IC95%: 0,39 a 0,69; p < 0,001).
#> Respecto a zona de residencia, frente a urbana, la categoría rural se asoció
#> con mayor prevalencia de anemia (RPaj = 1,62; IC95%: 1,24 a 2,11; p < 0,001).
#> En relación con edad gestacional, cada unidad adicional se asoció con mayor
#> prevalencia de anemia (RPaj = 1,02; IC95%: 1,004 a 1,036; p = 0,014).
```

Sin `tidy_fun`, gtsummary usa la varianza clásica del modelo y los
intervalos de confianza y valores p cambian. Como
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
toma las cifras de la tabla, el texto siempre coincide con lo que la
tabla muestra.

## Tablas con análisis crudo y ajustado

Si unes con
[`tbl_merge()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_merge.html)
el análisis crudo
([`tbl_uvregression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_uvregression.html))
y el ajustado
([`tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html)),
en ese orden,
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
escribe cada variable con su medida cruda y la ajustada. Por defecto
incluye las variables significativas en el crudo, en el ajustado o en
ambos.

[`tbl_uvregression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_uvregression.html)
usa, para cada variable, todas las observaciones sin datos perdidos en
esa variable, así que el N del análisis crudo puede ser distinto del
ajustado. Para que sean comparables, quita antes los datos perdidos de
las variables del modelo. Hazlo con
[`tidyr::drop_na()`](https://tidyr.tidyverse.org/reference/drop_na.html),
que conserva las etiquetas de las variables;
[`subset()`](https://rdrr.io/r/base/subset.html) o `[` las borran y el
texto usaría el nombre de la columna:

``` r

datos_modelo <- tidyr::drop_na(gestantes, anemia, grupo, zona, edad_gestacional)
robusta <- \(x, ...) tidy_robust(x, vcov = "HC0", ...)

crudo <- tbl_uvregression(
  data = datos_modelo,
  y = anemia == "Sí",
  include = c(grupo, zona, edad_gestacional),
  method = glm,
  method.args = list(family = poisson),
  exponentiate = TRUE,
  tidy_fun = robusta
)

ajustado <- tbl_regression(
  x = glm(formula = (anemia == "Sí") ~ grupo + zona + edad_gestacional,
          family = poisson, data = datos_modelo),
  exponentiate = TRUE,
  tidy_fun = robusta
)

tabla_5 <- tbl_merge(
  tbls = list(crudo, ajustado),
  tab_spanner = c("Crudo", "Ajustado")
)

redactar(x = tabla_5, desenlace = "anemia", numero = 5,
         medida = c("RPcr", "RPaj"))
#> La tabla 5 presenta los modelos de regresión de Poisson crudo y ajustado para
#> anemia. Se encontró una asociación estadísticamente significativa entre grupo
#> de estudio (intervención frente a control) y anemia, tanto en el análisis
#> crudo (RPcr = 0,50; IC95%: 0,38 a 0,67; p < 0,001) como en el ajustado (RPaj
#> = 0,50; IC95%: 0,38 a 0,67; p < 0,001). Se encontró una asociación
#> estadísticamente significativa entre zona de residencia (rural frente a
#> urbana) y anemia, tanto en el análisis crudo (RPcr = 1,50; IC95%: 1,15 a
#> 1,95; p = 0,003) como en el ajustado (RPaj = 1,55; IC95%: 1,20 a 1,99; p <
#> 0,001). No se encontró una asociación estadísticamente significativa entre
#> edad gestacional y anemia en el análisis crudo (RPcr = 1,02; IC95%: 0,998 a
#> 1,033; p = 0,078), pero sí en el ajustado (RPaj = 1,02; IC95%: 1,001 a 1,033;
#> p = 0,037).
```

Con un solo nombre en `medida`, por ejemplo `"RP"`, el texto usa “RPc” y
“RPa”.

## Tablas estratificadas

Si ajustas el mismo modelo en cada estrato (por ejemplo, en cada periodo
o zona) y unes las tablas con
[`tbl_merge()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_merge.html),
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
escribe, para cada variable, su medida en cada estrato e indica en
cuáles la asociación es significativa. Los nombres de los estratos se
toman de `tab_spanner`, y con `estrato` indicas según qué se
estratificó.

Para separar los datos de cada estrato usa
[`dplyr::filter()`](https://dplyr.tidyverse.org/reference/filter.html),
que conserva las etiquetas de las variables. Con `datos[...]` o
[`subset()`](https://rdrr.io/r/base/subset.html) se pierden y el texto
usaría los nombres de las columnas.

``` r

modelo_zona <- function(z) {
  datos_zona <- dplyr::filter(gestantes, zona == z)
  glm(
    formula = (anemia == "Sí") ~ grupo + edad_gestacional + nivel_educativo,
    family = poisson,
    data = datos_zona
  ) |>
    tbl_regression(exponentiate = TRUE, tidy_fun = robusta)
}

tabla_6 <- tbl_merge(
  tbls = list(modelo_zona("Urbana"), modelo_zona("Rural")),
  tab_spanner = c("Urbana", "Rural")
)

redactar(x = tabla_6, desenlace = "anemia", numero = 6, estrato = "zona",
         medida = "RPaj")
#> La tabla 6 presenta los modelos de regresión de Poisson para anemia,
#> estratificados por zona. En cuanto a grupo de estudio, frente a control, la
#> categoría intervención se asoció con menor prevalencia de anemia en urbana y
#> rural (RPaj = 0,56 en urbana y 0,49 en rural; p = 0,018 y p < 0,001,
#> respectivamente). Respecto a edad gestacional, cada unidad adicional se
#> asoció con mayor prevalencia de anemia en rural (RPaj = 1,02; p = 0,021),
#> pero no en urbana (RPaj = 1,02; p = 0,234).
```

Por defecto el texto lleva solo la medida y el valor p de cada estrato;
los intervalos de confianza están en la tabla. Si los necesitas en el
texto, usa `ic = TRUE`:

``` r

redactar(x = tabla_6, desenlace = "anemia", estrato = "zona", ic = TRUE)
#> La tabla presenta los modelos de regresión de Poisson para anemia,
#> estratificados por zona. En cuanto a grupo de estudio, frente a control, la
#> categoría intervención se asoció con menor prevalencia de anemia en urbana y
#> rural (RP = 0,56 [IC95%: 0,35 a 0,91] en urbana y 0,49 [IC95%: 0,35 a 0,70]
#> en rural; p = 0,018 y p < 0,001, respectivamente). Respecto a edad
#> gestacional, cada unidad adicional se asoció con mayor prevalencia de anemia
#> en rural (RP = 1,02 [IC95%: 1,003 a 1,039]; p = 0,021), pero no en urbana (RP
#> = 1,02 [IC95%: 0,99 a 1,05]; p = 0,234).
```

## Regresión lineal

Las tablas de regresión lineal
([`lm()`](https://rdrr.io/r/stats/lm.html) o
[`glm()`](https://rdrr.io/r/stats/glm.html) con `family = gaussian`)
funcionan igual en los tres casos: un modelo, crudo y ajustado, y
estratificado. Hay dos diferencias con la logística y Poisson:

- **La tabla se crea sin `exponentiate`**, porque los coeficientes (β)
  no se exponencian. Si lo pones,
  [`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
  te avisa.
- **El valor nulo es 0.** El texto dice “mayor” o “menor” valor del
  desenlace según el signo de β, y la medida por defecto es “β” (puedes
  cambiarla con `medida`, por ejemplo `medida = c("βc", "βa")` en crudo
  y ajustado).

``` r

modelo_hb <- lm(
  formula = hemoglobina ~ grupo + zona + edad_gestacional + edad,
  data = gestantes
)
tabla_7 <- tbl_regression(x = modelo_hb)

redactar(x = tabla_7, desenlace = "hemoglobina", numero = 7)
#> La tabla 7 presenta el modelo de regresión lineal para hemoglobina. En cuanto
#> a grupo de estudio, frente a control, la categoría intervención se asoció con
#> mayor valor de hemoglobina (β = 0,74; IC95%: 0,52 a 0,97; p < 0,001).
#> Respecto a zona de residencia, frente a urbana, la categoría rural se asoció
#> con menor valor de hemoglobina (β = -0,49; IC95%: -0,71 a -0,26; p < 0,001).
#> En relación con edad gestacional, cada unidad adicional se asoció con menor
#> valor de hemoglobina (β = -0,03; IC95%: -0,04 a -0,02; p < 0,001).
```

## Regresión de Cox

Las tablas de un modelo de riesgos proporcionales de Cox
([`survival::coxph()`](https://rdrr.io/pkg/survival/man/coxph.html))
también funcionan en los tres casos. Se crean con `exponentiate = TRUE`
para que muestren hazard ratios (HR), y el texto habla de mayor o menor
riesgo del evento. Si no indicas `desenlace`, se usa el nombre de la
variable del evento de `Surv(tiempo, evento)`.

Como `gestantes` no tiene datos de supervivencia, el ejemplo usa `lung`,
del paquete survival, con etiquetas en español:

``` r

library(survival)

datos_cancer <- lung
datos_cancer$sexo <- factor(datos_cancer$sex, levels = 1:2,
                            labels = c("Hombre", "Mujer"))
datos_cancer$muerte <- datos_cancer$status - 1
attr(datos_cancer$sexo, "label") <- "Sexo"
attr(datos_cancer$age, "label") <- "Edad"
attr(datos_cancer$ph.ecog, "label") <- "Estado funcional ECOG"

modelo_cox <- coxph(
  formula = Surv(time, muerte) ~ sexo + age + ph.ecog,
  data = datos_cancer
)
tabla_8 <- tbl_regression(x = modelo_cox, exponentiate = TRUE)

redactar(x = tabla_8, numero = 8)
#> La tabla 8 presenta el modelo de regresión de Cox para muerte. En cuanto a
#> sexo, frente a hombre, la categoría mujer se asoció con menor riesgo de
#> muerte (HR = 0,58; IC95%: 0,41 a 0,80; p < 0,001). Respecto a estado
#> funcional ECOG, cada unidad adicional se asoció con mayor riesgo de muerte
#> (HR = 1,59; IC95%: 1,27 a 1,99; p < 0,001).
```

Si ajustas el modelo con `robust = TRUE` (o con `cluster`),
[`redactar_metodos()`](https://ganthonyr19.github.io/redactaR/reference/redactar_metodos.md)
lo detecta y escribe “con varianza robusta”.
