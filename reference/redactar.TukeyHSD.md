# Redactar comparaciones post hoc de Tukey

Redacta el resultado de
[`TukeyHSD()`](https://rdrr.io/r/stats/TukeyHSD.html) sobre un ANOVA de
un factor: qué pares de grupos difieren, con la diferencia de medias, su
intervalo de confianza y el valor p ajustado.

## Usage

``` r
# S3 method for class 'TukeyHSD'
redactar(x, alfa = 0.05, idioma = c("es", "en"), ...)
```

## Arguments

- x:

  Objeto creado con
  [`TukeyHSD()`](https://rdrr.io/r/stats/TukeyHSD.html) sobre un modelo
  [`aov()`](https://rdrr.io/r/stats/aov.html) de un factor.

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
datos <- data.frame(
  hb   = c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1,
           12.1, 11.5, 13.2, 12.8, 11.9, 12.4,
           13.0, 13.6, 12.9, 14.1, 13.4, 13.8),
  edad = factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
)
redactar(TukeyHSD(aov(hb ~ edad, data = datos)))
#> Las comparaciones post hoc de Tukey mostraron diferencias estadísticamente
#> significativas entre adultos y adolescentes (diferencia = 1,27; IC95%: 0,50 a
#> 2,04; p = 0,002), entre adultos mayores y adolescentes (diferencia = 2,42;
#> IC95%: 1,65 a 3,19; p < 0,001) y entre adultos mayores y adultos (diferencia
#> = 1,15; IC95%: 0,38 a 1,92; p = 0,004).
#> 
```
