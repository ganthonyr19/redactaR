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
    paste0("p = ", formatC(p, format = "f", digits = digitos, decimal.mark = marca))
  )
  texto[is.na(p)] <- NA_character_
  texto
}
