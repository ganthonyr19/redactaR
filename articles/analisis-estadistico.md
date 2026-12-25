# Apartado de análisis estadístico

[`redactar_metodos()`](https://ganthonyr19.github.io/redactaR/reference/redactar_metodos.md)
escribe el apartado de análisis estadístico de tu tesis o artículo a
partir de **las mismas tablas de gtsummary que presentas en los
resultados**. Así, lo que dices en los métodos (las pruebas, el modelo,
la medida) siempre coincide con lo que muestran las tablas.

Lo que no se puede saber mirando una tabla, como la forma en que
evaluaste la normalidad o elegiste las variables de ajuste, lo indicas
con argumentos. Si falta algo necesario, el texto deja un espacio
marcado como `[COMPLETAR: ...]`, que
[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md)
resalta en amarillo para que no se te pase.

## Estructura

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

## Argumentos

| Argumento | Qué es | Si lo omites |
|----|----|----|
| `...` | Las tablas de gtsummary del estudio: [`tbl_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_summary.html) (con o sin `by` y [`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html)), [`tbl_stack()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_stack.html), [`tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html), [`tbl_uvregression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_uvregression.html) o [`tbl_merge()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_merge.html). | Error: se necesita al menos una tabla. |
| `normalidad` | Cómo evaluaste la normalidad de las variables numéricas, por ejemplo `"la prueba de Shapiro-Wilk, histogramas y gráficos Q-Q"`. | Queda `[COMPLETAR]`, solo si hay variables numéricas. |
| `seleccion` | Cómo elegiste las variables del modelo ajustado, por ejemplo `"criterio epidemiológico"`. | Queda `[COMPLETAR]`, solo si hay un modelo ajustado. |
| `supuestos` | Qué supuestos del modelo verificaste, por ejemplo `"la multicolinealidad mediante el factor de inflación de la varianza (VIF < 10)"`. | Queda `[COMPLETAR]`, solo si hay regresión. |
| `perdidos` | Cómo trataste los datos perdidos, por ejemplo `"un análisis de casos completos"`. | Queda `[COMPLETAR]`, solo si tus tablas tienen datos perdidos. |
| `diseno` | El diseño muestral, si corresponde, por ejemplo `"el diseño muestral complejo de la ENAHO"`. | No se menciona. |
| `ide` | El entorno de trabajo, por ejemplo `"RStudio"`. | No se menciona. |
| `alfa` | Nivel de significancia. | 0,05. |
| `idioma` | `"es"` (español) o `"en"` (inglés). | Español. |

## Qué deduce de las tablas

| Sección | Lo que toma de las tablas |
|----|----|
| Software | La versión de R y del paquete gtsummary. |
| Análisis descriptivo | Si describiste las variables numéricas con media y desviación estándar, con mediana y rango intercuartílico, o con ambas. |
| Análisis bivariado | Las pruebas que realmente usó [`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html) (chi cuadrado, Fisher, U de Mann-Whitney, Kruskal-Wallis, t de Student, ANOVA). |
| Modelo de regresión | Si es logística (OR), de Poisson (RP), lineal (β) o de Cox (HR); si usa varianza robusta ([`tidy_robust()`](https://www.danieldsjoberg.com/gtsummary/reference/custom_tidiers.html)); si hay análisis crudo y ajustado, o modelos estratificados; las variables del modelo ajustado y el nivel de confianza. |

Cada sección aparece solo si pasas tablas de ese tipo. Si tu estudio no
tiene regresión, no aparece esa sección; si no usaste
[`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html),
no aparece el análisis bivariado. La frase del nivel de significancia va
al final de la última sección que tenga pruebas.

## Ejemplo

Las tablas son las de los ejemplos de [Tablas de gtsummary y
Word](https://ganthonyr19.github.io/redactaR/articles/tablas-y-word.md)
y
[Regresión](https://ganthonyr19.github.io/redactaR/articles/regresion.md),
con los datos `gestantes`:

``` r

library(redactaR)
library(gtsummary)

tabla_1 <- tbl_summary(data = gestantes, include = -c(id, grupo))

tabla_2 <- tbl_summary(
  data = gestantes,
  by = grupo,
  include = c(edad, zona, hemoglobina, anemia)
) |>
  add_p(pvalue_fun = label_style_pvalue(digits = 3))

datos_modelo <- tidyr::drop_na(gestantes, anemia, grupo, zona, edad_gestacional)
robusta <- \(x, ...) tidy_robust(x, vcov = "HC0", ...)

crudo <- tbl_uvregression(
  data = datos_modelo,
  y = anemia == "Sí",
  include = c(grupo, zona, edad_gestacional),
  method = glm,
  method.args = list(family = poisson),
  exponentiate = TRUE,
  tidy_fun = robusta
)
ajustado <- tbl_regression(
  x = glm(formula = (anemia == "Sí") ~ grupo + zona + edad_gestacional,
          family = poisson, data = datos_modelo),
  exponentiate = TRUE,
  tidy_fun = robusta
)
tabla_5 <- tbl_merge(tbls = list(crudo, ajustado),
                     tab_spanner = c("Crudo", "Ajustado"))
```

Sin argumentos, el texto marca lo que falta completar:

``` r

redactar_metodos(tabla_1, tabla_2, tabla_5)
#> Los datos se analizaron con R versión 4.6.2 (R Core Team, 2026). Las
#> tablas se elaboraron con el paquete gtsummary (versión 2.7.0). Los
#> datos perdidos se manejaron mediante [COMPLETAR: cómo se trataron los
#> datos perdidos, por ejemplo, un análisis de casos completos].
#> 
#> Análisis descriptivo
#> 
#> Las variables categóricas se presentaron mediante frecuencias absolutas
#> y relativas, y las variables numéricas mediante mediana y rango
#> intercuartílico (Q1-Q3). La normalidad de las variables numéricas se
#> evaluó mediante [COMPLETAR: método, por ejemplo, la prueba de
#> Shapiro-Wilk e histogramas].
#> 
#> Análisis bivariado
#> 
#> Las variables categóricas se compararon entre grupos mediante la prueba
#> de chi cuadrado de Pearson, y las variables numéricas, mediante la
#> prueba U de Mann-Whitney.
#> 
#> Modelo de regresión
#> 
#> Se estimaron razones de prevalencia (RP) mediante regresión de Poisson
#> con varianza robusta, en análisis crudo y ajustado. El modelo ajustado
#> incluyó grupo de estudio, zona de residencia y edad gestacional. Las
#> variables del modelo se seleccionaron según [COMPLETAR: criterio, por
#> ejemplo, criterio epidemiológico o un valor p menor de 0,20 en el
#> análisis crudo]. Se evaluó [COMPLETAR: supuestos del modelo, por
#> ejemplo, la multicolinealidad mediante el factor de inflación de la
#> varianza]. Se reportaron las RP con sus intervalos de confianza al 95%
#> (IC95%). En todos los análisis se consideró un nivel de significancia
#> de 0,05.
```

Con los argumentos, el apartado queda completo:

``` r

metodos <- redactar_metodos(
  tabla_1, tabla_2, tabla_5,
  normalidad = "la prueba de Shapiro-Wilk, histogramas y gráficos Q-Q",
  seleccion = "criterio epidemiológico",
  supuestos = "la multicolinealidad mediante el factor de inflación de la varianza (VIF < 10)",
  perdidos = "un análisis de casos completos",
  ide = "RStudio"
)
metodos
#> Los datos se analizaron con R versión 4.6.2 (R Core Team, 2026),
#> utilizando RStudio. Las tablas se elaboraron con el paquete gtsummary
#> (versión 2.7.0). Los datos perdidos se manejaron mediante un análisis
#> de casos completos.
#> 
#> Análisis descriptivo
#> 
#> Las variables categóricas se presentaron mediante frecuencias absolutas
#> y relativas, y las variables numéricas mediante mediana y rango
#> intercuartílico (Q1-Q3). La normalidad de las variables numéricas se
#> evaluó mediante la prueba de Shapiro-Wilk, histogramas y gráficos Q-Q.
#> 
#> Análisis bivariado
#> 
#> Las variables categóricas se compararon entre grupos mediante la prueba
#> de chi cuadrado de Pearson, y las variables numéricas, mediante la
#> prueba U de Mann-Whitney.
#> 
#> Modelo de regresión
#> 
#> Se estimaron razones de prevalencia (RP) mediante regresión de Poisson
#> con varianza robusta, en análisis crudo y ajustado. El modelo ajustado
#> incluyó grupo de estudio, zona de residencia y edad gestacional. Las
#> variables del modelo se seleccionaron según criterio epidemiológico. Se
#> evaluó la multicolinealidad mediante el factor de inflación de la
#> varianza (VIF < 10). Se reportaron las RP con sus intervalos de
#> confianza al 95% (IC95%). En todos los análisis se consideró un nivel
#> de significancia de 0,05.
```

## Llevarlo a Word

[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md)
acepta el apartado como cualquier otro elemento. Los subtítulos salen en
cursiva y los `[COMPLETAR: ...]` que queden, resaltados en amarillo:

``` r

exportar_word(
  archivo = "metodos.docx",
  metodos
)
```
