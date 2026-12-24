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
#> [1] "Se encontró una asociación estadísticamente significativa entre anemia (Sí frente a No) y bajo peso al nacer (RP = 1,77; IC95%: 1,01 a 3,09; p = 0,047)."
```

Con `crudos = TRUE` se redactan juntas la medida cruda y la ajustada:

``` r

redactar(x = modelo, terminos = "anemia", desenlace = "bajo peso al nacer",
         crudos = TRUE)
#> [1] "Se encontró una asociación estadísticamente significativa entre anemia (Sí frente a No) y bajo peso al nacer, tanto en el análisis crudo (RPc = 1,84; IC95%: 1,05 a 3,21; p = 0,032) como en el ajustado (RPa = 1,77; IC95%: 1,01 a 3,09; p = 0,047)."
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
#> [1] "La tabla 4 presenta el modelo de regresión de Poisson para anemia. En cuanto a grupo de estudio, frente a control, la categoría intervención se asoció con menor prevalencia de anemia (RPaj = 0,52; IC95%: 0,39 a 0,69; p < 0,001). Respecto a zona de residencia, frente a urbana, la categoría rural se asoció con mayor prevalencia de anemia (RPaj = 1,62; IC95%: 1,24 a 2,11; p < 0,001). En relación con edad gestacional, cada unidad adicional se asoció con mayor prevalencia de anemia (RPaj = 1,02; IC95%: 1,004 a 1,036; p = 0,014)."
```

Sin `tidy_fun`, gtsummary usa la varianza clásica del modelo y los
intervalos de confianza y valores p cambian. Como
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
toma las cifras de la tabla, el texto siempre coincide con lo que la
tabla muestra.
