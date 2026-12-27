# Changelog

## redactaR 0.1.0

Primera versión en CRAN.

### Pruebas de hipótesis

- [`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
  convierte en párrafos de resultados, en español o en inglés
  (`idioma = "en"`): chi cuadrado, prueba exacta de Fisher, t de Student
  (independiente y pareada), U de Mann-Whitney, Wilcoxon pareada, ANOVA,
  Kruskal-Wallis, correlaciones de Pearson, Spearman y Kendall, y
  pruebas post hoc (Tukey,
  [`pairwise.t.test()`](https://rdrr.io/r/stats/pairwise.t.test.html) y
  [`pairwise.wilcox.test()`](https://rdrr.io/r/stats/pairwise.wilcox.test.html)).

### Regresión

- [`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
  redacta modelos [`glm()`](https://rdrr.io/r/stats/glm.html) de
  regresión logística (OR) y de Poisson con varianza robusta (RP), con
  medidas crudas y ajustadas (`crudos = TRUE`).

### Tablas de gtsummary

- [`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
  escribe el párrafo completo de tablas descriptivas
  ([`tbl_summary()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_summary.html)),
  bivariadas (`tbl_summary(by =)` con
  [`add_p()`](https://www.danieldsjoberg.com/gtsummary/reference/add_p.html))
  y apiladas
  ([`tbl_stack()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_stack.html)).
- También redacta tablas de regresión
  ([`tbl_regression()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_regression.html))
  logística, de Poisson, lineal y de Cox; tablas con análisis crudo y
  ajustado y tablas estratificadas
  ([`tbl_merge()`](https://www.danieldsjoberg.com/gtsummary/reference/tbl_merge.html)).
  Por defecto solo redacta las variables significativas.
- Las cifras se toman de la propia tabla, para que el texto siempre
  coincida con ella.
- Con `unidades` se escriben las unidades de medida junto a la media o
  la mediana (“26,0 años”, “S/ 3,2”).

### Métodos

- [`redactar_metodos()`](https://ganthonyr19.github.io/redactaR/reference/redactar_metodos.md)
  escribe el apartado de análisis estadístico a partir de las mismas
  tablas de los resultados y marca con `[COMPLETAR: ...]` lo que no se
  puede deducir de ellas.

### Exportar a Word

- [`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md)
  crea un documento de Word con párrafos, títulos
  ([`titulo()`](https://ganthonyr19.github.io/redactaR/reference/titulo.md)),
  subtítulos de resultados
  ([`subtitulo()`](https://ganthonyr19.github.io/redactaR/reference/subtitulo.md)),
  tablas y el apartado de métodos, con formato de tesis por defecto
  ([`formato_word()`](https://ganthonyr19.github.io/redactaR/reference/formato_word.md)).

### Otros

- Los números que terminan en 5 se redondean alejándose de cero (11,95 a
  12,0), igual que gtsummary, para que el párrafo coincida con la tabla.
- El documento de Word queda marcado en español, para que Word no
  subraye el texto como error ortográfico; `formato_word(idioma = "en")`
  lo marca en inglés.
- El texto de
  [`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
  se muestra en la consola como párrafo, sin comillas.
- Funciones de formato:
  [`formatear_p()`](https://ganthonyr19.github.io/redactaR/reference/formatear_p.md),
  [`formatear_ic()`](https://ganthonyr19.github.io/redactaR/reference/formatear_ic.md)
  y
  [`formatear_n()`](https://ganthonyr19.github.io/redactaR/reference/formatear_n.md).
- Datos de ejemplo simulados: `gestantes`.
