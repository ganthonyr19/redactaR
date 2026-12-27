#' Redactar una regresión logística o de Poisson
#'
#' Redacta cada variable de un modelo `glm()` como una oración con su medida
#' de asociación (OR o RP), su intervalo de confianza y su valor p. Para la
#' regresión de Poisson usa por defecto varianza robusta (sandwich), como se
#' recomienda para estimar razones de prevalencia con desenlaces binarios.
#'
#' Con `crudos = TRUE`, cada variable se redacta con su medida cruda (de un
#' modelo con esa sola variable) y la ajustada (del modelo completo). Los
#' modelos crudos usan las mismas observaciones que el modelo ajustado.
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
#' @param crudos Si se redactan también las medidas crudas junto a las
#'   ajustadas (por ejemplo, RPc y RPa). Por defecto `FALSE`.
#' @param nivel Nivel de confianza en porcentaje. Por defecto, 95.
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @param ... No se usa.
#'
#' @return Texto con una oración por cada variable redactada.
#' @exportS3Method redactar glm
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
#' redactar(modelo, terminos = "edad", crudos = TRUE)
redactar.glm <- function(x, desenlace = NULL, terminos = NULL, etiquetas = NULL,
                         medida = NULL, robusta = NULL, crudos = FALSE,
                         nivel = 95, alfa = 0.05, idioma = c("es", "en"), ...) {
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
  if (crudos && length(variables_modelo) < 2) {
    stop("El modelo tiene una sola variable: no hay medidas ajustadas que ",
         "comparar con las crudas.", call. = FALSE)
  }
  if (is.null(terminos)) {
    terminos <- variables_modelo
  } else if (!all(terminos %in% variables_modelo)) {
    stop("Estas variables no est\u00e1n en el modelo: ",
         paste(setdiff(terminos, variables_modelo), collapse = ", "), ".",
         call. = FALSE)
  }

  z <- stats::qnorm(1 - (1 - nivel / 100) / 2)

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

    modelo_crudo <- if (crudos) ajustar_crudo(x, variable) else NULL

    for (i in seq_along(coeficient)) {
      ajustado <- estimar_coeficiente(x, coeficient[i], robusta, z)
      if (crudos) {
        crudo <- estimar_coeficiente(modelo_crudo, coeficient[i], robusta, z)
        oraciones <- c(oraciones,
                       oracion_cruda_ajustada(textos[i], desenlace, medida,
                                              crudo, ajustado, nivel, alfa,
                                              idioma))
      } else {
        oraciones <- c(oraciones,
                       oracion_regresion(textos[i], desenlace, medida,
                                         ajustado, nivel, alfa, idioma))
      }
    }
  }

  paste(oraciones, collapse = " ")
}

#' Ajustar el modelo crudo de una variable
#'
#' Usa el marco de datos del modelo ajustado (`x$model`) para que el modelo
#' crudo tenga exactamente las mismas observaciones.
#' @noRd
ajustar_crudo <- function(x, variable) {
  datos     <- x$model
  respuesta <- names(datos)[1]
  formula   <- stats::reformulate(paste0("`", variable, "`"),
                                  response = paste0("`", respuesta, "`"))
  stats::glm(formula, family = stats::family(x), data = datos)
}

#' Estimar la medida, el IC y el valor p de un coeficiente
#' @noRd
estimar_coeficiente <- function(modelo, coeficiente, robusta, z) {
  vcov  <- if (robusta) sandwich::vcovHC(modelo, type = "HC0") else stats::vcov(modelo)
  coefs <- stats::coef(modelo)
  ees   <- sqrt(diag(vcov))
  # En los modelos crudos los nombres pueden venir entre comillas invertidas,
  # por ejemplo `log(edad)`; se quitan para encontrar el coeficiente.
  names(coefs) <- gsub("`", "", names(coefs), fixed = TRUE)
  names(ees)   <- gsub("`", "", names(ees), fixed = TRUE)
  b  <- coefs[[coeficiente]]
  se <- ees[[coeficiente]]
  list(estimado = exp(b), inferior = exp(b - z * se), superior = exp(b + z * se),
       p = 2 * stats::pnorm(-abs(b / se)))
}

#' Texto de una medida: "RP = 0,94; IC95%: 0,91 a 0,98; p = 0,006"
#' @noRd
texto_medida <- function(medida, est, nivel, idioma) {
  sep <- if (idioma == "es") "; " else ", "

  # Si un límite redondeado a 2 decimales quedaría en el valor nulo (1,00 para
  # OR y RP, 0,00 para coeficientes) sin serlo, se usan 3 decimales para que
  # no parezca que el IC incluye el valor nulo.
  nulo    <- nulo_medida(medida)
  limites <- c(est$inferior, est$superior)
  digitos <- if (any(redondear(limites, 2) == nulo & limites != nulo)) 3 else 2

  paste0(medida, " = ", formatear_numero(est$estimado, 2, idioma), sep,
         formatear_ic(est$inferior, est$superior, nivel = nivel,
                      digitos = digitos, idioma = idioma),
         sep, formatear_p(est$p, idioma = idioma))
}

#' Armar la oración de un término de regresión
#' @noRd
oracion_regresion <- function(termino, desenlace, medida, est, nivel, alfa,
                              idioma) {
  inicio   <- frase_inicio(est$p < alfa, "asociacion", idioma)
  entre    <- if (idioma == "es") " entre " else " between "
  conector <- if (idioma == "es") " y " else " and "
  paste0(inicio, entre, termino, conector, desenlace,
         " (", texto_medida(medida, est, nivel, idioma), ").")
}

#' Armar la oración con la medida cruda y la ajustada
#'
#' La redacción cambia según cuál de los dos análisis es significativo.
#' @noRd
oracion_cruda_ajustada <- function(termino, desenlace, medida, crudo, ajustado,
                                   nivel, alfa, idioma) {
  medidas <- if (length(medida) == 2) medida else paste0(medida, c("c", "a"))
  txt_c <- texto_medida(medidas[1], crudo, nivel, idioma)
  txt_a <- texto_medida(medidas[2], ajustado, nivel, idioma)
  sig_c <- crudo$p < alfa
  sig_a <- ajustado$p < alfa

  if (idioma == "es") {
    par <- paste0(" entre ", termino, " y ", desenlace)
    if (sig_c && sig_a) {
      paste0(frase_inicio(TRUE, "asociacion", idioma), par,
             ", tanto en el an\u00e1lisis crudo (", txt_c,
             ") como en el ajustado (", txt_a, ").")
    } else if (sig_c) {
      paste0(frase_inicio(TRUE, "asociacion", idioma), par,
             " en el an\u00e1lisis crudo (", txt_c,
             "), pero no en el ajustado (", txt_a, ").")
    } else if (sig_a) {
      paste0(frase_inicio(FALSE, "asociacion", idioma), par,
             " en el an\u00e1lisis crudo (", txt_c,
             "), pero s\u00ed en el ajustado (", txt_a, ").")
    } else {
      paste0(frase_inicio(FALSE, "asociacion", idioma), par,
             " ni en el an\u00e1lisis crudo (", txt_c,
             ") ni en el ajustado (", txt_a, ").")
    }
  } else {
    par <- paste0(" between ", termino, " and ", desenlace)
    if (sig_c && sig_a) {
      paste0(frase_inicio(TRUE, "asociacion", idioma), par,
             " in both the crude (", txt_c, ") and the adjusted (", txt_a,
             ") analyses.")
    } else if (sig_c) {
      paste0(frase_inicio(TRUE, "asociacion", idioma), par,
             " in the crude analysis (", txt_c,
             "), but not in the adjusted analysis (", txt_a, ").")
    } else if (sig_a) {
      paste0(frase_inicio(FALSE, "asociacion", idioma), par,
             " in the crude analysis (", txt_c,
             "), but there was one in the adjusted analysis (", txt_a, ").")
    } else {
      paste0(frase_inicio(FALSE, "asociacion", idioma), par,
             " in either the crude (", txt_c, ") or the adjusted (", txt_a,
             ") analysis.")
    }
  }
}
