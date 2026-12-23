# Formatear un conteo con separador de miles

Escribe los conteos con espacio como separador de miles en español ("277
136") y con coma en inglés ("277,136").

## Usage

``` r
formatear_n(n, idioma = c("es", "en"))
```

## Arguments

- n:

  Vector numérico de conteos.

- idioma:

  `"es"` o `"en"`.

## Value

Vector de texto.

## Examples

``` r
formatear_n(277136)
#> [1] "277 136"
formatear_n(277136, idioma = "en")
#> [1] "277,136"
```
