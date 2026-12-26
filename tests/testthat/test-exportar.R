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

test_that("los t\u00edtulos se centran y los p\u00e1rrafos se justifican", {
  archivo <- tempfile(fileext = ".docx")
  exportar_word(archivo, "Un p\u00e1rrafo.", titulo("Tabla 1. Grupos"), tabla_exp)
  xml <- officer::docx_body_xml(officer::read_docx(archivo))
  parrafos <- xml2::xml_find_all(xml, "//w:body/w:p")
  textos   <- xml2::xml_text(parrafos)
  alinear  <- function(i) {
    xml2::xml_attr(xml2::xml_find_first(parrafos[[i]], ".//w:jc"), "val")
  }
  expect_equal(alinear(which(textos == "Un p\u00e1rrafo.")), "both")
  expect_equal(alinear(which(textos == "Tabla 1. Grupos")), "center")
  fuentes <- xml2::xml_attr(xml2::xml_find_all(xml, "//w:rFonts"), "ascii")
  expect_true(all(fuentes[!is.na(fuentes)] == "Arial"))
})

test_that("une las notas al pie en una sola l\u00ednea", {
  ft <- flextable::flextable(tabla_exp)
  ft <- flextable::add_footer_lines(ft, flextable::as_paragraph(
    flextable::as_sup("1"), "n (%)"))
  ft <- flextable::add_footer_lines(ft, flextable::as_paragraph(
    flextable::as_sup("2"), "Prueba exacta de Fisher"))
  ft <- notas_en_una_linea(ft)
  expect_equal(flextable::nrow_part(ft, "footer"), 1)
  trozos <- flextable::information_data_chunk(ft)
  trozos <- trozos[trozos$.part == "footer" & trozos$.col_id == "Grupo", ]
  expect_equal(paste(trozos$txt, collapse = ""), "1n (%); 2Prueba exacta de Fisher")
  expect_equal(trozos$vertical.align[trozos$txt == "2"], "superscript")
})

test_that("formato = NULL deja el estilo normal de Word", {
  archivo <- tempfile(fileext = ".docx")
  exportar_word(archivo, "Texto", tabla_exp, formato = NULL)
  expect_true("Texto" %in% leer_docx(archivo)$text)
})

test_that("formato_word() valida y cambia los valores", {
  f <- formato_word(fuente = "Times New Roman", interlineado = 2)
  expect_s3_class(f, "formato_word")
  expect_equal(f$fuente, "Times New Roman")
  expect_equal(f$tamano_tabla, 9)
  expect_error(formato_word(alineacion = "otra"))
  expect_error(titulo(c("a", "b")))
  expect_error(exportar_word(tempfile(fileext = ".docx"), "x", formato = list()))
})

idioma_docx <- function(archivo) {
  carpeta <- tempfile()
  utils::unzip(archivo, files = "word/styles.xml", exdir = carpeta)
  xml <- paste(readLines(file.path(carpeta, "word", "styles.xml"),
                         warn = FALSE), collapse = "")
  unique(regmatches(xml, gregexpr("(?<=<w:lang w:val=\")[^\"]+", xml,
                                  perl = TRUE))[[1]])
}

test_that("el documento queda en el idioma de formato_word()", {
  archivo <- tempfile(fileext = ".docx")
  exportar_word(archivo, "Texto", tabla_exp)
  expect_equal(idioma_docx(archivo), "es-ES")

  exportar_word(archivo, "Text", formato = formato_word(idioma = "en"),
                sobrescribir = TRUE)
  expect_equal(idioma_docx(archivo), "en-US")

  exportar_word(archivo, "Texto", formato = formato_word(idioma = "es-PE"),
                sobrescribir = TRUE)
  expect_equal(idioma_docx(archivo), "es-PE")
})

test_that("formato = NULL no cambia el idioma de la plantilla", {
  archivo <- tempfile(fileext = ".docx")
  exportar_word(archivo, "Texto", formato = NULL)
  expect_equal(idioma_docx(archivo), "en-US")
})

test_that("formato_word() valida el idioma", {
  expect_equal(formato_word()$idioma, "es-ES")
  expect_equal(formato_word(idioma = "es-MX")$idioma, "es-MX")
  expect_error(formato_word(idioma = "espa\u00f1ol"), "idioma")
  expect_error(formato_word(idioma = c("es", "en")), "idioma")
})

test_that("valida sus entradas", {
  expect_error(exportar_word(tempfile(fileext = ".docx")))
  expect_error(exportar_word(tempfile(fileext = ".pdf"), "texto"))
  expect_error(exportar_word(tempfile(fileext = ".docx"), list(1, 2)))
})

test_that("los subt\u00edtulos salen en cursiva y alineados a la izquierda", {
  skip_if_not_installed("xml2")
  archivo <- tempfile(fileext = ".docx")
  exportar_word(archivo, subtitulo("Anemia por grupo"), "Un p\u00e1rrafo.")
  xml <- officer::docx_body_xml(officer::read_docx(archivo))
  cursivas <- xml2::xml_text(xml2::xml_find_all(xml, "//w:r[w:rPr/w:i]"))
  expect_true("Anemia por grupo" %in% cursivas)
  expect_error(subtitulo(c("a", "b")), "un solo texto")
})
