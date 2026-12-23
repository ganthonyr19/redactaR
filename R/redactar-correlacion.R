#' Redactar una correlación de Pearson, Spearman o Kendall
#'
#' La fuerza se describe según los umbrales de Cohen (1988) para el valor
#' absoluto del coeficiente: menor de 0,10 despreciable; de 0,10 a 0,29
#' débil; de 0,30 a 0,49 moderada; 0,50 o más fuerte.
#' @noRd
redactar_cor <- function(x, variables, alfa, idioma) {
  if (is.null(variables)) {
    vars <- if (idioma == "es") "las variables" else "the variables"
  } else {
    if (length(variables) != 2) {
      stop("`variables` debe tener dos nombres.", call. = FALSE)
    }
    vars <- lista_texto(variables, idioma)
  }

  coef    <- unname(x$estimate)
  simbolo <- if (grepl("Pearson", x$method, fixed = TRUE)) {
    "r"
  } else if (grepl("Spearman", x$method, fixed = TRUE)) {
    "\u03c1"
  } else {
    "\u03c4"
  }

  sep <- if (idioma == "es") "; " else ", "
  p   <- formatear_p(x$p.value, idioma = idioma)
  estadistico <- paste0(simbolo, " = ", formatear_numero(coef, 2, idioma))
  if (!is.null(x$conf.int)) {
    nivel <- round(100 * attr(x$conf.int, "conf.level"))
    ic    <- formatear_ic(x$conf.int[1], x$conf.int[2], nivel = nivel, idioma = idioma)
    estadistico <- paste0(estadistico, sep, ic)
  }
  estadistico <- paste0(estadistico, sep, p)

  significativa <- x$p.value < alfa
  if (significativa) {
    sentido <- fuerza_correlacion(coef, idioma)
    inicio  <- if (idioma == "es") {
      paste0("Se encontr\u00f3 una correlaci\u00f3n ", sentido,
             " y estad\u00edsticamente significativa entre ")
    } else {
      paste0("A statistically significant ", sentido,
             " correlation was found between ")
    }
  } else {
    inicio <- if (idioma == "es") {
      "No se encontr\u00f3 una correlaci\u00f3n estad\u00edsticamente significativa entre "
    } else {
      "No statistically significant correlation was found between "
    }
  }

  paste0(inicio, vars, " (", estadistico, ").")
}

#' Describir el sentido y la fuerza de una correlación
#'
#' Devuelve por ejemplo "positiva fuerte" o "weak negative".
#' @noRd
fuerza_correlacion <- function(coef, idioma) {
  a <- abs(coef)
  if (idioma == "es") {
    sentido <- if (coef >= 0) "positiva" else "negativa"
    fuerza  <- if (a < 0.10) {
      "despreciable"
    } else if (a < 0.30) {
      "d\u00e9bil"
    } else if (a < 0.50) {
      "moderada"
    } else {
      "fuerte"
    }
    paste(sentido, fuerza)
  } else {
    sentido <- if (coef >= 0) "positive" else "negative"
    fuerza  <- if (a < 0.10) {
      "negligible"
    } else if (a < 0.30) {
      "weak"
    } else if (a < 0.50) {
      "moderate"
    } else {
      "strong"
    }
    paste(fuerza, sentido)
  }
}
