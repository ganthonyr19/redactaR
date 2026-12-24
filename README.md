
<!-- README.md se genera a partir de README.Rmd. Edita este archivo. -->

# redactaR <a href="https://ganthonyr19.github.io/redactaR/"><img src="man/figures/logo.png" align="right" height="200" alt="Sticker de redactaR" /></a>

**redactaR** convierte los resultados de tus análisis en R en el párrafo
de resultados listo para tu tesis o artículo, redactado en español, con
coma decimal y el formato que piden las facultades y revistas de
ciencias de la salud. También puede redactar en inglés.

> Estado: en desarrollo. Las funciones y sus resultados pueden cambiar.

## Instalación

``` r
# install.packages("pak")
pak::pak("ganthonyr19/redactaR")
```

## Ejemplo

Haces tu tabla con gtsummary como siempre y `redactar()` escribe el
párrafo completo, con las cifras, la prueba y el valor p tomados de la
propia tabla:

``` r
library(redactaR)
library(gtsummary)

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
#> [1] "La tabla 2 presenta la distribución de las variables según el grupo de estudio. La frecuencia de anemia fue de 70,0% (n = 7) en caso y 20,0% (n = 2) en control, sin diferencias estadísticamente significativas según el grupo de estudio (prueba exacta de Fisher, p = 0,070). La mediana de hemoglobina fue de 11,3 (Q1-Q3: 10,9-11,6) en caso y 13,1 (Q1-Q3: 12,8-13,3) en control, con diferencias estadísticamente significativas según el grupo de estudio (U de Mann-Whitney, p < 0,001)."
```

Y con `exportar_word()` llevas el párrafo, el título y la tabla a Word,
con formato de tesis (Arial 11, interlineado 1,5, texto justificado y
tabla en Arial 9):

``` r
exportar_word(
  archivo = "resultados.docx",
  redactar(x = tabla_2, numero = 2, grupo = "el grupo de estudio"),  # párrafo
  titulo(texto = "Tabla 2. Características según el grupo de estudio"), # título
  tabla_2                                                               # tabla
)
```

Así se ve en Word:

<p align="center">
<img src="man/figures/resultado-word.png" alt="Párrafo de resultados, título y tabla exportados a Word con redactaR" width="80%"/>
</p>
<!-- GIF de demostración: guardar en man/figures/demo.gif y descomentar
![](man/figures/demo.gif)
-->

## Más ejemplos

`redactar()` también trabaja con chi cuadrado, Fisher, t de Student, U
de Mann-Whitney, pruebas pareadas, ANOVA, Kruskal-Wallis, correlaciones,
post hoc y regresión logística y de Poisson. Encuentra todos los
ejemplos en el sitio del paquete:

- [Primeros pasos: estructura de `redactar()` y sus
  argumentos](https://ganthonyr19.github.io/redactaR/articles/primeros-pasos.html)
- [Pruebas de
  hipótesis](https://ganthonyr19.github.io/redactaR/articles/pruebas-de-hipotesis.html)
- [Regresión](https://ganthonyr19.github.io/redactaR/articles/regresion.html)
- [Tablas de gtsummary y
  Word](https://ganthonyr19.github.io/redactaR/articles/tablas-y-word.html)
- [Inglés y funciones de
  formato](https://ganthonyr19.github.io/redactaR/articles/idioma-y-formato.html)

<!-- Video: agregar el enlace de YouTube cuando esté listo
- [Video: redactaR en 3 minutos](https://www.youtube.com/...)
-->

## English

**redactaR** turns statistical results in R into ready-to-use results
paragraphs, written in Spanish by default, with an English option
(`idioma = "en"`).

## Autor

Anthony Romero-Cerdán ·
[anthonyromero.netlify.app](https://anthonyromero.netlify.app)

Contacto: <anthony.romeromh@gmail.com>

## Licencia

MIT
