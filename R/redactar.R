#' Redactar un resultado estadístico
#'
#' Convierte el resultado de una prueba estadística en el párrafo de
#' resultados, en español o en inglés.
#'
#' @param x Objeto con el resultado de una prueba, por ejemplo el que
#'   devuelve `chisq.test()`.
#' @param ... Argumentos que dependen del tipo de prueba.
#'
#' @return Texto con el párrafo de resultados.
#' @export
redactar <- function(x, ...) {
  UseMethod("redactar")
}

#' @export
redactar.default <- function(x, ...) {
  stop("redactaR todav\u00eda no sabe redactar objetos de clase ",
       paste(class(x), collapse = "/"), ".", call. = FALSE)
}

#' @rdname redactar
#' @param variables Para chi cuadrado y Fisher: vector con los nombres de las
#'   dos variables, por ejemplo `c("anemia", "sexo")`. Para la t de Student:
#'   nombre de la variable numérica, por ejemplo `"hemoglobina"`. Si se omite,
#'   se usa un texto general.
#' @param grupos Solo para la t de Student: vector con los nombres de los dos
#'   grupos, por ejemplo `c("mujeres", "hombres")`. Si se omite, se toman de
#'   los niveles del factor.
#' @param muestras Solo para la U de Mann-Whitney: lista con los dos vectores
#'   de datos, en el mismo orden que en la prueba, por ejemplo
#'   `list(varones = hb_v, mujeres = hb_m)`. Se usa para redactar la mediana
#'   y el RIC de cada grupo; si la lista tiene nombres, se usan como `grupos`.
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @export
#' @examples
#' prueba <- chisq.test(matrix(c(30, 10, 15, 25), nrow = 2))
#' redactar(prueba, variables = c("anemia", "sexo"))
#' redactar(prueba, variables = c("anemia", "sex"), idioma = "en")
#'
#' fisher <- fisher.test(matrix(c(12, 3, 5, 10), nrow = 2))
#' redactar(fisher, variables = c("anemia", "sexo"))
#'
#' t_hb <- t.test(c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4),
#'                c(10.8, 11.2, 10.5, 11.9, 10.9, 11.1))
#' redactar(t_hb, variables = "hemoglobina", grupos = c("varones", "mujeres"))
#'
#' hb_v <- c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4)
#' hb_m <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
#' redactar(wilcox.test(hb_v, hb_m), variables = "hemoglobina",
#'          muestras = list(varones = hb_v, mujeres = hb_m))
redactar.htest <- function(x, variables = NULL, grupos = NULL, muestras = NULL,
                           alfa = 0.05, idioma = c("es", "en"), ...) {
  idioma <- match.arg(idioma)

  if (grepl("Chi-squared", x$method, fixed = TRUE) ||
      grepl("Fisher's Exact Test", x$method, fixed = TRUE)) {
    redactar_asociacion(x, variables, alfa, idioma)
  } else if (grepl("Two Sample t-test", x$method, fixed = TRUE)) {
    redactar_t(x, variables, grupos, alfa, idioma)
  } else if (grepl("Wilcoxon rank sum", x$method, fixed = TRUE)) {
    redactar_mw(x, variables, grupos, muestras, alfa, idioma)
  } else {
    stop("Por ahora redactar() solo admite chi cuadrado, la prueba exacta ",
         "de Fisher, la t de Student y la U de Mann-Whitney para dos muestras ",
         "independientes.",
         call. = FALSE)
  }
}

#' Redactar chi cuadrado o Fisher
#' @noRd
redactar_asociacion <- function(x, variables, alfa, idioma) {
  es_chi <- grepl("Chi-squared", x$method, fixed = TRUE)

  if (is.null(variables)) {
    vars <- if (idioma == "es") "las variables" else "the variables"
  } else {
    if (length(variables) != 2) {
      stop("`variables` debe tener dos nombres.", call. = FALSE)
    }
    vars <- paste(variables, collapse = if (idioma == "es") " y " else " and ")
  }

  sep <- if (idioma == "es") "; " else ", "
  p   <- formatear_p(x$p.value, idioma = idioma)

  if (es_chi) {
    chi <- formatear_numero(unname(x$statistic), 2, idioma)
    gl  <- unname(x$parameter)
    estadistico <- paste0("\u03c7\u00b2(", gl, ") = ", chi, sep, p)
  } else {
    nombre <- if (idioma == "es") "prueba exacta de Fisher" else "Fisher's exact test"
    if (!is.null(x$estimate)) {
      or    <- paste0("OR = ", formatear_numero(unname(x$estimate), 2, idioma))
      nivel <- round(100 * attr(x$conf.int, "conf.level"))
      ic    <- formatear_ic(x$conf.int[1], x$conf.int[2], nivel = nivel, idioma = idioma)
      estadistico <- paste0(nombre, sep, or, sep, ic, sep, p)
    } else {
      estadistico <- paste0(nombre, sep, p)
    }
  }

  inicio <- frase_inicio(x$p.value < alfa, "asociacion", idioma)
  entre  <- if (idioma == "es") " entre " else " between "
  paste0(inicio, entre, vars, " (", estadistico, ").")
}

#' Redactar la t de Student para dos muestras independientes
#' @noRd
redactar_t <- function(x, variables, grupos, alfa, idioma) {
  if (!is.null(variables) && length(variables) != 1) {
    stop("Para la t de Student, `variables` debe ser un solo nombre.", call. = FALSE)
  }

  medias <- unname(x$estimate)
  if (is.null(grupos)) {
    grupos <- sub("^mean in group ", "", names(x$estimate))
    if (any(grepl("^mean of ", grupos))) {
      grupos <- if (idioma == "es") c("el grupo 1", "el grupo 2") else c("group 1", "group 2")
    }
  } else if (length(grupos) != 2) {
    stop("`grupos` debe tener dos nombres.", call. = FALSE)
  }

  sep   <- if (idioma == "es") "; " else ", "
  gl    <- unname(x$parameter)
  gl    <- if (gl == round(gl)) as.character(gl) else formatear_numero(gl, 1, idioma)
  t_val <- formatear_numero(unname(x$statistic), 2, idioma)
  p     <- formatear_p(x$p.value, idioma = idioma)
  nivel <- round(100 * attr(x$conf.int, "conf.level"))
  ic    <- formatear_ic(x$conf.int[1], x$conf.int[2], nivel = nivel, idioma = idioma)
  m1    <- formatear_numero(medias[1], 2, idioma)
  m2    <- formatear_numero(medias[2], 2, idioma)
  dif   <- formatear_numero(medias[1] - medias[2], 2, idioma)

  if (idioma == "es") {
    medias_txt <- paste0("medias: ", m1, " frente a ", m2)
    dif_txt    <- paste0("diferencia = ", dif)
    en_var     <- if (is.null(variables)) "" else paste0(" en ", variables)
    entre      <- paste0(" entre ", grupos[1], " y ", grupos[2])
  } else {
    medias_txt <- paste0("means: ", m1, " vs. ", m2)
    dif_txt    <- paste0("difference = ", dif)
    en_var     <- if (is.null(variables)) "" else paste0(" in ", variables)
    entre      <- paste0(" between ", grupos[1], " and ", grupos[2])
  }

  estadistico <- paste0(medias_txt, sep, dif_txt, sep, ic, sep,
                        "t(", gl, ") = ", t_val, sep, p)
  inicio <- frase_inicio(x$p.value < alfa, "diferencia", idioma)
  paste0(inicio, en_var, entre, " (", estadistico, ").")
}

#' Frase inicial según significancia y tipo de resultado
#' @noRd
frase_inicio <- function(significativa, tipo, idioma) {
  if (idioma == "es") {
    objeto <- if (tipo == "asociacion") {
      "una asociaci\u00f3n estad\u00edsticamente significativa"
    } else {
      "una diferencia estad\u00edsticamente significativa"
    }
    paste(if (significativa) "Se encontr\u00f3" else "No se encontr\u00f3", objeto)
  } else {
    objeto <- if (tipo == "asociacion") "association" else "difference"
    if (significativa) {
      paste("A statistically significant", objeto, "was found")
    } else {
      paste("No statistically significant", objeto, "was found")
    }
  }
}


#' Redactar la U de Mann-Whitney
#' @noRd
redactar_mw <- function(x, variables, grupos, muestras, alfa, idioma) {
  if (!is.null(variables) && length(variables) != 1) {
    stop("Para la U de Mann-Whitney, `variables` debe ser un solo nombre.",
         call. = FALSE)
  }

  if (is.null(grupos)) {
    if (!is.null(muestras) && !is.null(names(muestras))) {
      grupos <- names(muestras)
    } else {
      grupos <- if (idioma == "es") c("el grupo 1", "el grupo 2") else c("group 1", "group 2")
    }
  } else if (length(grupos) != 2) {
    stop("`grupos` debe tener dos nombres.", call. = FALSE)
  }

  sep <- if (idioma == "es") "; " else ", "
  u   <- unname(x$statistic)
  u   <- if (u == round(u)) as.character(u) else formatear_numero(u, 1, idioma)
  p   <- formatear_p(x$p.value, idioma = idioma)
  estadistico <- paste0("U = ", u, sep, p)

  if (!is.null(muestras)) {
    if (!is.list(muestras) || length(muestras) != 2 ||
        !all(vapply(muestras, is.numeric, logical(1)))) {
      stop("`muestras` debe ser una lista con dos vectores num\u00e9ricos.",
           call. = FALSE)
    }
    resumen <- vapply(muestras, function(v) {
      q <- stats::quantile(v, c(0.5, 0.25, 0.75), na.rm = TRUE, names = FALSE)
      ric <- if (idioma == "es") "RIC" else "IQR"
      paste0(formatear_numero(q[1], 2, idioma), " [", ric, ": ",
             formatear_numero(q[2], 2, idioma),
             if (idioma == "es") " a " else " to ",
             formatear_numero(q[3], 2, idioma), "]")
    }, character(1))
    medianas_txt <- if (idioma == "es") {
      paste0("medianas: ", resumen[1], " frente a ", resumen[2])
    } else {
      paste0("medians: ", resumen[1], " vs. ", resumen[2])
    }
    estadistico <- paste0(medianas_txt, sep, estadistico)
  }

  if (idioma == "es") {
    en_var <- if (is.null(variables)) "" else paste0(" en ", variables)
    entre  <- paste0(" entre ", grupos[1], " y ", grupos[2])
  } else {
    en_var <- if (is.null(variables)) "" else paste0(" in ", variables)
    entre  <- paste0(" between ", grupos[1], " and ", grupos[2])
  }

  inicio <- frase_inicio(x$p.value < alfa, "diferencia", idioma)
  paste0(inicio, en_var, entre, " (", estadistico, ").")
}


