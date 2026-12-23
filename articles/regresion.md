# Regresión

``` r

library(redactaR)
```

Con modelos de regresión logística (OR) y de Poisson (RP, con varianza
robusta por defecto),
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
escribe una oración por variable. Con `terminos` eliges cuáles redactar:

``` r

datos <- data.frame(
  anemia = c(1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0,
             0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  sexo   = factor(rep(c("mujer", "varon"), each = 20)),
  edad   = c(25, 42, 29, 45, 47, 17, 33, 45, 34, 31, 48, 30, 38, 34, 18,
             46, 23, 16, 26, 47, 45, 39, 37, 49, 37, 39, 33, 35, 25, 20,
             48, 46, 38, 42, 16, 31, 41, 22, 26, 23)
)
modelo <- glm(formula = anemia ~ sexo + edad, family = poisson, data = datos)
redactar(x = modelo, terminos = "edad")
#> [1] "Se encontró una asociación estadísticamente significativa entre edad y anemia (RP = 0,94; IC95%: 0,91 a 0,98; p = 0,006)."
```

Con `crudos = TRUE` se redactan juntas la medida cruda y la ajustada:

``` r

redactar(x = modelo, terminos = "edad", crudos = TRUE)
#> [1] "Se encontró una asociación estadísticamente significativa entre edad y anemia, tanto en el análisis crudo (RPc = 0,94; IC95%: 0,90 a 0,98; p = 0,007) como en el ajustado (RPa = 0,94; IC95%: 0,91 a 0,98; p = 0,006)."
```
