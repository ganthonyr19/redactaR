hb_ph   <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1,
             12.1, 11.5, 13.2, 12.8, 11.9, 12.4,
             13.0, 13.6, 12.9, 14.1, 13.4, 13.8)
edad_ph <- factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
tukey   <- TukeyHSD(aov(hb_ph ~ edad_ph))

test_that("redacta Tukey con diferencias, IC y p", {
  expect_equal(
    redactar(tukey),
    "Las comparaciones post hoc de Tukey mostraron diferencias estad\u00edsticamente significativas entre adultos y adolescentes (diferencia = 1,27; IC95%: 0,50 a 2,04; p = 0,002), entre adultos mayores y adolescentes (diferencia = 2,42; IC95%: 1,65 a 3,19; p < 0,001) y entre adultos mayores y adultos (diferencia = 1,15; IC95%: 0,38 a 1,92; p = 0,004).",
    ignore_attr = TRUE
  )
})

test_that("Tukey separa pares significativos y no significativos", {
  grupo <- factor(rep(c("A", "B", "C", "D"), each = 5))
  y     <- c(1:5, 3:7, 10:14, 2:6) + 0.1 * (1:20)
  texto <- redactar(TukeyHSD(aov(y ~ grupo)))
  expect_match(texto, "mostraron diferencias estad\u00edsticamente significativas entre C y A", fixed = TRUE)
  expect_match(texto, "No se encontraron diferencias estad\u00edsticamente significativas entre B y A", fixed = TRUE)
})

test_that("separa nombres de grupos que tienen guiones", {
  pares <- separar_pares(c("b-2-a-1", "c-a-1", "c-b-2"))
  expect_equal(pares[, 1], c("b-2", "c", "c"))
  expect_equal(pares[, 2], c("a-1", "a-1", "b-2"))
})

test_that("redacta comparaciones por pares con Mann-Whitney y Holm", {
  expect_equal(
    redactar(suppressWarnings(pairwise.wilcox.test(hb_ph, edad_ph))),
    "Las comparaciones por pares con la U de Mann-Whitney (correcci\u00f3n de Holm) mostraron diferencias estad\u00edsticamente significativas entre adultos y adolescentes (p = 0,009), entre adultos mayores y adolescentes (p = 0,006) y entre adultos mayores y adultos (p = 0,009).",
    ignore_attr = TRUE
  )
})

test_that("redacta t por pares con Bonferroni en ingl\u00e9s", {
  expect_match(
    redactar(pairwise.t.test(hb_ph, edad_ph, p.adjust.method = "bonferroni"),
             idioma = "en"),
    "Pairwise t tests (Bonferroni correction) showed", fixed = TRUE
  )
})
