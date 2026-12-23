# Formatear un intervalo de confianza

Convierte los límites de un intervalo de confianza en texto listo para
redactar, con el nivel de confianza y el separador según el idioma.

## Usage

``` r
formatear_ic(
  inferior,
  superior,
  nivel = 95,
  digitos = 2,
  idioma = c("es", "en")
)
```

## Arguments

- inferior, superior:

  Vectores numéricos con los límites del intervalo.

- nivel:

  Nivel de confianza en porcentaje. Por defecto, 95.

- digitos:

  Número de decimales. Por defecto, 2.

- idioma:

  `"es"` o `"en"`.

## Value

Vector de texto, por ejemplo `"IC95%: 1,23 a 2,46"`.

## Examples

``` r
formatear_ic(1.234, 2.456)
#> [1] "IC95%: 1,23 a 2,46"
formatear_ic(-0.5, 1.2, nivel = 90)
#> [1] "IC90%: -0,50 a 1,20"
formatear_ic(1.234, 2.456, idioma = "en")
#> [1] "95% CI: 1.23 to 2.46"
```
