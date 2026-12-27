
<!-- README.md se genera a partir de README.Rmd. Edita este archivo. -->
<!-- badges: start -->

[![R-CMD-check](https://github.com/ganthonyr19/redactaR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/ganthonyr19/redactaR/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

# redactaR <a href="https://ganthonyr19.github.io/redactaR/"><img src="man/figures/logo.png" align="right" height="200" alt="Sticker de redactaR" /></a>

**redactaR** convierte los resultados de tus análisis en R en el párrafo
de resultados listo para tu tesis o artículo, redactado en español, con
coma decimal y el formato que piden las facultades y revistas de
ciencias de la salud. También puede redactar en inglés.

> **Versión beta.** redactaR está en prueba pública antes de llegar a
> CRAN. Pruébalo con tus propias tablas y cuéntanos qué mejorarías:
> [reporta un error o sugiere una
> mejora](https://github.com/ganthonyr19/redactaR/issues/new/choose).
> Las sugerencias sobre la redacción son especialmente bienvenidas.

<p align="center">
<img src="https://raw.githubusercontent.com/ganthonyr19/redactaR/main/man/figures/demo.gif" alt="Animación: se crea una tabla con gtsummary en RStudio y redactar() escribe el párrafo de resultados con sus cifras" width="100%"/>
</p>

## Instalación

``` r
# install.packages("pak")
pak::pak("ganthonyr19/redactaR")
```

## Ejemplo

Haces tu tabla con gtsummary como siempre y `redactar()` escribe el
párrafo completo, con las cifras, la prueba y el valor p tomados de la
propia tabla. El ejemplo usa `gestantes`, datos simulados de un estudio
de anemia que vienen con el paquete:

``` r
library(redactaR)
library(gtsummary)

tabla_2 <- tbl_summary(
  data = gestantes,
  by = grupo,
  include = c(edad, zona, hemoglobina, anemia)
) |>
  add_p(pvalue_fun = label_style_pvalue(digits = 3))  # p con 3 decimales

redactar(x = tabla_2, numero = 2, grupo = "el grupo de estudio")
#> La tabla 2 presenta la distribución de las variables según el grupo de
#> estudio. La mediana de edad fue de 25,5 (Q1-Q3: 21,0-30,0) en control y 26,0
#> (Q1-Q3: 23,0-30,0) en intervención, sin diferencias estadísticamente
#> significativas según el grupo de estudio (U de Mann-Whitney, p = 0,192). En
#> cuanto a zona de residencia, la categoría urbana representó 52,0% (n = 78) en
#> control y 51,3% (n = 77) en intervención, sin diferencias estadísticamente
#> significativas según el grupo de estudio (chi cuadrado, p = 0,908). La
#> mediana de hemoglobina fue de 10,9 (Q1-Q3: 10,3-11,4) en control y 11,6
#> (Q1-Q3: 10,8-12,3) en intervención, con diferencias estadísticamente
#> significativas según el grupo de estudio (U de Mann-Whitney, p < 0,001). La
#> frecuencia de anemia fue de 58,0% (n = 87) en control y 30,0% (n = 45) en
#> intervención, con diferencias estadísticamente significativas según el grupo
#> de estudio (chi cuadrado, p < 0,001).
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
