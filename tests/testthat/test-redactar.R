prueba_sig   <- chisq.test(matrix(c(30, 10, 15, 25), nrow = 2))
prueba_nosig <- chisq.test(matrix(c(20, 20, 20, 20), nrow = 2))

test_that("redacta chi cuadrado significativo en espa\u00f1ol", {
  expect_equal(
    redactar(prueba_sig, variables = c("anemia", "sexo")),
    "Se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre anemia y sexo (\u03c7\u00b2(1) = 9,96; p = 0,002).",
    ignore_attr = TRUE
  )
})

test_that("redacta chi cuadrado no significativo sin nombres de variables", {
  expect_equal(
    redactar(prueba_nosig),
    "No se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre las variables (\u03c7\u00b2(1) = 0,00; p = 1,000).",
    ignore_attr = TRUE
  )
})

test_that("redacta chi cuadrado en ingl\u00e9s", {
  expect_equal(
    redactar(prueba_sig, variables = c("anemia", "sex"), idioma = "en"),
    "A statistically significant association was found between anemia and sex (\u03c7\u00b2(1) = 9.96, p = 0.002).",
    ignore_attr = TRUE
  )
})

test_that("rechaza pruebas y objetos no soportados", {
  expect_error(redactar(t.test(1:10)))
  expect_error(redactar(lm(mpg ~ wt, data = mtcars)))
  expect_error(redactar(prueba_sig, variables = "anemia"))
})

fisher_2x2 <- fisher.test(matrix(c(12, 3, 5, 10), nrow = 2))
fisher_rxc <- fisher.test(matrix(c(5, 3, 2, 4, 6, 1), nrow = 2))

# El IC de fisher.test() puede variar levemente entre versiones de R, por
# eso el IC esperado se calcula con formatear_ic() en lugar de escribirlo.
test_that("redacta Fisher 2x2 con OR e IC en espa\u00f1ol", {
  ic <- formatear_ic(fisher_2x2$conf.int[1], fisher_2x2$conf.int[2])
  expect_equal(
    redactar(fisher_2x2, variables = c("anemia", "sexo")),
    paste0("Se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre anemia y sexo (prueba exacta de Fisher; OR = 7,38; ", ic, "; p = 0,025)."),
    ignore_attr = TRUE
  )
})

test_that("redacta Fisher 2x2 en ingl\u00e9s", {
  ic <- formatear_ic(fisher_2x2$conf.int[1], fisher_2x2$conf.int[2], idioma = "en")
  expect_equal(
    redactar(fisher_2x2, variables = c("anemia", "sex"), idioma = "en"),
    paste0("A statistically significant association was found between anemia and sex (Fisher's exact test, OR = 7.38, ", ic, ", p = 0.025)."),
    ignore_attr = TRUE
  )
})

test_that("redacta Fisher en tablas mayores sin OR", {
  expect_equal(
    redactar(fisher_rxc),
    "No se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre las variables (prueba exacta de Fisher; p = 0,207).",
    ignore_attr = TRUE
  )
})


hb_varones <- c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4)
hb_mujeres <- c(10.8, 11.2, 10.5, 11.9, 10.9, 11.1)
t_welch   <- t.test(hb_varones, hb_mujeres)
t_student <- t.test(hb_varones, hb_mujeres, var.equal = TRUE)

test_that("redacta la t de Welch en espa\u00f1ol", {
  expect_equal(
    redactar(t_welch, variables = "hemoglobina", grupos = c("varones", "mujeres")),
    "Se encontr\u00f3 una diferencia estad\u00edsticamente significativa en hemoglobina entre varones y mujeres (medias: 12,32 frente a 11,07; diferencia = 1,25; IC95%: 0,53 a 1,97; t(9,4) = 3,93; p = 0,003).",
    ignore_attr = TRUE
  )
})

test_that("redacta la t de Welch en ingl\u00e9s", {
  expect_equal(
    redactar(t_welch, variables = "hemoglobin", grupos = c("men", "women"), idioma = "en"),
    "A statistically significant difference was found in hemoglobin between men and women (means: 12.32 vs. 11.07, difference = 1.25, 95% CI: 0.53 to 1.97, t(9.4) = 3.93, p = 0.003).",
    ignore_attr = TRUE
  )
})

test_that("la t de Student cl\u00e1sica usa grados de libertad enteros", {
  expect_match(
    redactar(t_student, variables = "hemoglobina", grupos = c("varones", "mujeres")),
    "t(10) = 3,93", fixed = TRUE
  )
})

test_that("toma los nombres de los grupos desde la f\u00f3rmula", {
  datos <- data.frame(hb = c(hb_varones, hb_mujeres),
                      sexo = rep(c("varones", "mujeres"), each = 6))
  expect_match(
    redactar(t.test(hb ~ sexo, data = datos), variables = "hemoglobina"),
    "entre mujeres y varones", fixed = TRUE
  )
})

test_that("rechaza la t de una muestra y nombres mal dados", {
  expect_error(redactar(t.test(hb_varones, mu = 12)))
  expect_error(redactar(t_welch, variables = c("hemoglobina", "sexo")))
})


hb_v <- c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4)
hb_m <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
mw   <- wilcox.test(hb_v, hb_m)

test_that("redacta Mann-Whitney con medianas y RIC en espa\u00f1ol", {
  expect_equal(
    redactar(mw, variables = "hemoglobina",
             muestras = list(varones = hb_v, mujeres = hb_m)),
    "Se encontr\u00f3 una diferencia estad\u00edsticamente significativa en hemoglobina entre varones y mujeres (medianas: 12,25 [RIC: 11,95 a 12,70] frente a 11,00 [RIC: 10,83 a 11,17]; U = 35; p = 0,004).",
    ignore_attr = TRUE
  )
})

test_that("redacta Mann-Whitney en ingl\u00e9s", {
  expect_equal(
    redactar(mw, variables = "hemoglobin", grupos = c("men", "women"),
             muestras = list(hb_v, hb_m), idioma = "en"),
    "A statistically significant difference was found in hemoglobin between men and women (medians: 12.25 [IQR: 11.95 to 12.70] vs. 11.00 [IQR: 10.83 to 11.17], U = 35, p = 0.004).",
    ignore_attr = TRUE
  )
})

test_that("sin muestras redacta solo U y p", {
  expect_equal(
    redactar(mw),
    "Se encontr\u00f3 una diferencia estad\u00edsticamente significativa entre el grupo 1 y el grupo 2 (U = 35; p = 0,004).",
    ignore_attr = TRUE
  )
})

test_that("Mann-Whitney valida sus entradas", {
  expect_error(redactar(mw, muestras = list(hb_v)))
  expect_error(redactar(suppressWarnings(wilcox.test(hb_v, mu = 12))))
})


antes   <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
despues <- c(11.8, 12.5, 11.1, 12.7, 11.4, 12.3)
t_par   <- t.test(antes, despues, paired = TRUE)
w_par   <- wilcox.test(antes, despues, paired = TRUE)

test_that("redacta la t pareada con medias", {
  expect_equal(
    redactar(t_par, variables = "hemoglobina",
             grupos = c("antes", "despu\u00e9s"),
             muestras = list(antes, despues)),
    "Se encontr\u00f3 una diferencia estad\u00edsticamente significativa en hemoglobina entre antes y despu\u00e9s (medias: 11,05 frente a 11,97; diferencia media = -0,92; IC95%: -1,25 a -0,58; t(5) = -7,04; p < 0,001).",
    ignore_attr = TRUE
  )
})

test_that("redacta la t pareada en ingl\u00e9s y sin muestras", {
  expect_equal(
    redactar(t_par, variables = "hemoglobin", grupos = c("before", "after"),
             idioma = "en"),
    "A statistically significant difference was found in hemoglobin between before and after (mean difference = -0.92, 95% CI: -1.25 to -0.58, t(5) = -7.04, p < 0.001).",
    ignore_attr = TRUE
  )
})

test_that("redacta Wilcoxon pareada con medianas", {
  expect_equal(
    redactar(w_par, variables = "hemoglobina",
             grupos = c("antes", "despu\u00e9s"),
             muestras = list(antes, despues)),
    "Se encontr\u00f3 una diferencia estad\u00edsticamente significativa en hemoglobina entre antes y despu\u00e9s (medianas: 11,00 [RIC: 10,83 a 11,17] frente a 12,05 [RIC: 11,50 a 12,45]; V = 0; p = 0,031).",
    ignore_attr = TRUE
  )
})

test_that("sin nombres usa primera y segunda medici\u00f3n", {
  expect_match(redactar(w_par),
               "entre la primera medici\u00f3n y la segunda medici\u00f3n",
               fixed = TRUE)
})

test_that("redactar() devuelve un texto que se muestra como p\u00e1rrafo", {
  texto <- redactar(fisher_2x2, variables = c("anemia", "sexo"))
  expect_s3_class(texto, "texto_redactar")
  expect_true(is.character(texto))
  expect_false(inherits(as.character(texto), "texto_redactar"))
  salida <- capture.output(print(texto))
  expect_false(any(grepl("^\\[1\\]|^\"", salida)))
  expect_match(paste(salida, collapse = " "), "prueba exacta de Fisher", fixed = TRUE)
})
