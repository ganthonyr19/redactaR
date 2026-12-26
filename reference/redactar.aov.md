# Redactar un ANOVA de un factor

Redacta el resultado de un ANOVA de un factor hecho con
[`aov()`](https://rdrr.io/r/stats/aov.html): la media de cada grupo, el
estadístico F, el valor p y el tamaño del efecto (eta cuadrado).

## Usage

``` r
# S3 method for class 'aov'
redactar(
  x,
  variables = NULL,
  grupos = NULL,
  alfa = 0.05,
  idioma = c("es", "en"),
  ...
)
```

## Arguments

- x:

  Objeto creado con [`aov()`](https://rdrr.io/r/stats/aov.html), con un
  solo factor.

- variables:

  Nombre de la variable numérica, por ejemplo `"hemoglobina"`. Si se
  omite, no se menciona.

- grupos:

  Nombres de los grupos en el orden de los niveles del factor. Si se
  omite, se usan los niveles.

- alfa:

  Nivel de significancia. Por defecto, 0,05.

- idioma:

  `"es"` o `"en"`.

- ...:

  No se usa.

## Value

Texto con el párrafo de resultados.

## Examples

``` r
datos <- data.frame(
  hb   = c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1,
           12.1, 11.5, 13.2, 12.8, 11.9, 12.4,
           13.0, 13.6, 12.9, 14.1, 13.4, 13.8),
  edad = factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
)
redactar(aov(hb ~ edad, data = datos), variables = "hemoglobina")
#> Se encontró una diferencia estadísticamente significativa en hemoglobina
#> entre adolescentes, adultos y adultos mayores (medias: 11,05, 12,32 y 13,47;
#> F(2, 15) = 33,24; p < 0,001; η² = 0,82).
#> 
```
