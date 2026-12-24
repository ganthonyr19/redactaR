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
