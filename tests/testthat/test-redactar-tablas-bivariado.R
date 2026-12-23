datos_biv <- data.frame(
  grupo   = rep(c("Control", "Caso"), each = 10),
  sexo    = c(rep("Hombre", 7), rep("Mujer", 3), rep("Hombre", 4), rep("Mujer", 6)),
  anemia  = c(rep("S\u00ed", 2), rep("No", 8), rep("S\u00ed", 7), rep("No", 3)),
  nivel   = c(rep("Primaria", 5), rep("Secundaria", 3), rep("Superior", 2),
              rep("Primaria", 2), rep("Secundaria", 6), rep("Superior", 2)),
  hb      = c(13.1, 12.8, 13.5, 12.9, 13.3, 12.7, 13.0, 13.6, 12.5, 13.2,
              11.2, 10.8, 11.5, 11.9, 10.5, 11.1, 12.0, 11.4, 10.9, 11.6)
)

test_that("redacta una tabla con by y add_p", {
  skip_if_not_installed("gtsummary")
  tabla <- gtsummary::tbl_summary(
    datos_biv, by = grupo,
    label = list(sexo ~ "Sexo", anemia ~ "Anemia", nivel ~ "Nivel educativo",
                 hb ~ "Hemoglobina"),
    statistic = list(gtsummary::all_continuous() ~ "{mean} ({sd})")
  )
  tabla <- suppressMessages(gtsummary::add_p(tabla))
  texto <- redactar(tabla, numero = 2, grupo = "el grupo de estudio")

  expect_match(texto, "^La tabla 2 presenta la distribuci\u00f3n de las variables seg\u00fan el grupo de estudio\\.")
  expect_match(texto, "En cuanto a sexo, la categor\u00eda hombre represent\u00f3 40,0% (n = 4) en caso y 70,0% (n = 7) en control", fixed = TRUE)
  expect_match(texto, "La frecuencia de anemia fue de 70,0% (n = 7) en caso y 20,0% (n = 2) en control", fixed = TRUE)
  expect_match(texto, "Respecto a nivel educativo, la categor\u00eda m\u00e1s frecuente fue secundaria en caso (60,0%) y primaria en control (50,0%)", fixed = TRUE)
  expect_match(texto, "La media de hemoglobina fue de 11,3 (DE = 0,5) en caso y 13,1 (DE = 0,4) en control", fixed = TRUE)
  expect_match(texto, "con diferencias estad\u00edsticamente significativas seg\u00fan el grupo de estudio (U de Mann-Whitney, p < 0,001)", fixed = TRUE)
})

test_that("sin add_p no menciona pruebas", {
  skip_if_not_installed("gtsummary")
  tabla <- gtsummary::tbl_summary(datos_biv[c("grupo", "anemia")], by = grupo)
  texto <- redactar(tabla)
  expect_false(grepl("p =|p <", texto))
  expect_match(texto, "en control\\.$")
})

test_that("las tablas con by se redactan en ingl\u00e9s", {
  skip_if_not_installed("gtsummary")
  tabla <- suppressMessages(gtsummary::add_p(
    gtsummary::tbl_summary(datos_biv[c("grupo", "anemia")], by = grupo)
  ))
  expect_match(redactar(tabla, grupo = "study group", idioma = "en"),
               "differences by study group", fixed = TRUE)
})

test_that("nombra las pruebas en espa\u00f1ol e ingl\u00e9s", {
  expect_equal(nombre_prueba("kruskal.test", "es"), "Kruskal-Wallis")
  expect_equal(nombre_prueba("chisq.test.no.correct", "es"), "chi cuadrado")
  expect_equal(nombre_prueba("wilcox.test", "en"), "Mann-Whitney U test")
  expect_equal(nombre_prueba("otra.prueba", "es"), "otra.prueba")
})
