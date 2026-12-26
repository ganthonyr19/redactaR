# Tablas de gtsummary y Word

``` r

library(redactaR)
library(gtsummary)
```

Si tus tablas están hechas con gtsummary,
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
escribe el párrafo de la tabla completa, con las cifras tomadas de la
propia tabla. Los ejemplos usan `gestantes`, datos simulados de un
estudio de anemia que vienen con redactaR
([`?gestantes`](https://ganthonyr19.github.io/redactaR/reference/gestantes.md)).

## Tabla descriptiva

``` r

tabla_1 <- tbl_summary(data = gestantes, include = -c(id, grupo))
redactar(x = tabla_1, numero = 1, unidad = "gestantes")
#> Se analizó a un total de 300 gestantes. La tabla 1 presenta las
#> características de la muestra de estudio. La mediana de edad fue de 26,0
#> (Q1-Q3: 22,0-30,0). En cuanto a zona de residencia, predominó la categoría
#> urbana (51,7%; n = 155). Respecto a nivel educativo, la categoría más
#> frecuente fue secundaria (53,4%; n = 156), seguida de primaria (26,7%; n =
#> 78). La mediana de edad gestacional fue de 25,0 (Q1-Q3: 18,0-32,0). La
#> mediana de hemoglobina fue de 11,1 (Q1-Q3: 10,5-11,9). La frecuencia de
#> anemia fue de 44,0% (n = 132). La frecuencia de bajo peso al nacer fue de
#> 14,7% (n = 44). Se registraron datos perdidos en nivel educativo (n = 8) y
#> edad gestacional (n = 5).
```

Si una tabla presenta la media y la desviación estándar, el texto
también:

``` r

tbl_summary(
  data = gestantes,
  include = c(edad, hemoglobina),
  statistic = list(all_continuous() ~ "{mean} ({sd})")
) |>
  redactar(numero = 1, unidad = "gestantes")
#> Se analizó a un total de 300 gestantes. La tabla 1 presenta las
#> características de la muestra de estudio. La media de edad fue de 26,3 (DE =
#> 5,6). La media de hemoglobina fue de 11,2 (DE = 1,1).
```

## Tabla con grupos y valor p

También redacta tablas con `by` y
[`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html):
los valores de cada grupo, la prueba que usó gtsummary y su valor p. Con
`grupo` indicas cómo nombrar la variable de grupo en el texto:

``` r

tabla_2 <- tbl_summary(
  data = gestantes,
  by = grupo,
  include = c(edad, zona, nivel_educativo, hemoglobina, anemia)
) |>
  add_p(pvalue_fun = label_style_pvalue(digits = 3))
redactar(x = tabla_2, numero = 2, grupo = "el grupo de estudio")
#> La tabla 2 presenta la distribución de las variables según el grupo de
#> estudio. La mediana de edad fue de 25,5 (Q1-Q3: 21,0-30,0) en control y 26,0
#> (Q1-Q3: 23,0-30,0) en intervención, sin diferencias estadísticamente
#> significativas según el grupo de estudio (U de Mann-Whitney, p = 0,192). En
#> cuanto a zona de residencia, la categoría urbana representó 52,0% (n = 78) en
#> control y 51,3% (n = 77) en intervención, sin diferencias estadísticamente
#> significativas según el grupo de estudio (chi cuadrado, p = 0,908). Respecto
#> a nivel educativo, la categoría más frecuente fue secundaria en todos los
#> grupos (54,4% en control y 52,4% en intervención), sin diferencias
#> estadísticamente significativas según el grupo de estudio (chi cuadrado, p =
#> 0,290). La mediana de hemoglobina fue de 10,9 (Q1-Q3: 10,3-11,4) en control y
#> 11,6 (Q1-Q3: 10,8-12,3) en intervención, con diferencias estadísticamente
#> significativas según el grupo de estudio (U de Mann-Whitney, p < 0,001). La
#> frecuencia de anemia fue de 58,0% (n = 87) en control y 30,0% (n = 45) en
#> intervención, con diferencias estadísticamente significativas según el grupo
#> de estudio (chi cuadrado, p < 0,001).
```

### Valor p con tres decimales

[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
escribe el valor p con tres decimales (p = 0,192), como piden la mayoría
de tesis y revistas. Por defecto, gtsummary muestra un solo decimal
cuando p es mayor de 0,1 (0,2), y la tabla y el texto no coincidirían.
Para que coincidan, pide tres decimales en
[`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html):

``` r

add_p(pvalue_fun = label_style_pvalue(digits = 3))
```

O fíjalo una sola vez, al inicio de tu script, para todas las tablas:

``` r

set_gtsummary_theme(list("pkgwide-fn:pvalue_fun" = label_style_pvalue(digits = 3)))
```

### Unidades de medida

Con `unidades` escribes la unidad junto a la media o la mediana. Es un
vector con nombres: el nombre de la variable (como está en los datos) y
su unidad. Si la unidad termina en un espacio, va antes del número, como
los soles (`"S/ "`):

``` r

tbl_summary(data = gestantes, include = c(edad, hemoglobina)) |>
  redactar(numero = 1, unidad = "gestantes",
           unidades = c(edad = "años", hemoglobina = "g/dL"))
#> Se analizó a un total de 300 gestantes. La tabla 1 presenta las
#> características de la muestra de estudio. La mediana de edad fue de 26,0 años
#> (Q1-Q3: 22,0-30,0). La mediana de hemoglobina fue de 11,1 g/dL (Q1-Q3:
#> 10,5-11,9).
```

No lo confundas con `unidad`, que es la unidad de análisis (“gestantes”,
“hogares”).

### Prueba usada

Ojo: por defecto,
[`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html)
compara las variables numéricas con U de Mann-Whitney o Kruskal-Wallis.
Si quieres t de Student o ANOVA, indícalo en `add_p(test = ...)`; el
texto siempre nombra la prueba que se usó.

## Exportar a Word

[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md)
crea un documento de Word con textos, títulos y tablas (de gtsummary,
flextable o data frames) en el orden que indiques. Después de `archivo`,
los elementos van sin nombre:

``` r

exportar_word(
  archivo = "resultados.docx",
  redactar(x = tabla_2, numero = 2, grupo = "el grupo de estudio"),  # párrafo
  titulo(texto = "Tabla 2. Características según el grupo de estudio"), # título
  tabla_2                                                               # tabla
)
```

[`titulo()`](https://ganthonyr19.github.io/redactaR/reference/titulo.md)
centra el texto encima de la tabla que le sigue y lo mantiene unido a
ella. Un texto sin
[`titulo()`](https://ganthonyr19.github.io/redactaR/reference/titulo.md)
se escribe como párrafo.

### Subtítulos de resultados

Para separar las secciones de resultados, como en una tesis, usa
[`subtitulo()`](https://ganthonyr19.github.io/redactaR/reference/subtitulo.md).
En Word se escribe en cursiva, alineado a la izquierda y unido al
párrafo que le sigue:

``` r

exportar_word(
  archivo = "resultados.docx",
  subtitulo(texto = "Análisis bivariado según el grupo de estudio"),     # subtítulo
  redactar(x = tabla_2, numero = 2, grupo = "el grupo de estudio"),     # párrafo
  titulo(texto = "Tabla 2. Características según el grupo de estudio"), # título
  tabla_2                                                               # tabla
)
```

| Función | Qué es | Argumento |
|----|----|----|
| [`titulo()`](https://ganthonyr19.github.io/redactaR/reference/titulo.md) | Título de una tabla: centrado, encima de la tabla | `texto`: el título, por ejemplo `"Tabla 2. Características..."` |
| [`subtitulo()`](https://ganthonyr19.github.io/redactaR/reference/subtitulo.md) | Subtítulo de una sección de resultados: en cursiva, a la izquierda | `texto`: el subtítulo, por ejemplo `"Análisis bivariado..."` |

### Formato

Por defecto,
[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md)
usa
[`formato_word()`](https://ganthonyr19.github.io/redactaR/reference/formato_word.md):

| Elemento | Formato |
|----|----|
| Párrafos | Arial 11, interlineado 1,5, justificados |
| Títulos | Arial 11, centrados, sin negrita |
| Tablas | Arial 9, sin espacio antes ni después, filas de 0,5 cm como mínimo |
| Notas al pie | Arial 8, en una sola línea separadas por punto y coma |

El documento queda marcado en español, para que Word revise la
ortografía en ese idioma y no subraye en rojo el texto.

Puedes cambiar cualquiera de esos valores con los argumentos de
[`formato_word()`](https://ganthonyr19.github.io/redactaR/reference/formato_word.md):

| Argumento | Qué es | Por defecto |
|----|----|----|
| `fuente` | Fuente de todo el documento | `"Arial"` |
| `tamano_texto` | Tamaño de párrafos y títulos, en puntos | `11` |
| `interlineado` | Interlineado de los párrafos | `1.5` |
| `alineacion` | Alineación de los párrafos: `"justificado"`, `"izquierda"`, `"centro"` o `"derecha"` | `"justificado"` |
| `tamano_tabla` | Tamaño del contenido de las tablas, en puntos | `9` |
| `tamano_notas` | Tamaño de las notas al pie de las tablas, en puntos | `8` |
| `alto_fila` | Alto mínimo de las filas de las tablas, en centímetros | `0.5` |
| `notas_una_linea` | Si `TRUE`, las notas al pie van en una sola línea, separadas por punto y coma | `TRUE` |
| `idioma` | Idioma de corrección de Word: `"es"` (español), `"en"` (inglés) o un código como `"es-PE"` o `"es-MX"` | `"es"` |

Por ejemplo, con Times New Roman 12 a doble espacio:

``` r

exportar_word(
  archivo = "resultados.docx",
  redactar(x = tabla_2, numero = 2),
  titulo(texto = "Tabla 2. Características según el grupo de estudio"),
  tabla_2,
  formato = formato_word(fuente = "Times New Roman", tamano_texto = 12,
                         interlineado = 2)
)
```

Con `formato = NULL`, los textos usan el estilo normal de Word, las
tablas se exportan tal como vienen y el idioma queda como en la
plantilla.

### Idioma y decimales de la tabla

Los textos de la tabla («Característica», «Mediana», «p-valor»), la coma
decimal y el número de decimales los decide gtsummary, no redactaR. Para
tener la tabla en español y con coma decimal, escribe esto antes de
crear tus tablas:

``` r

theme_gtsummary_language(language = "es", decimal.mark = ",", big.mark = " ")
```
