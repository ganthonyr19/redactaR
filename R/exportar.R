#' Exportar textos y tablas a Word
#'
#' Crea un documento de Word (.docx) con los elementos que le pases, en el
#' mismo orden: los textos (por ejemplo, lo que devuelve [redactar()]) se
#' agregan como párrafos y las tablas como tablas de Word editables.
#'
#' Acepta como tablas: objetos de gtsummary (`tbl_summary()`,
#' `tbl_regression()`, etc.), objetos de flextable y data frames. Para las
#' tablas de gtsummary se necesita tener instalado ese paquete.
#'
#' @param archivo Ruta del archivo .docx que se va a crear, por ejemplo
#'   `"resultados.docx"`.
#' @param ... Elementos del documento, en orden: textos, tablas de gtsummary,
#'   tablas de flextable o data frames.
#' @param agregar Si `TRUE` y el archivo ya existe, agrega los elementos al
#'   final de ese documento en lugar de crear uno nuevo. Por defecto `FALSE`.
#' @param plantilla Ruta opcional de un .docx cuyo formato (estilos, márgenes)
#'   se usa como base del documento nuevo.
#' @param sobrescribir Si `TRUE`, reemplaza el archivo si ya existe. Por
#'   defecto `FALSE`, para no borrar un documento por error.
#'
#' @return La ruta del archivo, de forma invisible.
#' @export
#' @examples
#' archivo <- tempfile(fileext = ".docx")
#' prueba  <- chisq.test(matrix(c(30, 10, 15, 25), nrow = 2))
#' tabla   <- data.frame(Grupo = c("A", "B"), n = c(40, 40))
#'
#' exportar_word(
#'   archivo,
#'   "Tabla 1. Participantes por grupo",
#'   tabla,
#'   redactar(prueba, variables = c("anemia", "sexo"))
#' )
exportar_word <- function(archivo, ..., agregar = FALSE, plantilla = NULL,
                          sobrescribir = FALSE) {
  elementos <- list(...)
  if (length(elementos) == 0) {
    stop("No hay nada que exportar: agrega al menos un texto o una tabla.",
         call. = FALSE)
  }
  if (!grepl("\\.docx$", archivo, ignore.case = TRUE)) {
    stop("`archivo` debe terminar en .docx.", call. = FALSE)
  }

  existe <- file.exists(archivo)
  if (agregar && existe) {
    doc <- officer::read_docx(archivo)
  } else {
    if (existe && !sobrescribir) {
      stop("El archivo ", archivo, " ya existe. Usa `agregar = TRUE` para ",
           "a\u00f1adir al final o `sobrescribir = TRUE` para reemplazarlo.",
           call. = FALSE)
    }
    doc <- officer::read_docx(plantilla)
  }

  for (elemento in elementos) {
    doc <- agregar_elemento(doc, elemento)
  }

  print(doc, target = archivo)
  invisible(archivo)
}

#' Agregar un elemento (texto o tabla) al documento
#' @noRd
agregar_elemento <- function(doc, elemento) {
  if (is.character(elemento)) {
    for (parrafo in elemento) {
      doc <- officer::body_add_par(doc, parrafo)
    }
    return(doc)
  }

  if (inherits(elemento, "gtsummary")) {
    if (!requireNamespace("gtsummary", quietly = TRUE)) {
      stop("Para exportar tablas de gtsummary instala ese paquete: ",
           "install.packages(\"gtsummary\").", call. = FALSE)
    }
    elemento <- gtsummary::as_flex_table(elemento)
  } else if (is.data.frame(elemento)) {
    elemento <- flextable::autofit(flextable::flextable(elemento))
  }

  if (inherits(elemento, "flextable")) {
    doc <- flextable::body_add_flextable(doc, elemento)
    return(officer::body_add_par(doc, ""))
  }

  stop("exportar_word() no sabe exportar objetos de clase ",
       paste(class(elemento), collapse = "/"),
       ". Usa textos, tablas de gtsummary, flextable o data frames.",
       call. = FALSE)
}
