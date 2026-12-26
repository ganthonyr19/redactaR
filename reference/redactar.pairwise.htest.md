# Redactar comparaciones por pares

Redacta el resultado de
[`pairwise.wilcox.test()`](https://rdrr.io/r/stats/pairwise.wilcox.test.html)
o [`pairwise.t.test()`](https://rdrr.io/r/stats/pairwise.t.test.html):
qué pares de grupos difieren, con el valor p ajustado por comparaciones
múltiples. Sirve como análisis post hoc de Kruskal-Wallis o de un ANOVA.

## Usage

``` r
# S3 method for class 'pairwise.htest'
redactar(x, alfa = 0.05, idioma = c("es", "en"), ...)
```

## Arguments

- x:

  Objeto creado con
  [`pairwise.wilcox.test()`](https://rdrr.io/r/stats/pairwise.wilcox.test.html)
  o [`pairwise.t.test()`](https://rdrr.io/r/stats/pairwise.t.test.html).

- alfa:

  Nivel de significancia. Por defecto, 0,05.

- idioma:

  `"es"` o `"en"`.

- ...:

  No se usa.

## Value

Texto con el párrafo de las comparaciones.

## Examples

``` r
hb   <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1,
         12.1, 11.5, 13.2, 12.8, 11.9, 12.4,
         13.0, 13.6, 12.9, 14.1, 13.4, 13.8)
edad <- factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
redactar(pairwise.wilcox.test(hb, edad))
#> Las comparaciones por pares con la U de Mann-Whitney (corrección de Holm)
#> mostraron diferencias estadísticamente significativas entre adultos y
#> adolescentes (p = 0,009), entre adultos mayores y adolescentes (p = 0,006) y
#> entre adultos mayores y adultos (p = 0,009).
#> 
```
