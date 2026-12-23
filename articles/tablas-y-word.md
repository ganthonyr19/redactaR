# Tablas de gtsummary y Word

``` r

library(redactaR)
library(gtsummary)
```

Si tus tablas están hechas con gtsummary,
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
escribe el párrafo de la tabla completa, con las cifras tomadas de la
propia tabla:

``` r

tabla <- tbl_summary(
  data = data.frame(
    sexo = c(rep("Hombre", 13), rep("Mujer", 7)),
    edad = c(25, 31, 45, 52, 38, 61, 47, 33, 58, 40,
             29, 66, 51, 44, 37, 55, 48, 62, 35, 42)
  ),
  label = list(sexo ~ "Sexo", edad ~ "Edad"),
  statistic = list(all_continuous() ~ "{mean} ({sd})")
)
redactar(x = tabla, numero = 1, unidad = "pacientes")
#> [1] "Se analizó a un total de 20 pacientes. La tabla 1 presenta las características de la muestra de estudio. En cuanto a sexo, predominó la categoría hombre (65,0%; n = 13). La media de edad fue de 45,0 (DE = 11,7)."
```

También redacta tablas con `by` y
[`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html):
los valores de cada grupo, la prueba que usó gtsummary y su valor p. Con
`grupo` indicas cómo nombrar la variable de grupo en el texto:

``` r

datos <- data.frame(
  grupo  = rep(c("Control", "Caso"), each = 10),
  anemia = c(rep("Sí", 2), rep("No", 8), rep("Sí", 7), rep("No", 3)),
  hb     = c(13.1, 12.8, 13.5, 12.9, 13.3, 12.7, 13.0, 13.6, 12.5, 13.2,
             11.2, 10.8, 11.5, 11.9, 10.5, 11.1, 12.0, 11.4, 10.9, 11.6)
)
tabla_2 <- tbl_summary(
  data = datos,
  by = grupo,
  label = list(anemia ~ "Anemia", hb ~ "Hemoglobina")
) |>
  add_p()
redactar(x = tabla_2, numero = 2, grupo = "el grupo de estudio")
#> [1] "La tabla 2 presenta la distribución de las variables según el grupo de estudio. La frecuencia de anemia fue de 70,0% (n = 7) en caso y 20,0% (n = 2) en control. La mediana de hemoglobina fue de 11,3 (Q1-Q3: 10,9-11,6) en caso y 13,1 (Q1-Q3: 12,8-13,3) en control."
```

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

Puedes cambiar cualquiera de esos valores:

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

Con `formato = NULL`, los textos usan el estilo normal de Word y las
tablas se exportan tal como vienen.

### Idioma y decimales de la tabla

Los textos de la tabla («Característica», «Mediana», «p-valor»), la coma
decimal y el número de decimales los decide gtsummary, no redactaR. Para
tener la tabla en español y con coma decimal, escribe esto antes de
crear tus tablas:

``` r

theme_gtsummary_language(language = "es", decimal.mark = ",", big.mark = " ")
```
