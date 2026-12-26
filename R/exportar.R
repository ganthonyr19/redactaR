#' Exportar textos y tablas a Word
#'
#' Crea un documento de Word (.docx) con los elementos que le pases, en el
#' mismo orden: los textos (por ejemplo, lo que devuelve [redactar()]) se
#' agregan como párrafos, los títulos creados con [titulo()] se centran
#' encima de la tabla que les sigue y las tablas se agregan como tablas de
#' Word editables.
#'
#' Acepta como tablas: objetos de gtsummary (`tbl_summary()`,
#' `tbl_regression()`, etc.), objetos de flextable y data frames. Para las
#' tablas de gtsummary se necesita tener instalado ese paquete.
#'
#' Por defecto, el documento usa el formato de [formato_word()]: párrafos en
#' Arial 11 con interlineado 1,5 y justificados, y tablas en Arial 9 con
#' notas al pie en Arial 8 en una sola línea.
#'
#' @param archivo Ruta del archivo .docx que se va a crear, por ejemplo
#'   `"resultados.docx"`.
#' @param ... Elementos del documento, en orden: textos, títulos creados con
#'   [titulo()], subtítulos creados con [subtitulo()], el apartado de
#'   métodos creado con [redactar_metodos()],
#'   tablas de gtsummary, tablas de flextable o data frames. Los espacios
#'   marcados como `[COMPLETAR: ...]` se resaltan en amarillo.
#' @param formato Formato del documento, creado con [formato_word()]. Con
#'   `NULL`, los textos usan el estilo normal de Word y las tablas se
#'   exportan sin cambios.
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
#' prueba  <- chisq.test(x = matrix(data = c(30, 10, 15, 25), nrow = 2))
#' tabla   <- data.frame(Grupo = c("A", "B"), n = c(40, 40))
#'
#' exportar_word(
#'   archivo = archivo,
#'   redactar(x = prueba, variables = c("anemia", "sexo")),  # parrafo
#'   titulo(texto = "Tabla 1. Participantes por grupo"),     # titulo
#'   tabla                                                    # tabla
#' )
#'
#' \donttest{
#' # Con otro formato
#' exportar_word(
#'   archivo = archivo,
#'   titulo(texto = "Tabla 1. Participantes por grupo"),
#'   tabla,
#'   formato = formato_word(fuente = "Times New Roman", tamano_texto = 12),
#'   sobrescribir = TRUE
#' )
#' }
exportar_word <- function(archivo, ..., formato = formato_word(),
                          agregar = FALSE, plantilla = NULL,
                          sobrescribir = FALSE) {
  elementos <- list(...)
  if (length(elementos) == 0) {
    stop("No hay nada que exportar: agrega al menos un texto o una tabla.",
         call. = FALSE)
  }
  if (!grepl("\\.docx$", archivo, ignore.case = TRUE)) {
    stop("`archivo` debe terminar en .docx.", call. = FALSE)
  }
  if (!is.null(formato) && !inherits(formato, "formato_word")) {
    stop("`formato` debe crearse con formato_word() o ser NULL.",
         call. = FALSE)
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

  if (!is.null(formato) && !is.null(formato$idioma)) {
    fijar_idioma(doc, formato$idioma)
  }

  for (elemento in elementos) {
    doc <- agregar_elemento(doc, elemento, formato)
  }

  print(doc, target = archivo)
  invisible(archivo)
}

#' Título de una tabla para exportar_word()
#'
#' Marca un texto como título de tabla. En [exportar_word()], el título se
#' escribe centrado, sin negrita y unido a la tabla que le sigue (no se
#' separan entre páginas).
#'
#' @param texto Texto del título, por ejemplo
#'   `"Tabla 1. Características de los participantes"`.
#'
#' @return El texto, marcado como título.
#' @export
#' @examples
#' titulo(texto = "Tabla 1. Edad de los participantes")
titulo <- function(texto) {
  if (!is.character(texto) || length(texto) != 1) {
    stop("`texto` debe ser un solo texto.", call. = FALSE)
  }
  structure(texto, class = c("titulo_word", "character"))
}

#' Subtítulo de resultados para exportar_word()
#'
#' Marca un texto como subtítulo de una sección de resultados, por ejemplo
#' "Análisis descriptivo de las características de la muestra". En
#' [exportar_word()] se escribe en cursiva, alineado a la izquierda y unido
#' al párrafo que le sigue.
#'
#' @param texto Texto del subtítulo.
#'
#' @return El texto, marcado como subtítulo.
#' @export
#' @examples
#' subtitulo(texto = "Anemia y bajo peso al nacer por grupo de estudio")
subtitulo <- function(texto) {
  if (!is.character(texto) || length(texto) != 1) {
    stop("`texto` debe ser un solo texto.", call. = FALSE)
  }
  structure(texto, class = c("subtitulo_word", "character"))
}

#' @export
print.subtitulo_word <- function(x, ...) {
  cat("Subt\u00edtulo:", unclass(x), "\n")
  invisible(x)
}

#' @export
print.titulo_word <- function(x, ...) {
  cat("T\u00edtulo:", unclass(x), "\n")
  invisible(x)
}

#' Formato del documento de Word
#'
#' Define el formato que [exportar_word()] aplica a los párrafos, los títulos
#' y las tablas. Los valores por defecto siguen el formato habitual de las
#' tesis: Arial 11, interlineado 1,5 y texto justificado.
#'
#' @param fuente Fuente de todo el documento. Por defecto, `"Arial"`.
#' @param tamano_texto Tamaño de los párrafos y títulos, en puntos. Por
#'   defecto, 11.
#' @param interlineado Interlineado de los párrafos. Por defecto, 1,5.
#' @param alineacion Alineación de los párrafos: `"justificado"` (por
#'   defecto), `"izquierda"`, `"centro"` o `"derecha"`.
#' @param tamano_tabla Tamaño del contenido de las tablas, en puntos. Por
#'   defecto, 9.
#' @param tamano_notas Tamaño de las notas al pie de las tablas, en puntos.
#'   Por defecto, 8.
#' @param alto_fila Alto mínimo de las filas de las tablas, en centímetros.
#'   Si el contenido de una celda necesita más de una línea, la fila crece.
#'   Por defecto, 0,5.
#' @param notas_una_linea Si `TRUE` (por defecto), las notas al pie de las
#'   tablas se escriben en una sola línea, separadas por punto y coma.
#' @param idioma Idioma de corrección del documento, el que Word usa para
#'   revisar la ortografía: `"es"` (por defecto, español de España, `"es-ES"`),
#'   `"en"` (inglés de Estados Unidos, `"en-US"`) o un código exacto como
#'   `"es-PE"` o `"es-MX"`. Sin él, Word revisaría el texto en inglés y
#'   subrayaría en rojo las palabras en español.
#'
#' @return Un objeto de clase `formato_word` para el argumento `formato` de
#'   [exportar_word()].
#' @export
#' @examples
#' formato_word()
#' formato_word(fuente = "Times New Roman", tamano_texto = 12, interlineado = 2)
formato_word <- function(fuente = "Arial", tamano_texto = 11, interlineado = 1.5,
                         alineacion = c("justificado", "izquierda", "centro",
                                        "derecha"),
                         tamano_tabla = 9, tamano_notas = 8, alto_fila = 0.5,
                         notas_una_linea = TRUE, idioma = "es") {
  alineacion <- match.arg(alineacion)
  structure(
    list(fuente = fuente, tamano_texto = tamano_texto,
         interlineado = interlineado, alineacion = alineacion,
         tamano_tabla = tamano_tabla, tamano_notas = tamano_notas,
         alto_fila = alto_fila, notas_una_linea = notas_una_linea,
         idioma = codigo_idioma(idioma)),
    class = "formato_word"
  )
}

#' @export
print.formato_word <- function(x, ...) {
  cat("Formato de Word\n")
  cat("  P\u00e1rrafos:", x$fuente, x$tamano_texto, "| interlineado",
      x$interlineado, "|", x$alineacion, "\n")
  cat("  Tablas:", x$fuente, x$tamano_tabla, "| notas", x$tamano_notas,
      "| alto de fila", x$alto_fila, "cm\n")
  cat("  Notas en una l\u00ednea:", if (x$notas_una_linea) "s\u00ed" else "no", "\n")
  cat("  Idioma de correcci\u00f3n:", x$idioma, "\n")
  invisible(x)
}

#' Código de idioma para Word ("es" -> "es-ES", "en" -> "en-US")
#' @noRd
codigo_idioma <- function(idioma) {
  if (!is.character(idioma) || length(idioma) != 1 ||
      !grepl("^[a-z]{2}(-[A-Za-z0-9]{2,4})?$", idioma)) {
    stop("`idioma` debe ser \"es\", \"en\" o un c\u00f3digo como \"es-PE\".",
         call. = FALSE)
  }
  switch(idioma, es = "es-ES", en = "en-US", idioma)
}

#' Marcar el idioma de corrección del documento
#'
#' La plantilla por defecto de officer declara el documento en inglés, y Word
#' subraya en rojo el texto en español. Se cambia el idioma en los estilos
#' (word/styles.xml) antes de guardar.
#' @noRd
fijar_idioma <- function(doc, idioma) {
  ruta <- file.path(doc$package_dir, "word", "styles.xml")
  if (!file.exists(ruta)) {
    return(invisible(doc))
  }
  xml <- paste(readLines(ruta, warn = FALSE, encoding = "UTF-8"),
               collapse = "\n")
  if (grepl("<w:lang ", xml, fixed = TRUE)) {
    xml <- gsub("(<w:lang [^>]*?w:val=\")[^\"]*(\")",
                paste0("\\1", idioma, "\\2"), xml, perl = TRUE)
  } else {
    xml <- sub("(<w:rPrDefault>\\s*<w:rPr>)",
               paste0("\\1<w:lang w:val=\"", idioma, "\"/>"), xml, perl = TRUE)
  }
  con <- file(ruta, open = "wb")
  on.exit(close(con))
  writeBin(charToRaw(enc2utf8(xml)), con)
  invisible(doc)
}

#' Agregar un elemento (texto, título o tabla) al documento
#' @noRd
agregar_elemento <- function(doc, elemento, formato = NULL) {
  if (inherits(elemento, "titulo_word")) {
    return(agregar_parrafo(doc, unclass(elemento), formato, titulo = TRUE))
  }

  if (inherits(elemento, "subtitulo_word")) {
    return(agregar_parrafo(doc, unclass(elemento), formato, subtitulo = TRUE))
  }

  if (inherits(elemento, "metodos_redactar")) {
    for (seccion in elemento$secciones) {
      if (!is.null(seccion$titulo)) {
        doc <- agregar_parrafo(doc, seccion$titulo, formato, subtitulo = TRUE)
      }
      doc <- agregar_parrafo(doc, seccion$texto, formato)
    }
    return(doc)
  }

  if (is.character(elemento)) {
    for (parrafo in elemento) {
      doc <- agregar_parrafo(doc, parrafo, formato)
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
    if (!is.null(formato)) {
      elemento <- formatear_tabla(elemento, formato)
    }
    doc <- flextable::body_add_flextable(doc, elemento)
    return(officer::body_add_par(doc, ""))
  }

  stop("exportar_word() no sabe exportar objetos de clase ",
       paste(class(elemento), collapse = "/"),
       ". Usa textos, t\u00edtulos, redactar_metodos(), tablas de gtsummary, ",
       "flextable o data frames.",
       call. = FALSE)
}

#' Agregar un párrafo o un título con el formato elegido
#' @noRd
agregar_parrafo <- function(doc, texto, formato, titulo = FALSE,
                            subtitulo = FALSE) {
  if (is.null(formato)) {
    return(officer::body_add_par(doc, texto))
  }
  alineaciones <- c(justificado = "justify", izquierda = "left",
                    centro = "center", derecha = "right")
  letra <- officer::fp_text_lite(font.family = formato$fuente,
                                 font.size = formato$tamano_texto,
                                 bold = FALSE, italic = subtitulo)
  if (titulo) {
    parrafo <- officer::fp_par(text.align = "center", line_spacing = 1,
                               padding.top = 0, padding.bottom = 0,
                               keep_with_next = TRUE)
  } else if (subtitulo) {
    parrafo <- officer::fp_par(text.align = "left",
                               line_spacing = formato$interlineado,
                               padding.top = 0, padding.bottom = 0,
                               keep_with_next = TRUE)
  } else {
    parrafo <- officer::fp_par(text.align = alineaciones[[formato$alineacion]],
                               line_spacing = formato$interlineado,
                               padding.top = 0,
                               padding.bottom = formato$tamano_texto)
  }
  officer::body_add_fpar(doc, do.call(officer::fpar,
                                      c(trozos_resaltados(texto, letra),
                                        list(fp_p = parrafo))))
}

#' Partir un texto en trozos y resaltar en amarillo los `[COMPLETAR: ...]`
#' @noRd
trozos_resaltados <- function(texto, letra) {
  patron <- "\\[(COMPLETAR|TO COMPLETE):[^]]*\\]"
  marcas <- gregexpr(patron, texto)[[1]]
  if (marcas[1] == -1) {
    return(list(officer::ftext(texto, letra)))
  }
  resaltado <- stats::update(letra, color = "black", shading.color = "yellow")
  inicios <- as.integer(marcas)
  finales <- inicios + attr(marcas, "match.length") - 1
  trozos <- list()
  pos <- 1
  for (k in seq_along(inicios)) {
    if (inicios[k] > pos) {
      trozos <- c(trozos, list(officer::ftext(substr(texto, pos, inicios[k] - 1), letra)))
    }
    trozos <- c(trozos, list(officer::ftext(substr(texto, inicios[k], finales[k]), resaltado)))
    pos <- finales[k] + 1
  }
  if (pos <= nchar(texto)) {
    trozos <- c(trozos, list(officer::ftext(substr(texto, pos, nchar(texto)), letra)))
  }
  trozos
}

#' Dar formato a una tabla de flextable
#' @noRd
formatear_tabla <- function(ft, formato) {
  if (formato$notas_una_linea) {
    ft <- notas_en_una_linea(ft)
  }
  ft <- flextable::font(ft, fontname = formato$fuente, part = "all")
  ft <- flextable::fontsize(ft, size = formato$tamano_tabla, part = "header")
  ft <- flextable::fontsize(ft, size = formato$tamano_tabla, part = "body")
  ft <- flextable::fontsize(ft, size = formato$tamano_notas, part = "footer")
  ft <- flextable::padding(ft, padding.top = 0, padding.bottom = 0,
                           part = "all")
  ft <- flextable::line_spacing(ft, space = 1, part = "all")
  for (parte in c("header", "body")) {
    if (flextable::nrow_part(ft, parte) > 0) {
      ft <- flextable::height(ft, height = formato$alto_fila, part = parte,
                              unit = "cm")
      ft <- flextable::hrule(ft, rule = "atleast", part = parte)
    }
  }
  if (flextable::nrow_part(ft, "footer") > 0) {
    ft <- flextable::hrule(ft, rule = "auto", part = "footer")
  }
  ft
}

#' Unir las notas al pie de una tabla en una sola línea
#'
#' Cada nota conserva su superíndice y se separa de la siguiente con punto y
#' coma: "1n (%); Mediana (Q1, Q3); 2Prueba exacta de Fisher".
#' @noRd
notas_en_una_linea <- function(ft) {
  if (flextable::nrow_part(ft, "footer") < 2) {
    return(ft)
  }
  trozos <- flextable::information_data_chunk(ft)
  trozos <- trozos[trozos$.part == "footer" &
                     trozos$.col_id == ft$col_keys[1] &
                     !is.na(trozos$txt) & trozos$txt != "", ]
  if (nrow(trozos) == 0) {
    return(ft)
  }

  partes <- list()
  for (fila in unique(trozos$.row_id)) {
    de_fila <- trozos[trozos$.row_id == fila, ]
    if (length(partes) > 0) {
      partes <- c(partes, list(flextable::as_chunk("; ")))
    }
    for (k in seq_len(nrow(de_fila))) {
      txt <- de_fila$txt[k]
      if (identical(de_fila$vertical.align[k], "superscript")) {
        partes <- c(partes, list(flextable::as_sup(txt)))
      } else {
        partes <- c(partes, list(flextable::as_chunk(txt)))
      }
    }
  }

  ft <- flextable::delete_part(ft, part = "footer")
  flextable::add_footer_lines(
    ft, values = flextable::as_paragraph(list_values = partes)
  )
}
