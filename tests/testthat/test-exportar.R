leer_docx <- function(archivo) {
  officer::docx_summary(officer::read_docx(archivo))
}

prueba_exp <- chisq.test(matrix(c(30, 10, 15, 25), nrow = 2))
tabla_exp  <- data.frame(Grupo = c("A", "B"), n = c(40, 40))

test_that("exporta textos y tablas en orden", {
  archivo <- tempfile(fileext = ".docx")
  exportar_word(archivo, "Tabla 1. Participantes", tabla_exp,
                redactar(prueba_exp, variables = c("anemia", "sexo")))

  contenido <- leer_docx(archivo)
  parrafos  <- contenido$text[contenido$content_type == "paragraph" &
                                contenido$text != ""]
  expect_equal(parrafos[1], "Tabla 1. Participantes")
  expect_match(parrafos[2], "entre anemia y sexo", fixed = TRUE)
  expect_true(any(contenido$content_type == "table cell"))
  expect_true(any(contenido$text == "Grupo"))
})

test_that("no sobrescribe un archivo existente por defecto", {
  archivo <- tempfile(fileext = ".docx")
  exportar_word(archivo, "Primero")
  expect_error(exportar_word(archivo, "Segundo"))
  exportar_word(archivo, "Segundo", sobrescribir = TRUE)
  expect_false(any(leer_docx(archivo)$text == "Primero"))
})

test_that("agrega al final de un documento existente", {
  archivo <- tempfile(fileext = ".docx")
  exportar_word(archivo, "Primero")
  exportar_word(archivo, "Segundo", agregar = TRUE)
  textos <- leer_docx(archivo)$text
  expect_true(all(c("Primero", "Segundo") %in% textos))
  expect_lt(which(textos == "Primero"), which(textos == "Segundo"))
})

test_that("exporta tablas de gtsummary", {
  skip_if_not_installed("gtsummary")
  archivo <- tempfile(fileext = ".docx")
  datos   <- data.frame(edad = c(20, 30, 40, 50), sexo = c("F", "M", "F", "M"))
  exportar_word(archivo, gtsummary::tbl_summary(datos, by = sexo))
  expect_true(any(leer_docx(archivo)$content_type == "table cell"))
})

test_that("valida sus entradas", {
  expect_error(exportar_word(tempfile(fileext = ".docx")))
  expect_error(exportar_word(tempfile(fileext = ".pdf"), "texto"))
  expect_error(exportar_word(tempfile(fileext = ".docx"), list(1, 2)))
})
