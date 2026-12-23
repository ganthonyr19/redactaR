# Formatear un valor p

Convierte un valor p numérico en texto listo para redactar, con coma o
punto decimal según el idioma.

## Usage

``` r
formatear_p(p, digitos = 3, idioma = c("es", "en"))
```

## Arguments

- p:

  Vector numérico de valores p, entre 0 y 1.

- digitos:

  Número de decimales. Por defecto, 3.

- idioma:

  `"es"` (coma decimal) o `"en"` (punto decimal).

## Value

Vector de texto, por ejemplo `"p = 0,021"` o `"p < 0,001"`.

## Examples

``` r
formatear_p(0.0213)
#> [1] "p = 0,021"
formatear_p(0.00004)
#> [1] "p < 0,001"
formatear_p(0.0213, idioma = "en")
#> [1] "p = 0.021"
```
