#' Redactar Kruskal-Wallis
#' @noRd
redactar_kw <- function(x, variables, grupos, muestras, alfa, idioma) {
  if (!is.null(variables) && length(variables) != 1) {
    stop("Para Kruskal-Wallis, `variables` debe ser un solo nombre.",
         call. = FALSE)
  }

  k      <- unname(x$parameter) + 1
  grupos <- elegir_grupos(grupos, muestras, pareada = FALSE, idioma, k = k)

  sep <- if (idioma == "es") "; " else ", "
  h   <- formatear_numero(unname(x$statistic), 2, idioma)
  p   <- formatear_p(x$p.value, idioma = idioma)
  estadistico <- paste0("H(", unname(x$parameter), ") = ", h, sep, p)

  if (!is.null(muestras)) {
    validar_muestras(muestras, k = k)
    resumen  <- vapply(muestras, mediana_ric, character(1), idioma = idioma)
    etiqueta <- if (idioma == "es") "medianas: " else "medians: "
    estadistico <- paste0(etiqueta, lista_texto(resumen, idioma), sep, estadistico)
  }

  inicio <- frase_inicio(x$p.value < alfa, "diferencia", idioma)
  paste0(inicio, frase_grupos(variables, grupos, idioma), " (", estadistico, ").")
}

#' Redactar un ANOVA de un factor
#'
#' Redacta el resultado de un ANOVA de un factor hecho con `aov()`: la media
#' de cada grupo, el estadístico F, el valor p y el tamaño del efecto
#' (eta cuadrado).
#'
#' @param x Objeto creado con `aov()`, con un solo factor.
#' @param variables Nombre de la variable numérica, por ejemplo
#'   `"hemoglobina"`. Si se omite, no se menciona.
#' @param grupos Nombres de los grupos en el orden de los niveles del factor.
#'   Si se omite, se usan los niveles.
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @param ... No se usa.
#'
#' @return Texto con el párrafo de resultados.
#' @exportS3Method redactar aov
#' @examples
#' datos <- data.frame(
#'   hb   = c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1,
#'            12.1, 11.5, 13.2, 12.8, 11.9, 12.4,
#'            13.0, 13.6, 12.9, 14.1, 13.4, 13.8),
#'   edad = factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
#' )
#' redactar(aov(hb ~ edad, data = datos), variables = "hemoglobina")
redactar.aov <- function(x, variables = NULL, grupos = NULL, alfa = 0.05,
                         idioma = c("es", "en"), ...) {
  idioma <- match.arg(idioma)

  tabla <- summary(x)[[1]]
  if (nrow(tabla) != 2) {
    stop("Por ahora redactar() solo admite ANOVA de un factor.", call. = FALSE)
  }

  respuesta <- x$model[[1]]
  factor_g  <- x$model[[2]]
  medias    <- tapply(respuesta, factor_g, mean)

  if (is.null(grupos)) {
    grupos <- names(medias)
  } else if (length(grupos) != length(medias)) {
    stop("`grupos` debe tener ", length(medias), " nombres.", call. = FALSE)
  }

  gl1  <- tabla[1, "Df"]
  gl2  <- tabla[2, "Df"]
  f    <- formatear_numero(tabla[1, "F value"], 2, idioma)
  pval <- tabla[1, "Pr(>F)"]
  p    <- formatear_p(pval, idioma = idioma)
  eta2 <- tabla[1, "Sum Sq"] / sum(tabla[, "Sum Sq"])

  sep      <- if (idioma == "es") "; " else ", "
  etiqueta <- if (idioma == "es") "medias: " else "means: "
  medias_txt <- paste0(etiqueta,
                       lista_texto(formatear_numero(medias, 2, idioma), idioma))
  estadistico <- paste0(medias_txt, sep,
                        "F(", gl1, ", ", gl2, ") = ", f, sep, p, sep,
                        "\u03b7\u00b2 = ", formatear_numero(eta2, 2, idioma))

  inicio <- frase_inicio(pval < alfa, "diferencia", idioma)
  paste0(inicio, frase_grupos(variables, grupos, idioma), " (", estadistico, ").")
}
