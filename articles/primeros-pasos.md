# Primeros pasos

[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
es una sola función. Devuelve el párrafo como texto, que en la consola
se muestra sin comillas, listo para leer o copiar. Recibe en `x` el
resultado de tu análisis y, según qué objeto sea, acepta unos argumentos
u otros:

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
  unidades = NULL,
  alfa = 0.05,
  idioma = c("es", "en")
)

# Tablas de regresión de gtsummary: tbl_regression() y
# tbl_merge() de un análisis crudo (tbl_uvregression()) y uno ajustado
redactar(
  x,
  desenlace = NULL,
  numero = NULL,
  terminos = NULL,
  incluir = c("significativas", "todas"),
  medida = NULL,
  alfa = 0.05,
  idioma = c("es", "en")
)

# Tablas de regresión estratificadas: tbl_merge() de varias tbl_regression()
redactar(
  x,
  desenlace = NULL,
  numero = NULL,
  terminos = NULL,
  incluir = c("significativas", "todas"),
  medida = NULL,
  estrato = "estrato",
  ic = FALSE,
  alfa = 0.05,
  idioma = c("es", "en")
)
```

## Argumentos

| Argumento | Qué es |
|----|----|
| `x` | El resultado de tu análisis: una prueba, un modelo o una tabla de gtsummary. |
| `variables` | Nombres de las variables para el texto, por ejemplo `c("anemia", "sexo")`. |
| `grupos` | Nombres de los grupos que se comparan, por ejemplo `c("varones", "mujeres")`. |
| `muestras` | Lista con los datos de cada grupo, para redactar medianas y RIC. Por ejemplo `list(varones = hb_v, mujeres = hb_m)`. |
| `desenlace` | Nombre del desenlace del modelo, por ejemplo `"anemia"`. |
| `terminos` | Variables del modelo que se redactan. Por defecto, todas. |
| `etiquetas` | Nombres de esas variables para el texto. |
| `medida` | Nombre de la medida. Por defecto, `"OR"` (logística), `"RP"` (Poisson), `"HR"` (Cox) o `"β"` (lineal). En tablas con crudo y ajustado acepta dos nombres, por ejemplo `c("RPcr", "RPaj")`. |
| `robusta` | Si se usa varianza robusta. Por defecto, `TRUE` en Poisson. |
| `crudos` | Si se redactan también las medidas crudas junto a las ajustadas. |
| `nivel` | Nivel de confianza en porcentaje. Por defecto, 95. |
| `numero` | Número de la tabla, por ejemplo `1` → “La tabla 1 presenta…”. |
| `contenido` | Qué presenta la tabla, por ejemplo `"las características de los pacientes"`. |
| `unidad` | Unidad de análisis en plural, por ejemplo `"pacientes"`. |
| `niveles` | Cuántas categorías se mencionan en las variables con tres o más. Por defecto, 2. |
| `grupo` | En tablas con `by`, cómo nombrar la variable de grupo, por ejemplo `"el sexo"`. |
| `unidades` | Unidades de medida de las variables numéricas, por ejemplo `c(edad = "años", gasto = "S/ ")`. Si terminan en espacio, van antes del número. |
| `incluir` | En tablas de regresión: `"significativas"` (por defecto) redacta solo las variables con p menor que `alfa`; `"todas"`, todas. |
| `estrato` | En tablas estratificadas, según qué se estratificó, por ejemplo `"periodo"`. |
| `ic` | En tablas estratificadas, si `TRUE` escribe el intervalo de confianza de cada estrato. |
| `alfa` | Nivel de significancia. Por defecto, 0,05. |
| `idioma` | `"es"` (por defecto) o `"en"`. |

En RStudio puedes ver la ayuda completa de cada caso con
[`?redactar`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
(pruebas de hipótesis),
[`?redactar.aov`](https://ganthonyr19.github.io/redactaR/reference/redactar.aov.md),
[`?redactar.TukeyHSD`](https://ganthonyr19.github.io/redactaR/reference/redactar.TukeyHSD.md),
[`?redactar.glm`](https://ganthonyr19.github.io/redactaR/reference/redactar.glm.md)
o
[`?redactar.tbl_summary`](https://ganthonyr19.github.io/redactaR/reference/redactar.tbl_summary.md).

## Qué incluye por ahora

| Prueba | Estado |
|----|----|
| Chi cuadrado | Disponible |
| Exacta de Fisher | Disponible |
| t de Student (dos grupos independientes) | Disponible |
| t de Student pareada | Disponible |
| Wilcoxon pareada (rangos con signo) | Disponible |
| U de Mann-Whitney | Disponible |
| ANOVA de un factor | Disponible |
| Kruskal-Wallis | Disponible |
| Post hoc: Tukey y comparaciones por pares (Wilcoxon, t) | Disponible |
| Post hoc de Dunn | Próximamente |
| Párrafo de tablas descriptivas de gtsummary | Disponible |
| Párrafo de tablas bivariadas de gtsummary (`by` + [`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html)) | Disponible |
| Párrafo de tablas de regresión de gtsummary (un modelo, crudo y ajustado, estratificado) | Disponible |
| Apartado de análisis estadístico a partir de las tablas ([`redactar_metodos()`](https://ganthonyr19.github.io/redactaR/reference/redactar_metodos.md)) | Disponible |
| Tablas de regresión lineal (coeficientes β) | Disponible |
| Tablas de regresión de Cox (HR) | Disponible |
| Exportar textos, títulos y tablas a Word con formato de tesis | Disponible |
| Correlación de Pearson, Spearman y Kendall | Disponible |
| Regresión logística (OR) y de Poisson (RP) | Disponible |
| OR/RP crudos y ajustados en una sola oración | Disponible |
