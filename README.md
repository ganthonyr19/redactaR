
<!-- README.md se genera a partir de README.Rmd. Edita este archivo. -->

# redactaR

**redactaR** convierte los resultados de tus análisis en R en el párrafo
de resultados listo para tu tesis o artículo, redactado en español, con
coma decimal y el formato que piden las facultades y revistas de
ciencias de la salud. También puede redactar en inglés.

> Estado: en desarrollo. Las funciones y sus resultados pueden cambiar.

## Instalación

Puedes instalar la versión en desarrollo desde GitHub:

``` r
# install.packages("pak")
pak::pak("ganthonyr19/redactaR")
```

## Estructura de `redactar()`

`redactar()` es una sola función. Recibe en `x` el resultado de tu
análisis y, según qué objeto sea, acepta unos argumentos u otros:

``` r
# Pruebas de hipótesis: chisq.test(), fisher.test(), t.test(),
# wilcox.test(), kruskal.test(), cor.test()
redactar(
  x,
  variables = NULL,
  grupos = NULL,
  muestras = NULL,
  alfa = 0.05,
  idioma = c("es", "en")
)

# ANOVA de un factor: aov()
redactar(
  x,
  variables = NULL,
  grupos = NULL,
  alfa = 0.05,
  idioma = c("es", "en")
)

# Post hoc: TukeyHSD(), pairwise.wilcox.test(), pairwise.t.test()
redactar(
  x,
  alfa = 0.05,
  idioma = c("es", "en")
)

# Regresión logística y de Poisson: glm()
redactar(
  x,
  desenlace = NULL,
  terminos = NULL,
  etiquetas = NULL,
  medida = NULL,
  robusta = NULL,
  crudos = FALSE,
  nivel = 95,
  alfa = 0.05,
  idioma = c("es", "en")
)

# Tablas de gtsummary: tbl_summary() (con o sin by) y tbl_stack()
redactar(
  x,
  numero = NULL,
  contenido = NULL,
  unidad = NULL,
  niveles = 2,
  grupo = NULL,
  alfa = 0.05,
  idioma = c("es", "en")
)
```

### Argumentos

| Argumento   | Qué es                                                                                                               |
|-------------|----------------------------------------------------------------------------------------------------------------------|
| `x`         | El resultado de tu análisis: una prueba, un modelo o una tabla de gtsummary.                                         |
| `variables` | Nombres de las variables para el texto, por ejemplo `c("anemia", "sexo")`.                                           |
| `grupos`    | Nombres de los grupos que se comparan, por ejemplo `c("varones", "mujeres")`.                                        |
| `muestras`  | Lista con los datos de cada grupo, para redactar medianas y RIC. Por ejemplo `list(varones = hb_v, mujeres = hb_m)`. |
| `desenlace` | Nombre del desenlace del modelo, por ejemplo `"anemia"`.                                                             |
| `terminos`  | Variables del modelo que se redactan. Por defecto, todas.                                                            |
| `etiquetas` | Nombres de esas variables para el texto.                                                                             |
| `medida`    | Nombre de la medida. Por defecto, `"OR"` (logística) o `"RP"` (Poisson).                                             |
| `robusta`   | Si se usa varianza robusta. Por defecto, `TRUE` en Poisson.                                                          |
| `crudos`    | Si se redactan también las medidas crudas junto a las ajustadas.                                                     |
| `nivel`     | Nivel de confianza en porcentaje. Por defecto, 95.                                                                   |
| `numero`    | Número de la tabla, por ejemplo `1` → “La tabla 1 presenta…”.                                                        |
| `contenido` | Qué presenta la tabla, por ejemplo `"las características de los pacientes"`.                                         |
| `unidad`    | Unidad de análisis en plural, por ejemplo `"pacientes"`.                                                             |
| `niveles`   | Cuántas categorías se mencionan en las variables con tres o más. Por defecto, 2.                                     |
| `grupo`     | En tablas con `by`, cómo nombrar la variable de grupo, por ejemplo `"el sexo"`.                                      |
| `alfa`      | Nivel de significancia. Por defecto, 0,05.                                                                           |
| `idioma`    | `"es"` (por defecto) o `"en"`.                                                                                       |

En RStudio puedes ver la ayuda completa de cada caso con `?redactar`
(pruebas de hipótesis), `?redactar.aov`, `?redactar.TukeyHSD`,
`?redactar.glm` o `?redactar.tbl_summary`.

## Ejemplo

Haces tu prueba como siempre y `redactar()` escribe el resultado:

``` r
library(redactaR)

prueba <- chisq.test(x = matrix(data = c(30, 10, 15, 25), nrow = 2))
redactar(x = prueba, variables = c("anemia", "sexo"))
#> [1] "Se encontró una asociación estadísticamente significativa entre anemia y sexo (χ²(1) = 9,96; p = 0,002)."
```

Con la prueba exacta de Fisher en tablas de 2×2 también se incluye el OR
con su intervalo de confianza:

``` r
fisher <- fisher.test(x = matrix(data = c(12, 3, 5, 10), nrow = 2))
redactar(x = fisher, variables = c("anemia", "sexo"))
#> [1] "Se encontró una asociación estadísticamente significativa entre anemia y sexo (prueba exacta de Fisher; OR = 7,38; IC95%: 1,22 a 60,99; p = 0,025)."
```

Con la t de Student para dos grupos independientes se redactan las
medias, la diferencia y su intervalo de confianza:

``` r
t_hb <- t.test(x = c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4),
               y = c(10.8, 11.2, 10.5, 11.9, 10.9, 11.1))
redactar(x = t_hb,
         variables = "hemoglobina",
         grupos = c("varones", "mujeres"))
#> [1] "Se encontró una diferencia estadísticamente significativa en hemoglobina entre varones y mujeres (medias: 12,32 frente a 11,07; diferencia = 1,25; IC95%: 0,53 a 1,97; t(9,4) = 3,93; p = 0,003)."
```

La U de Mann-Whitney redacta la mediana y el RIC de cada grupo cuando le
pasas los datos en `muestras`:

``` r
hb_v <- c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4)
hb_m <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
redactar(x = wilcox.test(x = hb_v, y = hb_m),
         variables = "hemoglobina",
         muestras = list(varones = hb_v, mujeres = hb_m))
#> [1] "Se encontró una diferencia estadísticamente significativa en hemoglobina entre varones y mujeres (medianas: 12,25 [RIC: 11,95 a 12,70] frente a 11,00 [RIC: 10,83 a 11,17]; U = 35; p = 0,004)."
```

Para mediciones repetidas en los mismos pacientes (antes y después), usa
la t pareada o la prueba de Wilcoxon pareada:

``` r
antes   <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
despues <- c(11.8, 12.5, 11.1, 12.7, 11.4, 12.3)
redactar(x = t.test(x = antes, y = despues, paired = TRUE),
         variables = "hemoglobina",
         muestras = list(antes = antes, "después" = despues))
#> [1] "Se encontró una diferencia estadísticamente significativa en hemoglobina entre antes y después (medias: 11,05 frente a 11,97; diferencia media = -0,92; IC95%: -1,25 a -0,58; t(5) = -7,04; p < 0,001)."
```

Para tres o más grupos, el ANOVA de un factor redacta las medias de cada
grupo, F y el tamaño del efecto (η²); Kruskal-Wallis funciona igual que
Mann-Whitney:

``` r
datos_edad <- data.frame(
  hb   = c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1,
           12.1, 11.5, 13.2, 12.8, 11.9, 12.4,
           13.0, 13.6, 12.9, 14.1, 13.4, 13.8),
  edad = factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
)
redactar(x = aov(formula = hb ~ edad, data = datos_edad),
         variables = "hemoglobina")
#> [1] "Se encontró una diferencia estadísticamente significativa en hemoglobina entre adolescentes, adultos y adultos mayores (medias: 11,05, 12,32 y 13,47; F(2, 15) = 33,24; p < 0,001; η² = 0,82)."
```

Las correlaciones de Pearson, Spearman y Kendall incluyen el sentido y
la fuerza de la relación (umbrales de Cohen, 1988):

``` r
edad <- c(18, 22, 25, 30, 34, 38, 42, 47, 51, 55)
hb   <- c(11.2, 11.0, 11.8, 12.1, 11.9, 12.6, 12.4, 13.1, 12.9, 13.5)
redactar(x = cor.test(x = edad, y = hb),
         variables = c("edad", "hemoglobina"))
#> [1] "Se encontró una correlación positiva fuerte y estadísticamente significativa entre edad y hemoglobina (r = 0,96; IC95%: 0,82 a 0,99; p < 0,001)."
```

Con modelos de regresión logística (OR) y de Poisson (RP, con varianza
robusta por defecto), `redactar()` escribe una oración por variable. Con
`terminos` eliges cuáles redactar:

``` r
datos <- data.frame(
  anemia = c(1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0,
             0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  sexo   = factor(rep(c("mujer", "varon"), each = 20)),
  edad   = c(25, 42, 29, 45, 47, 17, 33, 45, 34, 31, 48, 30, 38, 34, 18,
             46, 23, 16, 26, 47, 45, 39, 37, 49, 37, 39, 33, 35, 25, 20,
             48, 46, 38, 42, 16, 31, 41, 22, 26, 23)
)
modelo <- glm(formula = anemia ~ sexo + edad, family = poisson, data = datos)
redactar(x = modelo, terminos = "edad")
#> [1] "Se encontró una asociación estadísticamente significativa entre edad y anemia (RP = 0,94; IC95%: 0,91 a 0,98; p = 0,006)."
```

Con `crudos = TRUE` se redactan juntas la medida cruda y la ajustada:

``` r
redactar(x = modelo, terminos = "edad", crudos = TRUE)
#> [1] "Se encontró una asociación estadísticamente significativa entre edad y anemia, tanto en el análisis crudo (RPc = 0,94; IC95%: 0,90 a 0,98; p = 0,007) como en el ajustado (RPa = 0,94; IC95%: 0,91 a 0,98; p = 0,006)."
```

Después de un ANOVA o de Kruskal-Wallis, también puedes redactar las
comparaciones post hoc con `TukeyHSD()`, `pairwise.wilcox.test()` o
`pairwise.t.test()`:

``` r
redactar(x = TukeyHSD(x = aov(formula = hb ~ edad, data = datos_edad)))
#> [1] "Las comparaciones post hoc de Tukey mostraron diferencias estadísticamente significativas entre adultos y adolescentes (diferencia = 1,27; IC95%: 0,50 a 2,04; p = 0,002), entre adultos mayores y adolescentes (diferencia = 2,42; IC95%: 1,65 a 3,19; p < 0,001) y entre adultos mayores y adultos (diferencia = 1,15; IC95%: 0,38 a 1,92; p = 0,004)."
```

## Tablas de gtsummary

Si tus tablas están hechas con gtsummary, `redactar()` escribe el
párrafo de la tabla completa, con las cifras tomadas de la propia tabla:

``` r
library(gtsummary)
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

También redacta tablas con `by` y `add_p()`: los valores de cada grupo,
la prueba que usó gtsummary y su valor p. Con `grupo` indicas cómo
nombrar la variable de grupo en el texto:

``` r
datos <- data.frame(
  grupo  = rep(c("Control", "Caso"), each = 10),
  anemia = c(rep("S\u00ed", 2), rep("No", 8), rep("S\u00ed", 7), rep("No", 3)),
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

Ojo: por defecto, `add_p()` compara las variables numéricas con U de
Mann-Whitney o Kruskal-Wallis. Si quieres t de Student o ANOVA, indícalo
en `add_p(test = ...)`; el texto siempre nombra la prueba que se usó.

## Exportar a Word

`exportar_word()` crea un documento de Word con textos y tablas (de
gtsummary, flextable o data frames) en el orden que indiques:

``` r
exportar_word(
  archivo = "resultados.docx",
  # Después de `archivo`, los elementos van sin nombre, en el orden en que
  # aparecerán en el Word:
  "Tabla 1. Características de los participantes",          # texto
  tabla,                                                    # tabla
  redactar(x = tabla, numero = 1, unidad = "pacientes")     # párrafo
)
```

## En inglés

Y en inglés:

``` r
redactar(x = prueba, variables = c("anemia", "sex"), idioma = "en")
#> [1] "A statistically significant association was found between anemia and sex (χ²(1) = 9.96, p = 0.002)."
```

## Funciones de formato

Las piezas que usa `redactar()` también están disponibles por separado:

``` r
formatear_p(p = c(0.0213, 0.00004))
#> [1] "p = 0,021" "p < 0,001"
formatear_ic(inferior = 1.234, superior = 2.456)
#> [1] "IC95%: 1,23 a 2,46"
```

## Qué incluye por ahora

| Prueba                                                       | Estado       |
|--------------------------------------------------------------|--------------|
| Chi cuadrado                                                 | Disponible   |
| Exacta de Fisher                                             | Disponible   |
| t de Student (dos grupos independientes)                     | Disponible   |
| t de Student pareada                                         | Disponible   |
| Wilcoxon pareada (rangos con signo)                          | Disponible   |
| U de Mann-Whitney                                            | Disponible   |
| ANOVA de un factor                                           | Disponible   |
| Kruskal-Wallis                                               | Disponible   |
| Post hoc: Tukey y comparaciones por pares (Wilcoxon, t)      | Disponible   |
| Post hoc de Dunn                                             | Próximamente |
| Párrafo de tablas descriptivas de gtsummary                  | Disponible   |
| Párrafo de tablas bivariadas de gtsummary (`by` + `add_p()`) | Disponible   |
| Párrafo de tablas de regresión de gtsummary                  | Próximamente |
| Exportar textos y tablas a Word                              | Disponible   |
| Correlación de Pearson, Spearman y Kendall                   | Disponible   |
| Regresión logística (OR) y de Poisson (RP)                   | Disponible   |
| OR/RP crudos y ajustados en una sola oración                 | Disponible   |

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
