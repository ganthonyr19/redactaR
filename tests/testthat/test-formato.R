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


test_that("formatear_ic en espa\u00f1ol usa coma decimal y 'a'", {
  expect_equal(formatear_ic(1.234, 2.456), "IC95%: 1,23 a 2,46")
})

test_that("formatear_ic en ingl\u00e9s usa punto decimal y 'to'", {
  expect_equal(formatear_ic(1.234, 2.456, idioma = "en"), "95% CI: 1.23 to 2.46")
})

test_that("formatear_ic respeta el nivel y los negativos", {
  expect_equal(formatear_ic(-0.5, 1.2, nivel = 90), "IC90%: -0,50 a 1,20")
})

test_that("formatear_ic devuelve NA si falta un l\u00edmite", {
  expect_equal(formatear_ic(c(1, NA), c(2, 3)), c("IC95%: 1,00 a 2,00", NA))
})

test_that("formatear_ic valida sus entradas", {
  expect_error(formatear_ic("a", 2))
  expect_error(formatear_ic(1:2, 3))
  expect_error(formatear_ic(3, 1))
})

test_that("redondea la mitad alej\u00e1ndose de cero, como gtsummary", {
  expect_equal(formatear_numero(11.95, 1), "12,0")
  expect_equal(formatear_numero(0.15, 1), "0,2")
  expect_equal(formatear_numero(2.675, 2), "2,68")
  expect_equal(formatear_numero(-1.25, 1), "-1,3")
  expect_equal(formatear_numero(11.175, 2, idioma = "en"), "11.18")
  expect_equal(formatear_numero(c(1.04, NA), 1), c("1,0", NA))
  expect_equal(formatear_p(0.0495), "p = 0,050")
  expect_equal(formatear_ic(0.995, 1.125), "IC95%: 1,00 a 1,13")
})
