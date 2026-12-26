# redactaR (development version)

Primera versión en CRAN.

## Pruebas de hipótesis

* `redactar()` convierte en párrafos de resultados, en español o en inglés
  (`idioma = "en"`): chi cuadrado, prueba exacta de Fisher, t de Student
  (independiente y pareada), U de Mann-Whitney, Wilcoxon pareada, ANOVA,
  Kruskal-Wallis, correlaciones de Pearson, Spearman y Kendall, y pruebas
  post hoc (Tukey, `pairwise.t.test()` y `pairwise.wilcox.test()`).

## Regresión

* `redactar()` redacta modelos `glm()` de regresión logística (OR) y de
  Poisson con varianza robusta (RP), con medidas crudas y ajustadas
  (`crudos = TRUE`).

## Tablas de gtsummary

* `redactar()` escribe el párrafo completo de tablas descriptivas
  (`tbl_summary()`), bivariadas (`tbl_summary(by =)` con `add_p()`) y
  apiladas (`tbl_stack()`).
* También redacta tablas de regresión (`tbl_regression()`) logística, de
  Poisson, lineal y de Cox; tablas con análisis crudo y ajustado y tablas
  estratificadas (`tbl_merge()`). Por defecto solo redacta las variables
  significativas.
* Las cifras se toman de la propia tabla, para que el texto siempre coincida
  con ella.

## Métodos

* `redactar_metodos()` escribe el apartado de análisis estadístico a partir de
  las mismas tablas de los resultados y marca con `[COMPLETAR: ...]` lo que
  no se puede deducir de ellas.

## Exportar a Word

* `exportar_word()` crea un documento de Word con párrafos, títulos
  (`titulo()`), tablas y el apartado de métodos, con formato de tesis por
  defecto (`formato_word()`).

## Otros

* Funciones de formato: `formatear_p()`, `formatear_ic()` y `formatear_n()`.
* Datos de ejemplo simulados: `gestantes`.
