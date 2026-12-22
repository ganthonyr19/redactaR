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
#' @param variables Vector con los nombres de las dos variables, por ejemplo
#'   `c("anemia", "sexo")`. Si se omite, se escribe "las variables".
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @export
#' @examples
#' prueba <- chisq.test(matrix(c(30, 10, 15, 25), nrow = 2))
#' redactar(prueba, variables = c("anemia", "sexo"))
#' redactar(prueba, variables = c("anemia", "sex"), idioma = "en")
redactar.htest <- function(x, variables = NULL, alfa = 0.05,
                           idioma = c("es", "en"), ...) {
  idioma <- match.arg(idioma)

  if (!grepl("Chi-squared", x$method, fixed = TRUE)) {
    stop("Por ahora redactar() solo admite la prueba de chi cuadrado.",
         call. = FALSE)
  }

  if (is.null(variables)) {
    vars <- if (idioma == "es") "las variables" else "the variables"
  } else {
    if (length(variables) != 2) {
      stop("`variables` debe tener dos nombres.", call. = FALSE)
    }
    vars <- paste(variables, collapse = if (idioma == "es") " y " else " and ")
  }

  chi <- formatear_numero(unname(x$statistic), 2, idioma)
  gl  <- unname(x$parameter)
  p   <- formatear_p(x$p.value, idioma = idioma)
  significativa <- x$p.value < alfa

  if (idioma == "es") {
    inicio <- if (significativa) {
      "Se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre "
    } else {
      "No se encontr\u00f3 una asociaci\u00f3n estad\u00edsticamente significativa entre "
    }
    paste0(inicio, vars, " (\u03c7\u00b2(", gl, ") = ", chi, "; ", p, ").")
  } else {
    inicio <- if (significativa) {
      "A statistically significant association was found between "
    } else {
      "No statistically significant association was found between "
    }
    paste0(inicio, vars, " (\u03c7\u00b2(", gl, ") = ", chi, ", ", p, ").")
  }
}
