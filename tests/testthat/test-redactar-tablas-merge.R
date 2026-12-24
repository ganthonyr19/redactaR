datos_merge <- gestantes
datos_merge$an <- as.integer(datos_merge$anemia != "No")

tabla_crudo_ajustado <- function() {
  robusta <- function(x, ...) gtsummary::tidy_robust(x, vcov = "HC0", ...)
  crudo <- gtsummary::tbl_uvregression(
    datos_merge, y = an,
    include = c(grupo, zona, nivel_educativo, edad_gestacional, edad),
    method = glm, method.args = list(family = poisson),
    exponentiate = TRUE, tidy_fun = robusta
  )
  ajustado <- gtsummary::tbl_regression(
    glm(an ~ grupo + zona + nivel_educativo + edad_gestacional + edad,
        family = poisson, data = datos_merge),
    exponentiate = TRUE, tidy_fun = robusta
  )
  gtsummary::tbl_merge(list(crudo, ajustado))
}

test_that("redacta las medidas crudas y ajustadas de las variables principales", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  skip_if_not_installed("parameters")
  skip_if_not(l10n_info()$`UTF-8`)
  texto <- redactar(tabla_crudo_ajustado(), desenlace = "anemia", numero = 5,
                    medida = c("RPcr", "RPaj"))

  expect_match(texto, "^La tabla 5 presenta los modelos de regresi\u00f3n de Poisson crudo y ajustado para anemia\\.")
  expect_match(texto, "entre grupo de estudio (intervenci\u00f3n frente a control) y anemia, tanto en el an\u00e1lisis crudo (RPcr = 0,52; IC95%: 0,39 a 0,68; p < 0,001) como en el ajustado (RPaj = 0,52; IC95%: 0,39 a 0,69; p < 0,001)", fixed = TRUE)
  expect_match(texto, "entre edad gestacional y anemia en el an\u00e1lisis crudo (RPcr = 1,02; IC95%: 0,998 a 1,033; p = 0,078), pero s\u00ed en el ajustado (RPaj = 1,02; IC95%: 1,004 a 1,036; p = 0,014)", fixed = TRUE)
  expect_false(grepl("nivel educativo", texto))
  expect_false(grepl("entre edad y", texto))
})

test_that("incluir = 'todas' y una sola medida", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  skip_if_not_installed("parameters")
  texto <- redactar(tabla_crudo_ajustado(), desenlace = "anemia", incluir = "todas")
  expect_match(texto, "ni en el an\u00e1lisis crudo (RPc = ", fixed = TRUE)
  expect_match(texto, "entre edad y anemia", fixed = TRUE)
})

test_that("rechaza otras combinaciones de tbl_merge()", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  m <- glm(an ~ grupo, family = poisson, data = datos_merge)
  t1 <- gtsummary::tbl_regression(m, exponentiate = TRUE)
  expect_error(redactar(gtsummary::tbl_merge(list(t1, t1))), "Por ahora")
})

test_that("la medida cruda y ajustada acepta uno o dos nombres", {
  est <- list(estimado = 1.5, inferior = 1.2, superior = 1.9, p = 0.001)
  expect_match(oracion_cruda_ajustada("x", "y", "OR", est, est, 95, 0.05, "es"),
               "(ORc = 1,50", fixed = TRUE)
  expect_match(oracion_cruda_ajustada("x", "y", c("ORcr", "ORaj"), est, est, 95, 0.05, "es"),
               "(ORaj = 1,50", fixed = TRUE)
})
