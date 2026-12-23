#' Redactar una regresión logística o de Poisson
#'
#' Redacta cada variable de un modelo `glm()` como una oración con su medida
#' de asociación (OR o RP), su intervalo de confianza y su valor p. Para la
#' regresión de Poisson usa por defecto varianza robusta (sandwich), como se
#' recomienda para estimar razones de prevalencia con desenlaces binarios.
#'
#' Los intervalos de confianza son de Wald: exp(coeficiente ± z × error
#' estándar), con el error estándar robusto cuando `robusta = TRUE`.
#'
#' @param x Modelo creado con `glm()`: `family = binomial` (enlace logit) o
#'   `family = poisson` (enlace log).
#' @param desenlace Nombre del desenlace para el texto, por ejemplo
#'   `"anemia"`. Si se omite, se usa el nombre de la variable del modelo.
#' @param terminos Variables del modelo que se quieren redactar, por ejemplo
#'   `"sexo"`. Si se omite, se redactan todas.
#' @param etiquetas Vector con nombres para el texto, por ejemplo
#'   `c(edad = "edad (años)")`. Las variables sin etiqueta usan su nombre.
#' @param medida Nombre de la medida: por defecto `"OR"` para la logística y
#'   `"RP"` para Poisson. Puede cambiarse, por ejemplo a `"RR"`.
#' @param robusta Si se usa varianza robusta. Por defecto `TRUE` para Poisson
#'   y `FALSE` para la logística.
#' @param nivel Nivel de confianza en porcentaje. Por defecto, 95.
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @param ... No se usa.
#'
#' @return Texto con una oración por cada variable redactada.
#' @export
#' @examples
#' datos <- data.frame(
#'   anemia = c(1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0,
#'              0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
#'   sexo   = factor(rep(c("mujer", "varon"), each = 20)),
#'   edad   = c(25, 42, 29, 45, 47, 17, 33, 45, 34, 31, 48, 30, 38, 34, 18,
#'              46, 23, 16, 26, 47, 45, 39, 37, 49, 37, 39, 33, 35, 25, 20,
#'              48, 46, 38, 42, 16, 31, 41, 22, 26, 23)
#' )
#' modelo <- glm(anemia ~ sexo + edad, family = poisson, data = datos)
#' redactar(modelo, terminos = "sexo")
redactar.glm <- function(x, desenlace = NULL, terminos = NULL, etiquetas = NULL,
                         medida = NULL, robusta = NULL, nivel = 95,
                         alfa = 0.05, idioma = c("es", "en"), ...) {
  idioma  <- match.arg(idioma)
  familia <- stats::family(x)

  es_logistica <- familia$family == "binomial" && familia$link == "logit"
  es_poisson   <- familia$family == "poisson"  && familia$link == "log"
  if (!es_logistica && !es_poisson) {
    stop("Por ahora redactar() solo admite regresi\u00f3n log\u00edstica ",
         "(binomial, logit) y de Poisson (enlace log).", call. = FALSE)
  }

  if (is.null(medida))  medida  <- if (es_logistica) "OR" else "RP"
  if (is.null(robusta)) robusta <- es_poisson
  if (is.null(desenlace)) desenlace <- all.vars(stats::formula(x))[1]

  variables_modelo <- attr(stats::terms(x), "term.labels")
  if (any(grepl(":", variables_modelo, fixed = TRUE))) {
    stop("Por ahora redactar() no admite modelos con interacciones.",
         call. = FALSE)
  }
  if (is.null(terminos)) {
    terminos <- variables_modelo
  } else if (!all(terminos %in% variables_modelo)) {
    stop("Estas variables no est\u00e1n en el modelo: ",
         paste(setdiff(terminos, variables_modelo), collapse = ", "), ".",
         call. = FALSE)
  }

  coefs <- stats::coef(x)
  vcov  <- if (robusta) sandwich::vcovHC(x, type = "HC0") else stats::vcov(x)
  ee    <- sqrt(diag(vcov))
  z     <- stats::qnorm(1 - (1 - nivel / 100) / 2)

  oraciones <- character(0)
  for (variable in terminos) {
    nombre <- if (!is.null(etiquetas) && variable %in% names(etiquetas)) {
      unname(etiquetas[variable])
    } else {
      variable
    }

    if (variable %in% names(x$xlevels)) {
      niveles    <- x$xlevels[[variable]]
      coeficient <- paste0(variable, niveles[-1])
      frente     <- if (idioma == "es") " frente a " else " vs. "
      textos     <- paste0(nombre, " (", niveles[-1], frente, niveles[1], ")")
    } else {
      coeficient <- variable
      textos     <- nombre
    }

    for (i in seq_along(coeficient)) {
      b  <- coefs[[coeficient[i]]]
      se <- ee[[coeficient[i]]]
      p_valor <- 2 * stats::pnorm(-abs(b / se))
      oraciones <- c(oraciones,
                     oracion_regresion(textos[i], desenlace, medida, exp(b),
                                       exp(b - z * se), exp(b + z * se),
                                       nivel, p_valor, alfa, idioma))
    }
  }

  paste(oraciones, collapse = " ")
}

#' Armar la oración de un término de regresión
#' @noRd
oracion_regresion <- function(termino, desenlace, medida, estimado, inferior,
                              superior, nivel, p_valor, alfa, idioma) {
  sep <- if (idioma == "es") "; " else ", "

  # Si un límite redondeado a 2 decimales quedaría en 1,00 sin serlo, se usan
  # 3 decimales para que no parezca que el IC incluye el valor nulo.
  limites <- c(inferior, superior)
  digitos <- if (any(round(limites, 2) == 1 & limites != 1)) 3 else 2

  estadistico <- paste0(medida, " = ", formatear_numero(estimado, 2, idioma), sep,
                        formatear_ic(inferior, superior, nivel = nivel,
                                     digitos = digitos, idioma = idioma),
                        sep, formatear_p(p_valor, idioma = idioma))
  inicio <- frase_inicio(p_valor < alfa, "asociacion", idioma)
  entre  <- if (idioma == "es") " entre " else " between "
  conector <- if (idioma == "es") " y " else " and "
  paste0(inicio, entre, termino, conector, desenlace, " (", estadistico, ").")
}
