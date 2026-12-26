hb_ado <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
hb_adu <- c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4)
hb_may <- c(13.0, 13.6, 12.9, 14.1, 13.4, 13.8)
datos_edad <- data.frame(
  hb   = c(hb_ado, hb_adu, hb_may),
  edad = factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
)
anova_edad <- aov(hb ~ edad, data = datos_edad)
kw_edad    <- kruskal.test(list(hb_ado, hb_adu, hb_may))

test_that("redacta ANOVA de un factor con medias y eta cuadrado", {
  expect_equal(
    redactar(anova_edad, variables = "hemoglobina"),
    "Se encontr\u00f3 una diferencia estad\u00edsticamente significativa en hemoglobina entre adolescentes, adultos y adultos mayores (medias: 11,05, 12,32 y 13,47; F(2, 15) = 33,24; p < 0,001; \u03b7\u00b2 = 0,82).",
    ignore_attr = TRUE
  )
})

test_that("redacta ANOVA en ingl\u00e9s", {
  expect_equal(
    redactar(anova_edad, variables = "hemoglobin",
             grupos = c("adolescents", "adults", "older adults"), idioma = "en"),
    "A statistically significant difference was found in hemoglobin between adolescents, adults, and older adults (means: 11.05, 12.32, and 13.47, F(2, 15) = 33.24, p < 0.001, \u03b7\u00b2 = 0.82).",
    ignore_attr = TRUE
  )
})

test_that("ANOVA rechaza m\u00e1s de un factor y grupos mal dados", {
  datos_edad$sexo <- factor(rep(c("F", "M"), 9))
  expect_error(redactar(aov(hb ~ edad + sexo, data = datos_edad)))
  expect_error(redactar(anova_edad, grupos = c("a", "b")))
})

test_that("redacta Kruskal-Wallis con medianas y RIC", {
  expect_equal(
    redactar(kw_edad, variables = "hemoglobina",
             grupos = c("adolescentes", "adultos", "adultos mayores"),
             muestras = list(hb_ado, hb_adu, hb_may)),
    "Se encontr\u00f3 una diferencia estad\u00edsticamente significativa en hemoglobina entre adolescentes, adultos y adultos mayores (medianas: 11,00 [RIC: 10,83 a 11,17], 12,25 [RIC: 11,95 a 12,70] y 13,50 [RIC: 13,10 a 13,75]; H(2) = 13,93; p < 0,001).",
    ignore_attr = TRUE
  )
})

test_that("Kruskal-Wallis sin nombres usa grupos numerados", {
  expect_equal(
    redactar(kw_edad),
    "Se encontr\u00f3 una diferencia estad\u00edsticamente significativa entre el grupo 1, el grupo 2 y el grupo 3 (H(2) = 13,93; p < 0,001).",
    ignore_attr = TRUE
  )
})

test_that("Kruskal-Wallis valida el n\u00famero de muestras", {
  expect_error(redactar(kw_edad, muestras = list(hb_ado, hb_adu)))
})
