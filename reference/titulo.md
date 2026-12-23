# Título de una tabla para exportar_word()

Marca un texto como título de tabla. En
[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md),
el título se escribe centrado, sin negrita y unido a la tabla que le
sigue (no se separan entre páginas).

## Usage

``` r
titulo(texto)
```

## Arguments

- texto:

  Texto del título, por ejemplo
  `"Tabla 1. Características de los participantes"`.

## Value

El texto, marcado como título.

## Examples

``` r
titulo(texto = "Tabla 1. Edad de los participantes")
#> Título: Tabla 1. Edad de los participantes 
```
