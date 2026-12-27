# redactaR 0.1.0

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
* Con `unidades` se escriben las unidades de medida junto a la media o la
  mediana ("26,0 años", "S/ 3,2").

## Métodos

* `redactar_metodos()` escribe el apartado de análisis estadístico a partir de
  las mismas tablas de los resultados y marca con `[COMPLETAR: ...]` lo que
  no se puede deducir de ellas.

## Exportar a Word

* `exportar_word()` crea un documento de Word con párrafos, títulos
  (`titulo()`), subtítulos de resultados (`subtitulo()`), tablas y el apartado de métodos, con formato de tesis por
  defecto (`formato_word()`).

## Otros

* Los números que terminan en 5 se redondean alejándose de cero (11,95 a 12,0),
  igual que gtsummary, para que el párrafo coincida con la tabla.
* El documento de Word queda marcado en español, para que Word no subraye el
  texto como error ortográfico; `formato_word(idioma = "en")` lo marca en
  inglés.
* El texto de `redactar()` se muestra en la consola como párrafo, sin
  comillas.
* Funciones de formato: `formatear_p()`, `formatear_ic()` y `formatear_n()`.
* Datos de ejemplo simulados: `gestantes`.
