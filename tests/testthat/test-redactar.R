prueba_sig   <- chisq.test(matrix(c(30, 10, 15, 25), nrow = 2))
prueba_nosig <- chisq.test(matrix(c(20, 20, 20, 20), nrow = 2))

test_that("redacta chi cuadrado significativo en espa\u00f1ol", {
  expect_equal(
    redactar(prueba_sig, variables = c("anemia", "sexo")),
    "Se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre anemia y sexo (\u03c7\u00b2(1) = 9,96; p = 0,002)."
  )
})

test_that("redacta chi cuadrado no significativo sin nombres de variables", {
  expect_equal(
    redactar(prueba_nosig),
    "No se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre las variables (\u03c7\u00b2(1) = 0,00; p = 1,000)."
  )
})

test_that("redacta chi cuadrado en ingl\u00e9s", {
  expect_equal(
    redactar(prueba_sig, variables = c("anemia", "sex"), idioma = "en"),
    "A statistically significant association was found between anemia and sex (\u03c7\u00b2(1) = 9.96, p = 0.002)."
  )
})

test_that("rechaza pruebas y objetos no soportados", {
  expect_error(redactar(t.test(1:10)))
  expect_error(redactar(lm(mpg ~ wt, data = mtcars)))
  expect_error(redactar(prueba_sig, variables = "anemia"))
})

fisher_2x2 <- fisher.test(matrix(c(12, 3, 5, 10), nrow = 2))
fisher_rxc <- fisher.test(matrix(c(5, 3, 2, 4, 6, 1), nrow = 2))

test_that("redacta Fisher 2x2 con OR e IC en espa\u00f1ol", {
  expect_equal(
    redactar(fisher_2x2, variables = c("anemia", "sexo")),
    "Se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre anemia y sexo (prueba exacta de Fisher; OR = 7,38; IC 95 %: 1,22 a 60,99; p = 0,025)."
  )
})

test_that("redacta Fisher 2x2 en ingl\u00e9s", {
  expect_equal(
    redactar(fisher_2x2, variables = c("anemia", "sex"), idioma = "en"),
    "A statistically significant association was found between anemia and sex (Fisher's exact test, OR = 7.38, 95% CI: 1.22 to 60.99, p = 0.025)."
  )
})

test_that("redacta Fisher en tablas mayores sin OR", {
  expect_equal(
    redactar(fisher_rxc),
    "No se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre las variables (prueba exacta de Fisher; p = 0,207)."
  )
})


