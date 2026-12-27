#' Formatear un valor p
#'
#' Convierte un valor p numérico en texto listo para redactar,
#' con coma o punto decimal según el idioma.
#'
#' @param p Vector numérico de valores p, entre 0 y 1.
#' @param digitos Número de decimales. Por defecto, 3.
#' @param idioma `"es"` (coma decimal) o `"en"` (punto decimal).
#'
#' @return Vector de texto, por ejemplo `"p = 0,021"` o `"p < 0,001"`.
#' @export
#'
#' @examples
#' formatear_p(0.0213)
#' formatear_p(0.00004)
#' formatear_p(0.0213, idioma = "en")

formatear_p <- function(p, digitos = 3, idioma = c("es", "en")) {
  idioma <- match.arg(idioma)

  if (!is.numeric(p) || any(p < 0 | p > 1, na.rm = TRUE)) {
    stop("`p` debe ser num\u00e9rico y estar entre 0 y 1.", call. = FALSE)
  }

  marca  <- if (idioma == "es") "," else "."
  limite <- 10^(-digitos)

  texto <- ifelse(
    p < limite,
    paste0("p < ", formatC(limite, format = "f", digits = digitos, decimal.mark = marca)),
    paste0("p = ", formatC(redondear(p, digitos), format = "f", digits = digitos,
                           decimal.mark = marca))
  )
  texto[is.na(p)] <- NA_character_
  texto
}

#' Redondear la mitad hacia arriba
#'
#' Función interna. `formatC()` y `round()` redondean el número tal como está
#' guardado en binario: 11,95 se guarda como 11,9499999... y sale 11,9. Aquí
#' los valores que terminan en 5 se redondean alejándose de cero (11,95 a
#' 12,0; -1,25 a -1,3), igual que gtsummary (`cards::round5()`), para que el
#' texto coincida con la tabla. La pequeña tolerancia absorbe el error binario.
#' @noRd
redondear <- function(x, digitos = 0) {
  trunc(abs(x) * 10^digitos + 0.5 + sqrt(.Machine$double.eps)) / 10^digitos *
    sign(x)
}

#' Formatear un número según el idioma
#'
#' Función interna: redondea y aplica coma o punto decimal.
#' @noRd
formatear_numero <- function(x, digitos = 2, idioma = "es") {
  marca <- if (idioma == "es") "," else "."
  texto <- formatC(redondear(x, digitos), format = "f", digits = digitos,
                   decimal.mark = marca)
  texto[is.na(x)] <- NA_character_
  texto
}

#' Formatear un intervalo de confianza
#'
#' Convierte los límites de un intervalo de confianza en texto listo para
#' redactar, con el nivel de confianza y el separador según el idioma.
#'
#' @param inferior,superior Vectores numéricos con los límites del intervalo.
#' @param nivel Nivel de confianza en porcentaje. Por defecto, 95.
#' @param digitos Número de decimales. Por defecto, 2.
#' @param idioma `"es"` o `"en"`.
#'
#' @return Vector de texto, por ejemplo `"IC95%: 1,23 a 2,46"`.
#' @export
#'
#' @examples
#' formatear_ic(1.234, 2.456)
#' formatear_ic(-0.5, 1.2, nivel = 90)
#' formatear_ic(1.234, 2.456, idioma = "en")
formatear_ic <- function(inferior, superior, nivel = 95, digitos = 2,
                         idioma = c("es", "en")) {
  idioma <- match.arg(idioma)

  if (!is.numeric(inferior) || !is.numeric(superior)) {
    stop("`inferior` y `superior` deben ser num\u00e9ricos.", call. = FALSE)
  }
  if (length(inferior) != length(superior)) {
    stop("`inferior` y `superior` deben tener la misma longitud.", call. = FALSE)
  }
  if (any(inferior > superior, na.rm = TRUE)) {
    stop("`inferior` no puede ser mayor que `superior`.", call. = FALSE)
  }

  inf <- formatear_numero(inferior, digitos, idioma)
  sup <- formatear_numero(superior, digitos, idioma)

  texto <- if (idioma == "es") {
    paste0("IC", nivel, "%: ", inf, " a ", sup)
  } else {
    paste0(nivel, "% CI: ", inf, " to ", sup)
  }
  texto[is.na(inferior) | is.na(superior)] <- NA_character_
  texto
}

#' Formatear un conteo con separador de miles
#'
#' Escribe los conteos con espacio como separador de miles en español
#' ("277 136") y con coma en inglés ("277,136").
#'
#' @param n Vector numérico de conteos.
#' @param idioma `"es"` o `"en"`.
#'
#' @return Vector de texto.
#' @export
#' @examples
#' formatear_n(277136)
#' formatear_n(277136, idioma = "en")
formatear_n <- function(n, idioma = c("es", "en")) {
  idioma <- match.arg(idioma)
  marca  <- if (idioma == "es") " " else ","
  texto  <- formatC(round(n), format = "d", big.mark = marca)
  texto[is.na(n)] <- NA_character_
  texto
}

#' Formatear una proporción como porcentaje
#'
#' Función interna: 0,681 pasa a "68,1%". Los valores mayores que cero pero
#' menores de 0,05% se escriben "<0,1%".
#' @noRd
formatear_porcentaje <- function(p, idioma = "es", digitos = 1) {
  texto <- paste0(formatear_numero(100 * p, digitos, idioma), "%")
  pequeno <- !is.na(p) & p > 0 & 100 * p < 0.05
  texto[pequeno] <- paste0("<", formatear_numero(0.1, digitos, idioma), "%")
  texto
}


