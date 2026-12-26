datos_reg <- data.frame(
  anemia = c(1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0,
             0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  sexo   = factor(rep(c("mujer", "varon"), each = 20)),
  edad   = c(25, 42, 29, 45, 47, 17, 33, 45, 34, 31, 48, 30, 38, 34, 18,
             46, 23, 16, 26, 47, 45, 39, 37, 49, 37, 39, 33, 35, 25, 20,
             48, 46, 38, 42, 16, 31, 41, 22, 26, 23)
)
logistica <- glm(anemia ~ sexo + edad, family = binomial, data = datos_reg)
poisson_m <- glm(anemia ~ sexo + edad, family = poisson, data = datos_reg)

test_that("redacta la regresi\u00f3n log\u00edstica con OR", {
  expect_equal(
    redactar(logistica),
    paste(
      "No se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre sexo (varon frente a mujer) y anemia (OR = 0,60; IC95%: 0,13 a 2,84; p = 0,523).",
      "Se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre edad y anemia (OR = 0,92; IC95%: 0,849 a 0,997; p = 0,043)."
    ),
    ignore_attr = TRUE
  )
})

test_that("usa 3 decimales si un l\u00edmite del IC se redondear\u00eda a 1", {
  expect_match(redactar(logistica, terminos = "edad"),
               "IC95%: 0,849 a 0,997", fixed = TRUE)
})

test_that("redacta Poisson con RP y varianza robusta por defecto", {
  expect_equal(
    redactar(poisson_m, terminos = "edad"),
    "Se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre edad y anemia (RP = 0,94; IC95%: 0,91 a 0,98; p = 0,006).",
    ignore_attr = TRUE
  )
})

test_that("la varianza robusta cambia el resultado frente a la cl\u00e1sica", {
  expect_match(redactar(poisson_m, terminos = "edad", robusta = FALSE),
               "p = 0,076", fixed = TRUE)
})

test_that("respeta etiquetas, medida e idioma", {
  expect_equal(
    redactar(poisson_m, terminos = "edad", etiquetas = c(edad = "age"),
             desenlace = "anemia", medida = "PR", idioma = "en"),
    "A statistically significant association was found between age and anemia (PR = 0.94, 95% CI: 0.91 to 0.98, p = 0.006).",
    ignore_attr = TRUE
  )
})

test_that("rechaza familias, interacciones y variables no soportadas", {
  expect_error(redactar(glm(edad ~ sexo, data = datos_reg)))
  expect_error(redactar(glm(anemia ~ sexo * edad, family = binomial, data = datos_reg)))
  expect_error(redactar(logistica, terminos = "peso"))
})

test_that("redacta medidas crudas y ajustadas", {
  expect_equal(
    redactar(poisson_m, terminos = "edad", crudos = TRUE),
    "Se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre edad y anemia, tanto en el an\u00e1lisis crudo (RPc = 0,94; IC95%: 0,90 a 0,98; p = 0,007) como en el ajustado (RPa = 0,94; IC95%: 0,91 a 0,98; p = 0,006).",
    ignore_attr = TRUE
  )
})

test_that("crudos y ajustados no significativos usan ni... ni...", {
  expect_match(
    redactar(poisson_m, terminos = "sexo", crudos = TRUE),
    "ni en el an\u00e1lisis crudo (RPc = 0,67", fixed = TRUE
  )
})

test_that("crudos en ingl\u00e9s", {
  expect_match(
    redactar(logistica, terminos = "edad", crudos = TRUE, idioma = "en"),
    "in both the crude (ORc = 0.92", fixed = TRUE
  )
})

test_that("crudos exige un modelo con m\u00e1s de una variable", {
  expect_error(redactar(glm(anemia ~ edad, family = poisson, data = datos_reg),
                        crudos = TRUE))
})

test_that("redacta crudos con variables transformadas", {
  expect_match(
    redactar(glm(anemia ~ sexo + log(edad), family = poisson, data = datos_reg),
             terminos = "log(edad)", crudos = TRUE),
    "entre log(edad) y anemia", fixed = TRUE
  )
})
