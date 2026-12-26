#' Redactar una tabla de regresión de gtsummary
#'
#' Redacta el párrafo de resultados de una tabla creada con
#' `gtsummary::tbl_regression()` a partir de una regresión logística (OR), de
#' Poisson (RP), de Cox (HR, con `survival::coxph()`) o lineal (coeficientes
#' \eqn{\beta}{beta}; la tabla se crea sin `exponentiate`). Las cifras (medida, intervalo de confianza y valor p) se
#' toman de la propia tabla, así que el texto siempre coincide con ella: si
#' la tabla se hizo con varianza robusta, el texto también.
#'
#' Por defecto solo se redactan las variables con asociación
#' estadísticamente significativa, como se acostumbra en tesis y artículos.
#' Con `incluir = "todas"` se redactan todas, y con `terminos` eliges cuáles.
#'
#' Para una regresión de Poisson con varianza robusta, crea la tabla así:
#' `tbl_regression(modelo, exponentiate = TRUE, tidy_fun = \(x, ...)
#' tidy_robust(x, vcov = "HC0", ...))`.
#'
#' @param x Tabla creada con `gtsummary::tbl_regression()`: con
#'   `exponentiate = TRUE` para la regresión logística, de Poisson y de Cox, y
#'   sin él para la lineal.
#' @param desenlace Nombre del desenlace para el texto, por ejemplo
#'   `"bajo peso al nacer"`. Si se omite, se usa el nombre de la variable del
#'   modelo (en Cox, la variable del evento).
#' @param numero Número de la tabla para el texto, por ejemplo `3`. Si se
#'   omite, se escribe "La tabla presenta...".
#' @param terminos Variables que se quieren redactar, por ejemplo
#'   `c("anemia", "zona")`. Si se indican, se redactan aunque no sean
#'   significativas.
#' @param incluir `"significativas"` (por defecto) para redactar solo las
#'   variables con p menor que `alfa`, o `"todas"`.
#' @param medida Nombre de la medida: por defecto `"OR"` para la logística,
#'   `"RP"` para Poisson, `"HR"` para Cox y beta (\eqn{\beta}{beta}) para la regresión lineal. Puede cambiarse,
#'   por ejemplo a `"RPaj"`.
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @param ... No se usa.
#'
#' @return Texto con el párrafo de resultados.
#' @exportS3Method redactar tbl_regression
#' @examplesIf requireNamespace("gtsummary", quietly = TRUE) && requireNamespace("broom.helpers", quietly = TRUE) && requireNamespace("parameters", quietly = TRUE)
#' \donttest{
#' gestantes$bpn <- as.integer(gestantes$bajo_peso != "No")
#' modelo <- glm(formula = bpn ~ anemia + zona + edad, family = poisson,
#'               data = gestantes)
#' tabla_3 <- gtsummary::tbl_regression(
#'   x = modelo,
#'   exponentiate = TRUE,
#'   tidy_fun = function(x, ...) gtsummary::tidy_robust(x, vcov = "HC0", ...)
#' )
#' redactar(x = tabla_3, desenlace = "bajo peso al nacer", numero = 3)
#' }
redactar.tbl_regression <- function(x, desenlace = NULL, numero = NULL,
                                    terminos = NULL,
                                    incluir = c("significativas", "todas"),
                                    medida = NULL, alfa = 0.05,
                                    idioma = c("es", "en"), ...) {
  idioma  <- match.arg(idioma)
  incluir <- match.arg(incluir)

  modelo <- x$inputs$x
  tipo   <- tipo_modelo(modelo)
  validar_exponenciar(list(x), tipo)
  if (is.null(medida))    medida    <- medida_por_defecto(tipo)
  if (is.null(desenlace)) desenlace <- desenlace_por_defecto(modelo, tipo)

  filas <- filas_regresion(x$table_body)
  if (!is.null(terminos)) {
    faltan <- setdiff(terminos, filas$variable)
    if (length(faltan) > 0) {
      stop("Estas variables no est\u00e1n en la tabla: ",
           paste(faltan, collapse = ", "), ".", call. = FALSE)
    }
    filas <- filas[filas$variable %in% terminos, ]
  } else if (incluir == "significativas") {
    filas <- filas[filas$p.value < alfa, ]
  }

  nivel <- if ("conf.level" %in% names(x$table_body)) {
    100 * x$table_body$conf.level[1]
  } else {
    95
  }
  if (is.na(nivel)) nivel <- 95

  oraciones <- introduccion_regresion(numero, tipo, desenlace, idioma)
  if (nrow(filas) == 0) {
    return(paste(c(oraciones, frase_sin_asociaciones(desenlace, idioma)),
                 collapse = " "))
  }

  turno <- 0
  for (variable in unique(filas$variable)) {
    turno <- turno + 1
    oraciones <- c(oraciones,
                   oracion_variable_regresion(filas[filas$variable == variable, ],
                                              desenlace, medida, nivel, alfa,
                                              idioma, turno))
  }
  paste(oraciones, collapse = " ")
}

#' Tipo de modelo: "logistica", "poisson", "lineal" o "cox"
#' @noRd
tipo_modelo <- function(modelo) {
  if (inherits(modelo, "coxph")) {
    return("cox")
  }
  familia <- tryCatch(stats::family(modelo), error = function(e) NULL)
  if (is.null(familia)) {
    stop("redactar() no reconoce el modelo de esta tabla.", call. = FALSE)
  }
  if (familia$family %in% c("binomial", "quasibinomial") && familia$link == "logit") {
    return("logistica")
  }
  if (familia$family %in% c("poisson", "quasipoisson") && familia$link == "log") {
    return("poisson")
  }
  if (familia$family == "gaussian" && familia$link == "identity") {
    return("lineal")
  }
  stop("Por ahora redactar() solo admite tablas de regresi\u00f3n log\u00edstica ",
       "(binomial, logit), de Poisson (enlace log), lineal (lm o gaussian) y ",
       "de Cox (coxph).", call. = FALSE)
}

#' Medida por defecto: OR (logística), RP (Poisson), β (lineal) o HR (Cox)
#' @noRd
medida_por_defecto <- function(tipo) {
  switch(tipo, logistica = "OR", poisson = "RP", lineal = "\u03b2", cox = "HR")
}

#' Desenlace por defecto: la variable respuesta; en Cox, la del evento
#' @noRd
desenlace_por_defecto <- function(modelo, tipo) {
  variables <- all.vars(stats::formula(modelo))
  if (tipo == "cox") variables[2] else variables[1]
}

#' Nombre del modelo para el texto
#' @noRd
nombre_modelo <- function(tipo, idioma) {
  if (idioma == "es") {
    switch(tipo, logistica = "regresi\u00f3n log\u00edstica",
           poisson = "regresi\u00f3n de Poisson", lineal = "regresi\u00f3n lineal",
           cox = "regresi\u00f3n de Cox")
  } else {
    switch(tipo, logistica = "logistic regression",
           poisson = "Poisson regression", lineal = "linear regression",
           cox = "Cox regression")
  }
}

#' Comprueba exponentiate: TRUE para OR y RP, FALSE para la regresión lineal
#' @noRd
validar_exponenciar <- function(tablas, tipo) {
  exponenciadas <- vapply(tablas, function(t) isTRUE(t$inputs$exponentiate),
                          logical(1))
  if (tipo == "lineal" && any(exponenciadas)) {
    stop("En la regresi\u00f3n lineal crea las tablas sin `exponentiate = TRUE`: ",
         "los coeficientes (\u03b2) no se exponencian.", call. = FALSE)
  }
  if (tipo != "lineal" && !all(exponenciadas)) {
    stop("Crea las tablas con `exponentiate = TRUE` para que muestren ",
         medida_por_defecto(tipo), ".", call. = FALSE)
  }
  invisible(TRUE)
}

#' Valor nulo de la medida: 0 para coeficientes (β), 1 para OR, RP y RR
#' @noRd
nulo_medida <- function(medida) {
  if (es_beta(medida)) 0 else 1
}

#' ¿La medida es un coeficiente de regresión lineal (β, B, beta)?
#' @noRd
es_beta <- function(medida) {
  grepl("^(\u03b2|beta|coef|b$|b[ac]|bcr|baj)", tolower(medida[1]))
}

#' Filas de la tabla con una medida estimada (sin las categorías de referencia)
#'
#' Agrega a cada fila la categoría de referencia de su variable.
#' @noRd
filas_regresion <- function(cuerpo) {
  if (!"reference_row" %in% names(cuerpo)) cuerpo$reference_row <- NA
  cuerpo$referencia <- NA_character_
  for (v in unique(cuerpo$variable)) {
    ref <- cuerpo$label[cuerpo$variable == v & cuerpo$reference_row %in% TRUE]
    if (length(ref) > 0) cuerpo$referencia[cuerpo$variable == v] <- ref[1]
  }
  cuerpo[!is.na(cuerpo$estimate) & !cuerpo$reference_row %in% TRUE, ]
}

#' "La tabla 3 presenta el modelo de regresión de Poisson para X."
#' @noRd
introduccion_regresion <- function(numero, tipo, desenlace, idioma) {
  if (idioma == "es") {
    tabla  <- if (is.null(numero)) "La tabla" else paste("La tabla", numero)
    paste0(tabla, " presenta el modelo de ", nombre_modelo(tipo, idioma),
           " para ", desenlace, ".")
  } else {
    tabla  <- if (is.null(numero)) "The table" else paste("Table", numero)
    paste0(tabla, " presents the ", nombre_modelo(tipo, idioma), " model for ",
           desenlace, ".")
  }
}

#' Oración cuando ninguna variable es significativa
#' @noRd
frase_sin_asociaciones <- function(desenlace, idioma) {
  if (idioma == "es") {
    paste0("Ninguna de las variables del modelo se asoci\u00f3 de forma ",
           "estad\u00edsticamente significativa con ", desenlace, ".")
  } else {
    paste0("None of the variables in the model was statistically ",
           "significantly associated with ", desenlace, ".")
  }
}

#' Qué aumenta o disminuye según la medida: prevalencia, probabilidad,
#' riesgo o valor (regresión lineal)
#' @noRd
sustantivo_medida <- function(medida, idioma) {
  if (es_beta(medida)) {
    return(if (idioma == "es") "valor" else "value")
  }
  base <- toupper(substr(medida, 1, 2))
  if (idioma == "es") {
    switch(base, RP = "prevalencia", PR = "prevalencia", OR = "probabilidad",
           RR = "riesgo", HR = "riesgo", "frecuencia")
  } else {
    switch(base, RP = "prevalence", PR = "prevalence", OR = "odds",
           RR = "risk", HR = "hazard", "frequency")
  }
}

#' Oración de una variable del modelo
#'
#' Numéricas: "En cuanto a edad, cada unidad adicional se asoció con menor
#' prevalencia de X (RP = ...)". Categóricas: "Respecto a zona, frente a
#' urbana, la categoría rural se asoció con mayor prevalencia de X (RP = ...)".
#' @noRd
oracion_variable_regresion <- function(filas, desenlace, medida, nivel, alfa,
                                       idioma, turno) {
  inicios <- if (idioma == "es") {
    c("En cuanto a", "Respecto a", "En relaci\u00f3n con")
  } else {
    c("Regarding", "As for", "In terms of")
  }
  inicio   <- inicios[(turno - 1) %% length(inicios) + 1]
  etiqueta <- minuscula_inicial(filas$var_label[1])
  cosa     <- sustantivo_medida(medida, idioma)

  clausulas <- character(nrow(filas))
  for (i in seq_len(nrow(filas))) {
    est <- list(estimado = filas$estimate[i], inferior = filas$conf.low[i],
                superior = filas$conf.high[i], p = filas$p.value[i])
    cifras <- texto_medida(medida, est, nivel, idioma)
    sujeto <- if (is.na(filas$referencia[i])) {
      if (idioma == "es") "cada unidad adicional" else "each one-unit increase"
    } else if (es_si(filas$label[i]) && es_no(filas$referencia[i])) {
      if (idioma == "es") "su presencia" else "its presence"
    } else {
      if (idioma == "es") {
        paste("la categor\u00eda", minuscula_inicial(filas$label[i]))
      } else {
        paste("the category", minuscula_inicial(filas$label[i]))
      }
    }
    clausulas[i] <- clausula_regresion(sujeto, est, cosa, desenlace, cifras,
                                       alfa, idioma, primera = i == 1)
  }

  referencia <- filas$referencia[1]
  frente <- if (is.na(referencia) || (es_si(filas$label[1]) && es_no(referencia))) {
    ""
  } else if (idioma == "es") {
    paste0(" frente a ", minuscula_inicial(referencia), ",")
  } else {
    paste0(" compared with ", minuscula_inicial(referencia), ",")
  }
  paste0(inicio, " ", etiqueta, ",", frente, " ",
         lista_texto(clausulas, idioma), ".")
}

#' Una cláusula: "la categoría rural se asoció con mayor prevalencia de X (...)"
#'
#' Desde la segunda cláusula de una misma variable se omite "de X" para no
#' repetir el desenlace.
#' @noRd
clausula_regresion <- function(sujeto, est, cosa, desenlace, cifras, alfa,
                               idioma, primera) {
  de_que <- if (primera) {
    if (idioma == "es") paste0(" de ", desenlace) else paste0(" of ", desenlace)
  } else {
    ""
  }
  if (est$p < alfa) {
    if (idioma == "es") {
      sentido <- if (est$estimado > nulo_medida(cifras_medida(cifras))) "mayor" else "menor"
      paste0(sujeto, " se asoci\u00f3 con ", sentido, " ", cosa, de_que,
             " (", cifras, ")")
    } else {
      sentido <- if (est$estimado > nulo_medida(cifras_medida(cifras))) "higher" else "lower"
      paste0(sujeto, " was associated with ", sentido, " ", cosa, de_que,
             " (", cifras, ")")
    }
  } else {
    if (idioma == "es") {
      con <- if (primera) paste0(" con ", desenlace) else ""
      paste0(sujeto, " no se asoci\u00f3 de forma estad\u00edsticamente ",
             "significativa", con, " (", cifras, ")")
    } else {
      con <- if (primera) paste0(" with ", desenlace) else ""
      paste0(sujeto, " was not statistically significantly associated", con,
             " (", cifras, ")")
    }
  }
}

#' La medida al inicio de un texto de cifras: "RP = 1,77; ..." -> "RP"
#' @noRd
cifras_medida <- function(cifras) {
  sub(" = .*$", "", cifras)
}
