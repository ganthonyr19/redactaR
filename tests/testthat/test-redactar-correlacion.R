edad <- c(18, 22, 25, 30, 34, 38, 42, 47, 51, 55)
hb   <- c(11.2, 11.0, 11.8, 12.1, 11.9, 12.6, 12.4, 13.1, 12.9, 13.5)
pas  <- c(118, 125, 110, 121, 115, 130, 112, 124, 119, 117)

test_that("redacta Pearson con sentido, fuerza e IC", {
  expect_equal(
    redactar(cor.test(edad, hb), variables = c("edad", "hemoglobina")),
    "Se encontr\u00f3 una correlaci\u00f3n positiva fuerte y estad\u00edsticamente significativa entre edad y hemoglobina (r = 0,96; IC95%: 0,82 a 0,99; p < 0,001).",
    ignore_attr = TRUE
  )
})

test_that("redacta Pearson en ingl\u00e9s", {
  expect_equal(
    redactar(cor.test(edad, hb), variables = c("age", "hemoglobin"), idioma = "en"),
    "A statistically significant strong positive correlation was found between age and hemoglobin (r = 0.96, 95% CI: 0.82 to 0.99, p < 0.001).",
    ignore_attr = TRUE
  )
})

test_that("redacta Spearman y Kendall sin IC", {
  expect_equal(
    redactar(cor.test(edad, hb, method = "spearman"),
             variables = c("edad", "hemoglobina")),
    "Se encontr\u00f3 una correlaci\u00f3n positiva fuerte y estad\u00edsticamente significativa entre edad y hemoglobina (\u03c1 = 0,95; p < 0,001).",
    ignore_attr = TRUE
  )
  expect_match(
    redactar(cor.test(edad, hb, method = "kendall")),
    "\u03c4 = 0,82", fixed = TRUE
  )
})

test_that("una correlaci\u00f3n no significativa no describe la fuerza", {
  expect_equal(
    redactar(cor.test(edad, pas), variables = c("edad", "PAS")),
    "No se encontr\u00f3 una correlaci\u00f3n estad\u00edsticamente significativa entre edad y PAS (r = 0,04; IC95%: -0,61 a 0,65; p = 0,919).",
    ignore_attr = TRUE
  )
})

test_that("detecta correlaciones negativas", {
  expect_match(redactar(cor.test(edad, rev(hb))), "negativa fuerte", fixed = TRUE)
})

test_that("la fuerza sigue los umbrales de Cohen", {
  expect_equal(fuerza_correlacion(0.05, "es"), "positiva despreciable")
  expect_equal(fuerza_correlacion(-0.25, "es"), "negativa d\u00e9bil")
  expect_equal(fuerza_correlacion(0.30, "es"), "positiva moderada")
  expect_equal(fuerza_correlacion(0.50, "en"), "strong positive")
})
