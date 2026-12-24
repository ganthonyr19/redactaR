#' Redactar tablas unidas con tbl_merge()
#'
#' Redacta el párrafo de resultados de una tabla de regresión creada con
#' `gtsummary::tbl_merge()`. Las cifras se toman de la propia tabla. Admite
#' dos casos:
#'
#' * **Crudo y ajustado:** un análisis crudo (`gtsummary::tbl_uvregression()`)
#'   y uno ajustado (`gtsummary::tbl_regression()`), en ese orden. Cada
#'   variable se redacta con su medida cruda y la ajustada.
#' * **Estratificado:** el mismo modelo (`gtsummary::tbl_regression()`)
#'   ajustado en cada estrato, por ejemplo en cada periodo. Cada variable se
#'   redacta con su medida en cada estrato. Los nombres de los estratos se
#'   toman de `tab_spanner`.
#'
#' Por defecto solo se redactan las variables con asociación
#' estadísticamente significativa en al menos uno de los análisis. Con
#' `incluir = "todas"` se redactan todas, y con `terminos` eliges cuáles.
#'
#' @param x Tabla creada con `gtsummary::tbl_merge()` a partir de tablas con
#'   `exponentiate = TRUE`: `tbl_uvregression()` y `tbl_regression()` (crudo
#'   y ajustado), o varias `tbl_regression()` (estratificado).
#' @param medida Nombre de la medida. Por defecto `"OR"` para la logística y
#'   `"RP"` para Poisson. En tablas con crudo y ajustado, con un nombre, por
#'   ejemplo `"RP"`, se escribe "RPc" y "RPa"; con dos, por ejemplo
#'   `c("RPcr", "RPaj")`, se usan tal cual.
#' @param estrato Solo para tablas estratificadas: según qué se estratificó,
#'   para la primera oración, por ejemplo `"periodo"` ("...estratificados por
#'   periodo"). Por defecto, `"estrato"`.
#' @param ic Solo para tablas estratificadas: si `TRUE`, escribe el intervalo
#'   de confianza de cada estrato. Por defecto `FALSE`, para que la oración
#'   no sea muy larga: los intervalos están en la tabla.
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
#'
#' # Estratificado: el mismo modelo en cada zona de residencia
#' por_zona <- lapply(c("Urbana", "Rural"), function(z) {
#'   gtsummary::tbl_regression(
#'     x = glm(formula = an ~ grupo + edad, family = poisson,
#'             data = gestantes[gestantes$zona == z, ]),
#'     exponentiate = TRUE
#'   )
#' })
#' tabla_6 <- gtsummary::tbl_merge(tbls = por_zona,
#'                                 tab_spanner = c("Urbana", "Rural"))
#' redactar(x = tabla_6, desenlace = "anemia", numero = 6, estrato = "zona")
redactar.tbl_merge <- function(x, desenlace = NULL, numero = NULL,
                               terminos = NULL,
                               incluir = c("significativas", "todas"),
                               medida = NULL, estrato = "estrato", ic = FALSE,
                               alfa = 0.05, idioma = c("es", "en"), ...) {
  idioma  <- match.arg(idioma)
  incluir <- match.arg(incluir)
  tablas  <- x$tbls

  es_crudo_ajustado <- length(tablas) == 2 &&
    inherits(tablas[[1]], "tbl_uvregression") &&
    inherits(tablas[[2]], "tbl_regression")
  if (es_crudo_ajustado) {
    return(redactar_crudo_ajustado(tablas[[1]], tablas[[2]], desenlace,
                                   numero, terminos, incluir, medida, alfa,
                                   idioma))
  }

  es_estratificado <- all(vapply(tablas, inherits, logical(1),
                                 what = "tbl_regression"))
  if (es_estratificado) {
    return(redactar_estratos(x, desenlace, numero, terminos, incluir, medida,
                             estrato, ic, alfa, idioma))
  }

  stop("redactar() admite tbl_merge() de un an\u00e1lisis crudo ",
       "(tbl_uvregression) y uno ajustado (tbl_regression), o de varios ",
       "tbl_regression() estratificados.", call. = FALSE)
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

#' Párrafo de una tabla estratificada (un modelo por estrato)
#' @noRd
redactar_estratos <- function(x, desenlace, numero, terminos, incluir, medida,
                              estrato, ic, alfa, idioma) {
  tablas <- x$tbls
  modelo <- tablas[[1]]$inputs$x
  tipo   <- tipo_modelo(modelo)
  if (!all(vapply(tablas, function(t) isTRUE(t$inputs$exponentiate), logical(1)))) {
    stop("Crea todas las tablas con `exponentiate = TRUE` para que muestren ",
         if (tipo == "logistica") "OR" else "RP", ".", call. = FALSE)
  }
  if (is.null(medida))    medida    <- if (tipo == "logistica") "OR" else "RP"
  if (is.null(desenlace)) desenlace <- all.vars(stats::formula(modelo))[1]
  nombres <- nombres_estratos(x)

  filas <- lapply(tablas, function(t) filas_regresion(t$table_body))
  base  <- filas[[1]]
  clave <- paste(base$variable, base$label)
  filas <- lapply(filas, function(f) f[match(clave, paste(f$variable, f$label)), ])

  p_min <- do.call(pmin, c(lapply(filas, function(f) f$p.value), na.rm = TRUE))
  if (!is.null(terminos)) {
    faltan <- setdiff(terminos, base$variable)
    if (length(faltan) > 0) {
      stop("Estas variables no est\u00e1n en la tabla: ",
           paste(faltan, collapse = ", "), ".", call. = FALSE)
    }
    elegir <- base$variable %in% terminos
  } else if (incluir == "significativas") {
    elegir <- !is.na(p_min) & p_min < alfa
  } else {
    elegir <- rep(TRUE, nrow(base))
  }

  nivel <- if ("conf.level" %in% names(tablas[[1]]$table_body)) {
    100 * tablas[[1]]$table_body$conf.level[1]
  } else {
    95
  }
  if (is.na(nivel)) nivel <- 95

  oraciones <- introduccion_estratos(numero, tipo, desenlace, estrato, idioma)
  if (!any(elegir)) {
    return(paste(c(oraciones, frase_sin_asociaciones(desenlace, idioma)),
                 collapse = " "))
  }

  turno <- 0
  for (i in which(elegir)) {
    turno <- turno + 1
    valores <- data.frame(
      estrato  = nombres,
      estimado = vapply(filas, function(f) f$estimate[i], numeric(1)),
      inferior = vapply(filas, function(f) f$conf.low[i], numeric(1)),
      superior = vapply(filas, function(f) f$conf.high[i], numeric(1)),
      p        = vapply(filas, function(f) f$p.value[i], numeric(1))
    )
    valores <- valores[!is.na(valores$estimado), ]
    oraciones <- c(oraciones,
                   oracion_estratos(base[i, ], valores, desenlace, medida,
                                    ic, nivel, alfa, idioma, turno))
  }
  paste(oraciones, collapse = " ")
}

#' Nombres de los estratos, tomados de tab_spanner
#' @noRd
nombres_estratos <- function(x) {
  encabezados <- x$table_styling$spanning_header
  vapply(seq_along(x$tbls), function(i) {
    texto <- encabezados$spanning_header[encabezados$column == paste0("estimate_", i)]
    if (length(texto) == 0 || is.na(texto[1])) {
      return(paste("estrato", i))
    }
    minuscula_inicial(gsub("\\*", "", texto[1]))
  }, character(1))
}

#' "La tabla 7 presenta los modelos de regresión de Poisson para X,
#' estratificados por periodo."
#' @noRd
introduccion_estratos <- function(numero, tipo, desenlace, estrato, idioma) {
  if (idioma == "es") {
    tabla  <- if (is.null(numero)) "La tabla" else paste("La tabla", numero)
    modelo <- if (tipo == "logistica") "regresi\u00f3n log\u00edstica" else "regresi\u00f3n de Poisson"
    paste0(tabla, " presenta los modelos de ", modelo, " para ", desenlace,
           ", estratificados por ", estrato, ".")
  } else {
    tabla  <- if (is.null(numero)) "The table" else paste("Table", numero)
    modelo <- if (tipo == "logistica") "logistic regression" else "Poisson regression"
    paste0(tabla, " presents the ", modelo, " models for ", desenlace,
           ", stratified by ", estrato, ".")
  }
}

#' Cifras de un grupo de estratos
#'
#' "RPaj = 1,54 en prepandemia y 1,41 en pandemia; p < 0,001 en ambos" o, si
#' los valores p son distintos, "...; p = 0,010 y p = 0,003, respectivamente".
#' Con un solo estrato: "RPaj = 1,54; p < 0,001".
#' @noRd
cifras_estratos <- function(valores, medida, ic, nivel, idioma) {
  en <- if (idioma == "es") " en " else " in "
  estimados <- vapply(seq_len(nrow(valores)), function(j) {
    decimales <- if (round(valores$estimado[j], 2) == 1) 3 else 2
    txt <- formatear_numero(valores$estimado[j], decimales, idioma)
    if (ic) {
      limites <- c(valores$inferior[j], valores$superior[j])
      digitos <- if (any(round(limites, 2) == 1)) 3 else 2
      txt <- paste0(txt, " [", formatear_ic(limites[1], limites[2],
                                            nivel = nivel, digitos = digitos,
                                            idioma = idioma), "]")
    }
    txt
  }, character(1))
  medidas <- if (nrow(valores) == 1) {
    paste0(medida, " = ", estimados)
  } else {
    paste0(medida, " = ",
           lista_texto(paste0(estimados, en, valores$estrato), idioma))
  }

  p_txt <- vapply(valores$p, formatear_p, character(1), idioma = idioma)
  if (length(p_txt) == 1) {
    return(paste0(medidas, "; ", p_txt))
  }
  if (length(unique(p_txt)) == 1) {
    todos <- if (idioma == "es") {
      if (length(p_txt) == 2) " en ambos" else " en todos"
    } else {
      if (length(p_txt) == 2) " in both" else " in all"
    }
    return(paste0(medidas, "; ", p_txt[1], todos))
  }
  resp <- if (idioma == "es") ", respectivamente" else ", respectively"
  paste0(medidas, "; ", lista_texto(p_txt, idioma), resp)
}

#' Oración de una variable en una tabla estratificada
#' @noRd
oracion_estratos <- function(fila, valores, desenlace, medida, ic, nivel,
                             alfa, idioma, turno) {
  inicios <- if (idioma == "es") {
    c("En cuanto a", "Respecto a", "En relaci\u00f3n con")
  } else {
    c("Regarding", "As for", "In terms of")
  }
  inicio   <- inicios[(turno - 1) %% length(inicios) + 1]
  etiqueta <- minuscula_inicial(fila$var_label)
  cosa     <- sustantivo_medida(medida, idioma)
  en       <- if (idioma == "es") "en " else "in "

  dicotomica <- !is.na(fila$referencia) && es_si(fila$label) && es_no(fila$referencia)
  sujeto <- if (is.na(fila$referencia)) {
    if (idioma == "es") "cada unidad adicional" else "each one-unit increase"
  } else if (dicotomica) {
    if (idioma == "es") "su presencia" else "its presence"
  } else if (idioma == "es") {
    paste("la categor\u00eda", minuscula_inicial(fila$label))
  } else {
    paste("the category", minuscula_inicial(fila$label))
  }
  frente <- if (is.na(fila$referencia) || dicotomica) {
    ""
  } else if (idioma == "es") {
    paste0(" frente a ", minuscula_inicial(fila$referencia), ",")
  } else {
    paste0(" compared with ", minuscula_inicial(fila$referencia), ",")
  }

  sig   <- valores$p < alfa
  mayor <- sig & valores$estimado > 1
  menor <- sig & valores$estimado < 1
  k     <- nrow(valores)

  donde <- function(filas_grupo) {
    paste0(en, lista_texto(valores$estrato[filas_grupo], idioma))
  }
  grupo <- function(filas_grupo) {
    cifras_estratos(valores[filas_grupo, ], medida, ic, nivel, idioma)
  }

  partes <- character(0)
  primera <- TRUE
  for (sentido in c("mayor", "menor")) {
    filas_grupo <- if (sentido == "mayor") mayor else menor
    if (!any(filas_grupo)) next
    sentido_txt <- if (idioma == "es") sentido else c(mayor = "higher", menor = "lower")[[sentido]]
    de_que <- if (primera) {
      paste0(if (idioma == "es") " de " else " of ", desenlace)
    } else {
      ""
    }
    if (idioma == "es") {
      verbo <- if (primera) " se asoci\u00f3 con " else "con "
      partes <- c(partes, paste0(if (primera) sujeto else "", verbo, sentido_txt,
                                 " ", cosa, de_que, " ", donde(filas_grupo),
                                 " (", grupo(filas_grupo), ")"))
    } else {
      verbo <- if (primera) " was associated with " else "with "
      partes <- c(partes, paste0(if (primera) sujeto else "", verbo, sentido_txt,
                                 " ", cosa, de_que, " ", donde(filas_grupo),
                                 " (", grupo(filas_grupo), ")"))
    }
    primera <- FALSE
  }

  if (length(partes) == 0) {
    texto <- if (idioma == "es") {
      paste0(sujeto, " no se asoci\u00f3 de forma estad\u00edsticamente ",
             "significativa con ", desenlace, " (", grupo(rep(TRUE, k)), ")")
    } else {
      paste0(sujeto, " was not statistically significantly associated with ",
             desenlace, " (", grupo(rep(TRUE, k)), ")")
    }
  } else {
    texto <- paste(partes, collapse = if (idioma == "es") " y " else " and ")
    if (any(!sig)) {
      pero <- if (idioma == "es") ", pero no " else ", but not "
      texto <- paste0(texto, pero, donde(!sig), " (", grupo(!sig), ")")
    }
  }

  paste0(inicio, " ", etiqueta, ",", frente, " ", texto, ".")
}

