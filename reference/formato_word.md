# Formato del documento de Word

Define el formato que
[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md)
aplica a los párrafos, los títulos y las tablas. Los valores por defecto
siguen el formato habitual de las tesis: Arial 11, interlineado 1,5 y
texto justificado.

## Usage

``` r
formato_word(
  fuente = "Arial",
  tamano_texto = 11,
  interlineado = 1.5,
  alineacion = c("justificado", "izquierda", "centro", "derecha"),
  tamano_tabla = 9,
  tamano_notas = 8,
  alto_fila = 0.5,
  notas_una_linea = TRUE,
  idioma = "es"
)
```

## Arguments

- fuente:

  Fuente de todo el documento. Por defecto, `"Arial"`.

- tamano_texto:

  Tamaño de los párrafos y títulos, en puntos. Por defecto, 11.

- interlineado:

  Interlineado de los párrafos. Por defecto, 1,5.

- alineacion:

  Alineación de los párrafos: `"justificado"` (por defecto),
  `"izquierda"`, `"centro"` o `"derecha"`.

- tamano_tabla:

  Tamaño del contenido de las tablas, en puntos. Por defecto, 9.

- tamano_notas:

  Tamaño de las notas al pie de las tablas, en puntos. Por defecto, 8.

- alto_fila:

  Alto mínimo de las filas de las tablas, en centímetros. Si el
  contenido de una celda necesita más de una línea, la fila crece. Por
  defecto, 0,5.

- notas_una_linea:

  Si `TRUE` (por defecto), las notas al pie de las tablas se escriben en
  una sola línea, separadas por punto y coma.

- idioma:

  Idioma de corrección del documento, el que Word usa para revisar la
  ortografía: `"es"` (por defecto, español de España, `"es-ES"`), `"en"`
  (inglés de Estados Unidos, `"en-US"`) o un código exacto como
  `"es-PE"` o `"es-MX"`. Sin él, Word revisaría el texto en inglés y
  subrayaría en rojo las palabras en español.

## Value

Un objeto de clase `formato_word` para el argumento `formato` de
[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md).

## Examples

``` r
formato_word()
#> Formato de Word
#>   Párrafos: Arial 11 | interlineado 1.5 | justificado 
#>   Tablas: Arial 9 | notas 8 | alto de fila 0.5 cm
#>   Notas en una línea: sí 
#>   Idioma de corrección: es-ES 
formato_word(fuente = "Times New Roman", tamano_texto = 12, interlineado = 2)
#> Formato de Word
#>   Párrafos: Times New Roman 12 | interlineado 2 | justificado 
#>   Tablas: Times New Roman 9 | notas 8 | alto de fila 0.5 cm
#>   Notas en una línea: sí 
#>   Idioma de corrección: es-ES 
```
