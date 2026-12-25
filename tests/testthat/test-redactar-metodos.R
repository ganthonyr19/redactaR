skip_metodos <- function() {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
}

tablas_metodos <- function() {
  t1 <- gtsummary::tbl_summary(gestantes, include = -id)
  t2 <- suppressMessages(gtsummary::add_p(gtsummary::tbl_summary(
    gestantes, by = grupo, include = c(edad, zona, anemia)
  )))
  datos <- gestantes
  datos$an <- as.integer(datos$anemia != "No")
  crudo <- gtsummary::tbl_uvregression(
    datos, y = an, include = c(grupo, zona), method = glm,
    method.args = list(family = poisson), exponentiate = TRUE
  )
  ajustado <- gtsummary::tbl_regression(
    glm(an ~ grupo + zona, family = poisson, data = datos), exponentiate = TRUE
  )
  list(t1 = t1, t2 = t2, crudo = crudo,
       t5 = gtsummary::tbl_merge(list(crudo, ajustado)))
}

test_that("arma las secciones que corresponden a las tablas", {
  skip_metodos()
  t <- tablas_metodos()
  m <- redactar_metodos(t$t1, t$t2, t$t5, ide = "RStudio")
  expect_s3_class(m, "metodos_redactar")
  titulos <- vapply(m$secciones, function(s) if (is.null(s$titulo)) "" else s$titulo, character(1))
  expect_equal(titulos, c("", "An\u00e1lisis descriptivo", "An\u00e1lisis bivariado", "Modelo de regresi\u00f3n"))

  textos <- vapply(m$secciones, `[[`, character(1), "texto")
  expect_match(textos[1], "^Los datos se analizaron con R versi\u00f3n [0-9.]+ \\(R Core Team, [0-9]{4}\\), utilizando RStudio\\.")
  expect_match(textos[1], "[COMPLETAR: c\u00f3mo se trataron los datos perdidos", fixed = TRUE)
  expect_match(textos[2], "frecuencias absolutas y relativas, y las variables num\u00e9ricas mediante mediana y rango intercuart\u00edlico (Q1-Q3)", fixed = TRUE)
  expect_match(textos[2], "[COMPLETAR: m\u00e9todo", fixed = TRUE)
  expect_match(textos[3], "la prueba de chi cuadrado de Pearson", fixed = TRUE)
  expect_match(textos[3], "la prueba U de Mann-Whitney", fixed = TRUE)
  expect_match(textos[4], "mediante regresi\u00f3n de Poisson, en an\u00e1lisis crudo y ajustado", fixed = TRUE)
  expect_match(textos[4], "incluy\u00f3 grupo de estudio y zona de residencia", fixed = TRUE)
  expect_match(textos[4], "significancia de 0,05\\.$")
})

test_that("los argumentos reemplazan los espacios para completar", {
  skip_metodos()
  t <- tablas_metodos()
  m <- redactar_metodos(t$t1, t$t5, normalidad = "la prueba de Shapiro-Wilk",
                        seleccion = "criterio epidemiol\u00f3gico",
                        supuestos = "la multicolinealidad (VIF < 10)",
                        perdidos = "un an\u00e1lisis de casos completos")
  texto <- paste(as.character(m), collapse = " ")
  expect_false(grepl("COMPLETAR", texto))
  expect_match(texto, "evalu\u00f3 mediante la prueba de Shapiro-Wilk.", fixed = TRUE)
  expect_match(texto, "seleccionaron seg\u00fan criterio epidemiol\u00f3gico.", fixed = TRUE)
})

test_that("sin regresi\u00f3n ni add_p() no hay esas secciones", {
  skip_metodos()
  t <- tablas_metodos()
  solo_desc <- redactar_metodos(t$t1)
  expect_length(solo_desc$secciones, 2)
  expect_false(grepl("significancia", paste(as.character(solo_desc), collapse = " ")))

  bivariado <- redactar_metodos(t$t2)
  expect_match(bivariado$secciones[[3]]$texto, "significancia de 0,05\\.$")
})

test_that("detecta varianza robusta y an\u00e1lisis solo crudo", {
  skip_metodos()
  skip_if_not_installed("parameters")
  datos <- gestantes
  datos$an <- as.integer(datos$anemia != "No")
  robusta <- gtsummary::tbl_regression(
    glm(an ~ grupo, family = poisson, data = datos), exponentiate = TRUE,
    tidy_fun = function(x, ...) gtsummary::tidy_robust(x, vcov = "HC0", ...)
  )
  expect_match(redactar_metodos(robusta)$secciones[[2]]$texto,
               "regresi\u00f3n de Poisson con varianza robusta", fixed = TRUE)
  expect_match(redactar_metodos(tablas_metodos()$crudo)$secciones[[2]]$texto,
               "en an\u00e1lisis crudo.", fixed = TRUE)
})

test_that("valida las entradas y redacta en ingl\u00e9s", {
  skip_metodos()
  expect_error(redactar_metodos(), "al menos una tabla")
  expect_error(redactar_metodos(data.frame(a = 1)), "solo acepta tablas")
  m <- redactar_metodos(tablas_metodos()$t2, idioma = "en")
  expect_match(m$secciones[[3]]$texto, "Pearson's chi-square test", fixed = TRUE)
  expect_match(m$secciones[[2]]$texto, "[TO COMPLETE:", fixed = TRUE)
})

test_that("exportar_word() escribe los subt\u00edtulos y resalta lo que falta", {
  skip_metodos()
  skip_if_not_installed("xml2")
  archivo <- tempfile(fileext = ".docx")
  exportar_word(archivo, redactar_metodos(tablas_metodos()$t1))
  xml <- officer::docx_body_xml(officer::read_docx(archivo))
  resaltados <- xml2::xml_find_all(xml, "//w:r[w:rPr/w:shd[@w:fill='FFFF00']]")
  expect_match(paste(xml2::xml_text(resaltados), collapse = ""), "^\\[COMPLETAR")
  cursivas <- xml2::xml_text(xml2::xml_find_all(xml, "//w:r[w:rPr/w:i]"))
  expect_true("An\u00e1lisis descriptivo" %in% cursivas)
})

test_that("describe la regresi\u00f3n lineal", {
  skip_metodos()
  tabla <- gtsummary::tbl_regression(lm(hemoglobina ~ grupo + zona, data = gestantes))
  texto <- redactar_metodos(tabla)$secciones[[2]]$texto
  expect_match(texto, "Se estimaron coeficientes de regresi\u00f3n (\u03b2) mediante regresi\u00f3n lineal.", fixed = TRUE)
  expect_match(texto, "normalidad y homocedasticidad de los residuos", fixed = TRUE)
  expect_match(texto, "Se reportaron los coeficientes \u03b2 con sus intervalos", fixed = TRUE)
})

test_that("describe la regresi\u00f3n de Cox, con y sin varianza robusta", {
  skip_metodos()
  skip_if_not_installed("survival")
  d <- survival::lung
  d$muerte <- d$status - 1
  modelo <- survival::coxph(survival::Surv(time, muerte) ~ age + ph.ecog, data = d)
  texto <- redactar_metodos(gtsummary::tbl_regression(modelo, exponentiate = TRUE))$secciones[[2]]$texto
  expect_match(texto, "Se estimaron hazard ratios (HR) mediante regresi\u00f3n de riesgos proporcionales de Cox.", fixed = TRUE)
  expect_match(texto, "residuos de Schoenfeld", fixed = TRUE)
  robusto <- survival::coxph(survival::Surv(time, muerte) ~ age, data = d, robust = TRUE)
  expect_match(redactar_metodos(gtsummary::tbl_regression(robusto, exponentiate = TRUE))$secciones[[2]]$texto,
               "de Cox con varianza robusta", fixed = TRUE)
})
