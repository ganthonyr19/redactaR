# Inglés y funciones de formato

Todas las funciones redactan en inglés con `idioma = "en"`: punto
decimal, “95% CI: a to b” y la redacción habitual de las revistas en
inglés.

``` r

library(redactaR)
prueba <- chisq.test(x = matrix(data = c(30, 10, 15, 25), nrow = 2))
redactar(x = prueba, variables = c("anemia", "sex"), idioma = "en")
#> [1] "A statistically significant association was found between anemia and sex (χ²(1) = 9.96, p = 0.002)."
```

## Funciones de formato

Las piezas que usa
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
también están disponibles por separado:

``` r

formatear_p(p = c(0.0213, 0.00004))
#> [1] "p = 0,021" "p < 0,001"
formatear_ic(inferior = 1.234, superior = 2.456)
#> [1] "IC95%: 1,23 a 2,46"
```
