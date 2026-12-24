#' Redactar tablas unidas con tbl_merge()
#'
#' Redacta el párrafo de resultados de una tabla creada con
#' `gtsummary::tbl_merge()` que une un análisis crudo
#' (`gtsummary::tbl_uvregression()`) y uno ajustado
#' (`gtsummary::tbl_regression()`), en ese orden. Cada variable se redacta
#' con su medida cruda y la ajustada, tomadas de la propia tabla.
#'
#' Por defecto solo se redactan las variables con asociación
#' estadísticamente significativa en el análisis crudo, en el ajustado o en
#' ambos. Con `incluir = "todas"` se redactan todas, y con `terminos` eliges
#' cuáles.
#'
#' @param x Tabla creada con `gtsummary::tbl_merge()` a partir de
#'   `tbl_uvregression()` (crudo) y `tbl_regression()` (ajustado), ambas con
#'   `exponentiate = TRUE`.
#' @param medida Nombre de la medida. Con un nombre, por ejemplo `"RP"`, se
#'   escribe "RPc" para la cruda y "RPa" para la ajustada. Con dos, por
#'   ejemplo `c("RPcr", "RPaj")`, se usan tal cual. Por defecto `"OR"` para
#'   la logística y `"RP"` para Poisson.
#' @inheritParams redactar.tbl_regression
#'
#' @return Texto con el párrafo de resultados.
#' @export
#' @examplesIf requireNamespace("gtsummary", quietly = TRUE) && requireNamespace("broom.helpers", quietly = TRUE)
#' gestantes$an <- as.integer(gestantes$anemia != "No")
#' crudo <- gtsummary::tbl_uvregression(
#'   data = gestantes,
#'   y = an,
#'   include = c(grupo, zona),
#'   method = glm,
#'   method.args = list(family = poisson),
#'   exponentiate = TRUE
#' )
#' ajustado <- gtsummary::tbl_regression(
#'   x = glm(formula = an ~ grupo + zona, family = poisson, data = gestantes),
#'   exponentiate = TRUE
#' )
#' tabla_5 <- gtsummary::tbl_merge(
#'   tbls = list(crudo, ajustado),
#'   tab_spanner = c("Crudo", "Ajustado")
#' )
#' redactar(x = tabla_5, desenlace = "anemia", numero = 5,
#'          medida = c("RPcr", "RPaj"))
redactar.tbl_merge <- function(x, desenlace = NULL, numero = NULL,
                               terminos = NULL,
                               incluir = c("significativas", "todas"),
                               medida = NULL, alfa = 0.05,
                               idioma = c("es", "en"), ...) {
  idioma  <- match.arg(idioma)
  incluir <- match.arg(incluir)
  tablas  <- x$tbls

  es_crudo_ajustado <- length(tablas) == 2 &&
    inherits(tablas[[1]], "tbl_uvregression") &&
    inherits(tablas[[2]], "tbl_regression")
  if (!es_crudo_ajustado) {
    stop("Por ahora redactar() solo admite tbl_merge() de un an\u00e1lisis ",
         "crudo (tbl_uvregression) y uno ajustado (tbl_regression), en ese ",
         "orden.", call. = FALSE)
  }

  redactar_crudo_ajustado(tablas[[1]], tablas[[2]], desenlace, numero,
                          terminos, incluir, medida, alfa, idioma)
}

#' Párrafo de una tabla con análisis crudo y ajustado
#' @noRd
redactar_crudo_ajustado <- function(crudo, ajustado, desenlace, numero,
                                    terminos, incluir, medida, alfa, idioma) {
  modelo <- ajustado$inputs$x
  tipo   <- tipo_modelo(modelo)
  if (!isTRUE(crudo$inputs$exponentiate) || !isTRUE(ajustado$inputs$exponentiate)) {
    stop("Crea las dos tablas con `exponentiate = TRUE` para que muestren ",
         if (tipo == "logistica") "OR" else "RP", ".", call. = FALSE)
  }
  if (is.null(medida))    medida    <- if (tipo == "logistica") "OR" else "RP"
  if (is.null(desenlace)) desenlace <- all.vars(stats::formula(modelo))[1]

  filas_a <- filas_regresion(ajustado$table_body)
  filas_c <- filas_regresion(crudo$table_body)
  clave_a <- paste(filas_a$variable, filas_a$label)
  clave_c <- paste(filas_c$variable, filas_c$label)
  filas_c <- filas_c[match(clave_a, clave_c), ]

  if (!is.null(terminos)) {
    faltan <- setdiff(terminos, filas_a$variable)
    if (length(faltan) > 0) {
      stop("Estas variables no est\u00e1n en la tabla: ",
           paste(faltan, collapse = ", "), ".", call. = FALSE)
    }
    elegir <- filas_a$variable %in% terminos
  } else if (incluir == "significativas") {
    elegir <- filas_a$p.value < alfa | (!is.na(filas_c$p.value) & filas_c$p.value < alfa)
  } else {
    elegir <- rep(TRUE, nrow(filas_a))
  }
  filas_a <- filas_a[elegir, ]
  filas_c <- filas_c[elegir, ]

  nivel <- if ("conf.level" %in% names(ajustado$table_body)) {
    100 * ajustado$table_body$conf.level[1]
  } else {
    95
  }
  if (is.na(nivel)) nivel <- 95

  oraciones <- introduccion_crudo_ajustado(numero, tipo, desenlace, idioma)
  if (nrow(filas_a) == 0) {
    return(paste(c(oraciones, frase_sin_asociaciones(desenlace, idioma)),
                 collapse = " "))
  }

  for (i in seq_len(nrow(filas_a))) {
    termino <- termino_tabla(filas_a[i, ], idioma)
    est_a <- list(estimado = filas_a$estimate[i], inferior = filas_a$conf.low[i],
                  superior = filas_a$conf.high[i], p = filas_a$p.value[i])
    if (is.na(filas_c$estimate[i])) {
      medida_a <- if (length(medida) == 2) medida[2] else medida
      oraciones <- c(oraciones, oracion_regresion(termino, desenlace, medida_a,
                                                  est_a, nivel, alfa, idioma))
    } else {
      est_c <- list(estimado = filas_c$estimate[i], inferior = filas_c$conf.low[i],
                    superior = filas_c$conf.high[i], p = filas_c$p.value[i])
      oraciones <- c(oraciones,
                     oracion_cruda_ajustada(termino, desenlace, medida, est_c,
                                            est_a, nivel, alfa, idioma))
    }
  }
  paste(oraciones, collapse = " ")
}

#' "La tabla 5 presenta los modelos de regresión de Poisson crudo y ajustado
#' para X."
#' @noRd
introduccion_crudo_ajustado <- function(numero, tipo, desenlace, idioma) {
  if (idioma == "es") {
    tabla  <- if (is.null(numero)) "La tabla" else paste("La tabla", numero)
    modelo <- if (tipo == "logistica") "regresi\u00f3n log\u00edstica" else "regresi\u00f3n de Poisson"
    paste0(tabla, " presenta los modelos de ", modelo,
           " crudo y ajustado para ", desenlace, ".")
  } else {
    tabla  <- if (is.null(numero)) "The table" else paste("Table", numero)
    modelo <- if (tipo == "logistica") "logistic regression" else "Poisson regression"
    paste0(tabla, " presents the crude and adjusted ", modelo,
           " models for ", desenlace, ".")
  }
}

#' Nombre de una fila de la tabla para el texto
#'
#' Numéricas y Sí/No: la etiqueta ("edad gestacional", "anemia"). Otras
#' categóricas: "zona de residencia (rural frente a urbana)".
#' @noRd
termino_tabla <- function(fila, idioma) {
  etiqueta <- minuscula_inicial(fila$var_label)
  if (is.na(fila$referencia) || (es_si(fila$label) && es_no(fila$referencia))) {
    return(etiqueta)
  }
  frente <- if (idioma == "es") " frente a " else " vs. "
  paste0(etiqueta, " (", minuscula_inicial(fila$label), frente,
         minuscula_inicial(fila$referencia), ")")
}
