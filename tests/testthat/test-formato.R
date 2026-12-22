test_that("formatear_p usa coma decimal en espa\u00f1ol", {
  expect_equal(formatear_p(0.0213), "p = 0,021")
})

test_that("formatear_p usa punto decimal en ingl\u00e9s", {
  expect_equal(formatear_p(0.0213, idioma = "en"), "p = 0.021")
})

test_that("valores muy peque\u00f1os se escriben como p < 0,001", {
  expect_equal(formatear_p(0.00004), "p < 0,001")
  expect_equal(formatear_p(0.00004, digitos = 4), "p < 0,0001")
})

test_that("los NA se mantienen como NA", {
  expect_equal(formatear_p(c(0.05, NA)), c("p = 0,050", NA))
})

test_that("entradas inv\u00e1lidas dan error", {
  expect_error(formatear_p("hola"))
  expect_error(formatear_p(1.5))
  expect_error(formatear_p(-0.1))
})
