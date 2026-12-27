datos_tab <- data.frame(
  sexo    = c(rep("Hombre", 13), rep("Mujer", 7)),
  nivel   = c(rep("Primaria", 4), rep("Secundaria", 9), rep("Superior", 6), "Ninguno"),
  cronica = c(rep("S\u00ed", 15), rep("No", 5)),
  edad    = c(25, 31, 45, 52, 38, 61, 47, 33, 58, 40,
              29, 66, 51, 44, 37, 55, 48, 62, 35, NA)
)

test_that("formatear_n separa miles con espacio o coma", {
  expect_equal(formatear_n(c(277136, 950, NA)), c("277 136", "950", NA))
  expect_equal(formatear_n(277136, idioma = "en"), "277,136")
})

test_that("formatear_porcentaje marca valores muy peque\u00f1os", {
  expect_equal(formatear_porcentaje(c(0.681, 0.0002, 0)), c("68,1%", "<0,1%", "0,0%"))
})

test_that("minuscula_inicial respeta siglas", {
  expect_equal(minuscula_inicial(c("Sexo", "SIS", "Q1", "Edad (a\u00f1os)")),
               c("sexo", "SIS", "Q1", "edad (a\u00f1os)"))
})

test_that("redacta una tabla descriptiva completa", {
  skip_if_not_installed("gtsummary")
  tabla <- gtsummary::tbl_summary(
    datos_tab,
    label = list(sexo ~ "Sexo", nivel ~ "Nivel educativo",
                 cronica ~ "Enfermedad cr\u00f3nica", edad ~ "Edad"),
    statistic = list(gtsummary::all_continuous() ~ "{mean} ({sd})")
  )
  expect_equal(
    redactar(tabla, numero = 1, unidad = "pacientes"),
    paste(
      "Se analiz\u00f3 a un total de 20 pacientes.",
      "La tabla 1 presenta las caracter\u00edsticas de la muestra de estudio.",
      "En cuanto a sexo, predomin\u00f3 la categor\u00eda hombre (65,0%; n = 13).",
      "Respecto a nivel educativo, la categor\u00eda m\u00e1s frecuente fue secundaria (45,0%; n = 9), seguida de superior (30,0%; n = 6).",
      "La frecuencia de enfermedad cr\u00f3nica fue de 75,0% (n = 15).",
      "La media de edad fue de 45,1 (DE = 12,0).",
      "Se registraron datos perdidos en edad (n = 1)."
    ),
    ignore_attr = TRUE
  )
})

test_that("redacta medianas y en ingl\u00e9s", {
  skip_if_not_installed("gtsummary")
  tabla <- gtsummary::tbl_summary(datos_tab["edad"], label = edad ~ "Age")
  texto <- redactar(tabla, idioma = "en")
  expect_match(texto, "A total of 20 participants were analyzed.", fixed = TRUE)
  expect_match(texto, "The median age was 45.0 (Q1-Q3: 35.0-55.0).", fixed = TRUE)
})

test_that("redacta tablas apiladas con tbl_stack", {
  skip_if_not_installed("gtsummary")
  t1 <- gtsummary::tbl_summary(datos_tab["sexo"])
  t2 <- gtsummary::tbl_summary(datos_tab["cronica"])
  texto <- redactar(gtsummary::tbl_stack(list(t1, t2)))
  expect_match(texto, "predomin\u00f3 la categor\u00eda hombre", fixed = TRUE)
  expect_match(texto, "La frecuencia de cronica fue de 75,0%", fixed = TRUE)
})

test_that("alterna el inicio de las frases", {
  expect_match(oracion_categorica("a", c("x", "y"), c(3, 1), c(.75, .25), 2, "es", 1), "^En cuanto a")
  expect_match(oracion_categorica("a", c("x", "y"), c(3, 1), c(.75, .25), 2, "es", 2), "^Respecto a")
  expect_match(oracion_categorica("a", c("x", "y"), c(3, 1), c(.75, .25), 2, "es", 3), "^En relaci\u00f3n con")
  expect_match(oracion_categorica("a", c("x", "y"), c(3, 1), c(.75, .25), 2, "es", 4), "^En cuanto a")
})



test_that("escribe las unidades de medida antes o despu\u00e9s del n\u00famero", {
  skip_if_not_installed("gtsummary")
  tabla <- gtsummary::tbl_summary(gestantes, include = c(edad, hemoglobina))
  texto <- redactar(tabla, unidades = c(edad = "a\u00f1os", hemoglobina = "g/dL"))
  expect_match(texto, "La mediana de edad fue de 26,0 a\u00f1os (Q1-Q3: 22,0-30,0)", fixed = TRUE)
  expect_match(texto, "fue de 11,1 g/dL (Q1-Q3: 10,5-12,0)", fixed = TRUE)
  expect_equal(con_unidad("3,2", "S/ "), "S/ 3,2")
  expect_equal(con_unidad("3,2", NULL), "3,2")

  biv <- gtsummary::tbl_summary(gestantes, by = grupo, include = edad)
  expect_match(redactar(biv, unidades = c(edad = "a\u00f1os")),
               "25,5 a\u00f1os (Q1-Q3: 21,0-30,0) en control", fixed = TRUE)
})

test_that("el texto redondea como la tabla: 11,95 pasa a 12,0", {
  skip_if_not_installed("gtsummary")
  # El Q3 de hemoglobina es 11,95, guardado en binario como 11,9499999...:
  # la tabla de gtsummary lo redondea a 12,0 y el p\u00e1rrafo debe decir lo mismo.
  q3 <- stats::quantile(gestantes$hemoglobina, 0.75, type = 2, names = FALSE)
  expect_equal(formatC(q3, format = "f", digits = 1), "11.9")  # el error de antes
  expect_equal(gtsummary::style_number(q3, digits = 1), "12.0")
  tabla <- gtsummary::tbl_summary(gestantes, include = hemoglobina)
  expect_match(redactar(tabla), "(Q1-Q3: 10,5-12,0)", fixed = TRUE)
})
