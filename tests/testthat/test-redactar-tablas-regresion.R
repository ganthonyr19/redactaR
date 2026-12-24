robusta <- function(x, ...) gtsummary::tidy_robust(x, vcov = "HC0", ...)

datos_reg <- gestantes
datos_reg$anemia01 <- as.integer(datos_reg$anemia != "No")

test_that("redacta solo las variables significativas por defecto", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  skip_if_not_installed("parameters")
  # Las categor\u00edas con tildes solo se leen bien en sesiones UTF-8
  skip_if_not(l10n_info()$`UTF-8`)
  modelo <- glm(anemia01 ~ grupo + zona + nivel_educativo + edad_gestacional,
                family = poisson, data = datos_reg)
  tabla <- gtsummary::tbl_regression(modelo, exponentiate = TRUE,
                                     tidy_fun = robusta)
  texto <- redactar(tabla, desenlace = "anemia", numero = 4)

  expect_match(texto, "^La tabla 4 presenta el modelo de regresi\u00f3n de Poisson para anemia\\.")
  expect_match(texto, "En cuanto a grupo de estudio, frente a control, la categor\u00eda intervenci\u00f3n se asoci\u00f3 con menor prevalencia de anemia (RP = 0,52; IC95%: 0,39 a 0,69; p < 0,001)", fixed = TRUE)
  expect_match(texto, "Respecto a zona de residencia, frente a urbana, la categor\u00eda rural se asoci\u00f3 con mayor prevalencia de anemia", fixed = TRUE)
  expect_match(texto, "cada unidad adicional se asoci\u00f3 con mayor prevalencia de anemia (RP = 1,02; IC95%: 1,004 a 1,036; p = 0,014)", fixed = TRUE)
  expect_false(grepl("nivel educativo", texto))
})

test_that("las cifras coinciden con redactar() sobre el glm robusto", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  skip_if_not_installed("parameters")
  skip_if_not(l10n_info()$`UTF-8`)
  modelo <- glm(I(bajo_peso != "No") ~ anemia + zona + edad,
                family = poisson, data = datos_reg)
  tabla <- gtsummary::tbl_regression(modelo, exponentiate = TRUE,
                                     tidy_fun = robusta)
  texto <- redactar(tabla, desenlace = "bajo peso al nacer")
  expect_match(texto, "En cuanto a anemia, su presencia se asoci\u00f3 con mayor prevalencia de bajo peso al nacer (RP = 1,77; IC95%: 1,01 a 3,09; p = 0,047)", fixed = TRUE)
  expect_match(redactar(modelo, terminos = "anemia"), "RP = 1,77; IC95%: 1,01 a 3,09; p = 0,047", fixed = TRUE)
})

test_that("incluir, terminos y medida cambian lo redactado", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  modelo <- glm(anemia01 ~ grupo + nivel_educativo, family = poisson,
                data = datos_reg)
  tabla <- gtsummary::tbl_regression(modelo, exponentiate = TRUE)
  todas <- redactar(tabla, desenlace = "anemia", incluir = "todas")
  expect_match(todas, "la categor\u00eda secundaria no se asoci\u00f3 de forma estad\u00edsticamente significativa con anemia", fixed = TRUE)
  expect_match(todas, "y la categor\u00eda superior no se asoci\u00f3 de forma estad\u00edsticamente significativa (", fixed = TRUE)
  solo <- redactar(tabla, desenlace = "anemia", terminos = "nivel_educativo")
  expect_false(grepl("grupo de estudio", solo))
  expect_match(redactar(tabla, desenlace = "anemia", medida = "RPaj"), "RPaj = ", fixed = TRUE)
  expect_error(redactar(tabla, terminos = "otra"), "en la tabla: otra")
})

test_that("regresi\u00f3n log\u00edstica, sin significativas e ingl\u00e9s", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  logit <- glm(anemia01 ~ grupo, family = binomial, data = datos_reg)
  tabla <- gtsummary::tbl_regression(logit, exponentiate = TRUE)
  expect_match(redactar(tabla, desenlace = "anemia"), "menor probabilidad de anemia (OR = ", fixed = TRUE)
  expect_match(redactar(tabla, desenlace = "anemia", idioma = "en"), "lower odds of anemia (OR = ", fixed = TRUE)

  nula <- glm(anemia01 ~ edad, family = poisson, data = datos_reg)
  expect_match(redactar(gtsummary::tbl_regression(nula, exponentiate = TRUE), desenlace = "anemia"),
               "Ninguna de las variables del modelo", fixed = TRUE)
  expect_error(redactar(gtsummary::tbl_regression(nula)), "exponentiate = TRUE")
})
