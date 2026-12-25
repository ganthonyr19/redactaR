# Redactar el apartado de análisis estadístico

Escribe el apartado de análisis estadístico de una tesis o artículo a
partir de las mismas tablas de gtsummary que presentas en los
resultados, para que métodos y resultados siempre coincidan. Deduce de
las tablas:

## Usage

``` r
redactar_metodos(
  ...,
  normalidad = NULL,
  seleccion = NULL,
  supuestos = NULL,
  perdidos = NULL,
  diseno = NULL,
  ide = NULL,
  alfa = 0.05,
  idioma = c("es", "en")
)
```

## Arguments

- ...:

  Tablas de gtsummary del estudio:
  [`tbl_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_summary.html)
  (con o sin `by` y
  [`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html)),
  [`tbl_stack()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_stack.html),
  [`tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html),
  [`tbl_uvregression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_uvregression.html)
  o
  [`tbl_merge()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_merge.html).

- normalidad:

  Cómo se evaluó la normalidad de las variables numéricas, por ejemplo
  `"la prueba de Shapiro-Wilk, histogramas y gráficos Q-Q"`.

- seleccion:

  Cómo se eligieron las variables del modelo ajustado, por ejemplo
  `"criterio epidemiológico y un valor p menor de 0,20 en el análisis crudo"`.

- supuestos:

  Qué supuestos del modelo se verificaron, por ejemplo
  `"la multicolinealidad mediante el factor de inflación de la varianza (VIF < 10)"`.

- perdidos:

  Cómo se trataron los datos perdidos, por ejemplo
  `"un análisis de casos completos"`. Solo se pide si las tablas tienen
  datos perdidos.

- diseno:

  Diseño muestral, si corresponde, por ejemplo
  `"el diseño muestral complejo de la ENAHO (factores de expansión, conglomerados y estratos)"`.
  Si se omite, no se menciona.

- ide:

  Entorno de trabajo, por ejemplo `"RStudio"`. Si se omite, no se
  menciona.

- alfa:

  Nivel de significancia. Por defecto, 0,05.

- idioma:

  `"es"` o `"en"`.

## Value

Un objeto de clase `metodos_redactar` con las secciones del apartado. Se
imprime como texto y se puede pasar a
[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md).

## Details

- la versión de R y de gtsummary;

- qué estadísticos se usaron para describir las variables;

- qué pruebas usó
  [`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html)
  en el análisis bivariado;

- el modelo de regresión (logística, Poisson, lineal o Cox), si la
  varianza es robusta, si hay análisis crudo y ajustado o estratificado,
  y las variables del modelo ajustado.

Lo que no se puede deducir de una tabla se indica con los argumentos. Si
falta algo necesario, el texto deja un espacio marcado como
`[COMPLETAR: ...]` para que no se olvide;
[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md)
lo resalta en amarillo.

Cada sección aparece solo si pasas tablas de ese tipo: sin tablas de
regresión no hay sección de regresión, y sin
[`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html)
no hay análisis bivariado.

## Examples

``` r
tabla_1 <- gtsummary::tbl_summary(data = gestantes, include = c(edad, zona))
tabla_2 <- gtsummary::add_p(
  gtsummary::tbl_summary(data = gestantes, by = grupo,
                         include = c(edad, anemia))
)
redactar_metodos(tabla_1, tabla_2,
                 normalidad = "la prueba de Shapiro-Wilk",
                 ide = "RStudio")
#> Los datos se analizaron con R versión 4.6.2 (R Core Team, 2026),
#> utilizando RStudio. Las tablas se elaboraron con el paquete gtsummary
#> (versión 2.7.0).
#> 
#> Análisis descriptivo
#> 
#> Las variables categóricas se presentaron mediante frecuencias absolutas
#> y relativas, y las variables numéricas mediante mediana y rango
#> intercuartílico (Q1-Q3). La normalidad de las variables numéricas se
#> evaluó mediante la prueba de Shapiro-Wilk.
#> 
#> Análisis bivariado
#> 
#> Las variables categóricas se compararon entre grupos mediante la prueba
#> de chi cuadrado de Pearson, y las variables numéricas, mediante la
#> prueba U de Mann-Whitney. En todos los análisis se consideró un nivel
#> de significancia de 0,05.
#> 
```
