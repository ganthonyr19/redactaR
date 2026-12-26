#' Redactar una tabla descriptiva de gtsummary
#'
#' Redacta el párrafo de resultados de una tabla creada con
#' `gtsummary::tbl_summary()`. Solo redacta cifras; la interpretación queda a
#' cargo del autor.
#'
#' Sin `by` (tabla descriptiva): el total de la muestra, la categoría más
#' frecuente de cada variable categórica, la media o mediana de cada variable
#' numérica y los datos perdidos.
#'
#' Con `by` (tabla bivariada): para cada variable, sus valores en cada grupo
#' y, si la tabla tiene `add_p()`, la prueba usada y su valor p.
#'
#' También acepta tablas unidas con `gtsummary::tbl_stack()`.
#'
#' @param x Tabla creada con `gtsummary::tbl_summary()` (con o sin `by`) o
#'   con `gtsummary::tbl_stack()`.
#' @param numero Número de la tabla para el texto, por ejemplo `1`. Si se
#'   omite, se escribe "La tabla presenta...".
#' @param contenido Qué presenta la tabla, por ejemplo
#'   `"las características sociodemográficas de los jefes de hogar"`.
#' @param unidad Unidad de análisis en plural, por ejemplo `"hogares"`.
#' @param niveles Número de categorías que se mencionan en las variables con
#'   tres o más categorías. Por defecto, 2 (la más frecuente y la siguiente).
#'   Solo se usa en tablas sin `by`.
#' @param grupo Solo para tablas con `by`: cómo nombrar la variable de grupo
#'   en el texto, por ejemplo `"el periodo de estudio"`. Si se omite, se usa
#'   su etiqueta o su nombre.
#' @param unidades Unidades de medida de las variables numéricas, para
#'   escribirlas junto a la media o la mediana. Es un vector con nombres: el
#'   nombre de la variable y su unidad, por ejemplo
#'   `c(edad = "años", hemoglobina = "g/dL")` ("26,0 años"). Si la unidad
#'   termina en un espacio, se escribe antes del número, como en
#'   `c(gasto = "S/ ")` ("S/ 3,2"). No confundir con `unidad`, que es la
#'   unidad de análisis.
#' @param alfa Nivel de significancia para las tablas con `by` y `add_p()`.
#'   Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @param ... No se usa.
#'
#' @return Texto con el párrafo de resultados.
#' @exportS3Method redactar tbl_summary
#' @examplesIf requireNamespace("gtsummary", quietly = TRUE)
#' datos <- data.frame(
#'   sexo = c(rep("Hombre", 13), rep("Mujer", 7)),
#'   edad = c(25, 31, 45, 52, 38, 61, 47, 33, 58, 40,
#'            29, 66, 51, 44, 37, 55, 48, 62, 35, 42)
#' )
#' tabla <- gtsummary::tbl_summary(
#'   datos,
#'   label = list(sexo ~ "Sexo", edad ~ "Edad"),
#'   statistic = list(gtsummary::all_continuous() ~ "{mean} ({sd})")
#' )
#' redactar(tabla, numero = 1, unidad = "pacientes")
#'
#' tabla_sexo <- gtsummary::add_p(gtsummary::tbl_summary(datos, by = sexo))
#' redactar(tabla_sexo, numero = 2, grupo = "el sexo")
redactar.tbl_summary <- function(x, numero = NULL, contenido = NULL,
                                 unidad = NULL, niveles = 2, grupo = NULL,
                                 unidades = NULL, alfa = 0.05,
                                 idioma = c("es", "en"), ...) {
  idioma <- match.arg(idioma)
  if (!requireNamespace("gtsummary", quietly = TRUE)) {
    stop("Para redactar tablas de gtsummary instala ese paquete: ",
         "install.packages(\"gtsummary\").", call. = FALSE)
  }
  if (length(x$inputs$by) > 0) {
    return(redactar_bivariado(x, numero, contenido, grupo, alfa, idioma,
                              unidades))
  }

  total <- nrow(x$inputs$data)
  descripcion <- describir_resumen(x, niveles, idioma, unidades)
  paste(c(introduccion_tabla(total, numero, contenido, unidad, idioma),
          descripcion$oraciones,
          frase_perdidos(descripcion$perdidos, idioma)),
        collapse = " ")
}

#' @rdname redactar.tbl_summary
#' @exportS3Method redactar tbl_stack
redactar.tbl_stack <- function(x, numero = NULL, contenido = NULL,
                               unidad = NULL, niveles = 2, unidades = NULL,
                               idioma = c("es", "en"), ...) {
  idioma <- match.arg(idioma)
  tablas <- x$tbls
  if (!all(vapply(tablas, inherits, logical(1), what = "tbl_summary"))) {
    stop("Por ahora redactar() solo admite tbl_stack() de tablas tbl_summary().",
         call. = FALSE)
  }

  total     <- nrow(tablas[[1]]$inputs$data)
  oraciones <- character(0)
  perdidos  <- integer(0)
  for (tabla in tablas) {
    descripcion <- describir_resumen(tabla, niveles, idioma, unidades)
    oraciones   <- c(oraciones, descripcion$oraciones)
    perdidos    <- c(perdidos, descripcion$perdidos)
  }

  paste(c(introduccion_tabla(total, numero, contenido, unidad, idioma),
          oraciones, frase_perdidos(perdidos, idioma)),
        collapse = " ")
}

#' Primera oración: total analizado y qué presenta la tabla
#' @noRd
introduccion_tabla <- function(total, numero, contenido, unidad, idioma) {
  if (idioma == "es") {
    if (is.null(unidad))    unidad    <- "participantes"
    if (is.null(contenido)) contenido <- "las caracter\u00edsticas de la muestra de estudio"
    tabla <- if (is.null(numero)) "La tabla" else paste("La tabla", numero)
    paste0("Se analiz\u00f3 a un total de ", formatear_n(total, idioma), " ",
           unidad, ". ", tabla, " presenta ", contenido, ".")
  } else {
    if (is.null(unidad))    unidad    <- "participants"
    if (is.null(contenido)) contenido <- "the characteristics of the study sample"
    tabla <- if (is.null(numero)) "The table" else paste("Table", numero)
    paste0("A total of ", formatear_n(total, idioma), " ", unidad,
           " were analyzed. ", tabla, " presents ", contenido, ".")
  }
}

#' Describir cada variable de una tabla tbl_summary
#'
#' Devuelve una lista con las oraciones y un vector con los datos perdidos
#' por variable (con nombre).
#' @noRd
describir_resumen <- function(x, niveles, idioma, unidades = NULL) {
  ard    <- as.data.frame(gtsummary::gather_ard(x)$tbl_summary)
  cuerpo <- x$table_body
  variables <- unique(cuerpo$variable)

  oraciones <- character(0)
  perdidos  <- integer(0)
  turno     <- 0
  for (var in variables) {
    filas    <- cuerpo[cuerpo$variable == var, ]
    tipo     <- filas$var_type[1]
    etiqueta <- minuscula_inicial(filas$var_label[1])
    datos    <- ard[ard$variable == var, ]

    oracion <- if (tipo == "categorical") {
      niveles_txt <- filas$label[filas$row_type == "level"]
      n <- valor_ard(datos, "tabulate", "n")
      p <- valor_ard(datos, "tabulate", "p")
      si <- es_si(niveles_txt)
      if (length(niveles_txt) == 2 && any(si) && any(es_no(niveles_txt))) {
        # Variables Sí/No: se redacta la frecuencia del "Sí"
        oracion_dicotomica(etiqueta, n[si], p[si], idioma)
      } else {
        turno <- turno + 1
        oracion_categorica(etiqueta, niveles_txt, n, p, niveles, idioma, turno)
      }
    } else if (tipo == "dichotomous") {
      oracion_dicotomica(etiqueta, valor_ard(datos, "tabulate_value", "n"),
                         valor_ard(datos, "tabulate_value", "p"), idioma)
    } else if (tipo %in% c("continuous", "continuous2")) {
      oracion_continua(etiqueta, datos, idioma, unidad_de(unidades, var))
    } else {
      character(0)
    }
    oraciones <- c(oraciones, oracion)

    n_perdidos <- valor_ard(datos, "missing", "N_miss")
    if (length(n_perdidos) == 1 && n_perdidos > 0) {
      perdidos[etiqueta] <- n_perdidos
    }
  }
  list(oraciones = oraciones, perdidos = perdidos)
}

#' Extraer valores numéricos del ARD de gtsummary
#' @noRd
valor_ard <- function(datos, contexto, estadistico) {
  filas <- datos[datos$context == contexto & datos$stat_name == estadistico, ]
  as.numeric(unlist(filas$stat))
}

#' Oración de una variable categórica
#'
#' `turno` alterna el inicio de la frase ("En cuanto a", "Respecto a",
#' "En relación con") para que el párrafo no sea repetitivo. El orden es fijo,
#' así que el mismo análisis siempre da el mismo texto.
#' @noRd
oracion_categorica <- function(etiqueta, niveles_txt, n, p, niveles, idioma,
                               turno = 1) {
  orden <- order(n, decreasing = TRUE)
  k     <- if (length(n) == 2) 1 else min(niveles, length(n))
  items <- paste0(minuscula_inicial(niveles_txt[orden[seq_len(k)]]), " (",
                  formatear_porcentaje(p[orden[seq_len(k)]], idioma), "; n = ",
                  formatear_n(n[orden[seq_len(k)]], idioma), ")")

  if (idioma == "es") {
    inicios <- c("En cuanto a", "Respecto a", "En relaci\u00f3n con")
    inicio  <- inicios[(turno - 1) %% length(inicios) + 1]
    if (k == 1) {
      paste0(inicio, " ", etiqueta, ", predomin\u00f3 la categor\u00eda ",
             items[1], ".")
    } else {
      paste0(inicio, " ", etiqueta, ", la categor\u00eda m\u00e1s frecuente fue ",
             items[1], ", seguida de ", lista_texto(items[-1], idioma), ".")
    }
  } else {
    inicios <- c("Regarding", "As for", "In terms of")
    inicio  <- inicios[(turno - 1) %% length(inicios) + 1]
    if (k == 1) {
      paste0(inicio, " ", etiqueta, ", the predominant category was ",
             items[1], ".")
    } else {
      paste0(inicio, " ", etiqueta, ", the most frequent category was ",
             items[1], ", followed by ", lista_texto(items[-1], idioma), ".")
    }
  }
}

#' Oración de una variable dicotómica
#' @noRd
oracion_dicotomica <- function(etiqueta, n, p, idioma) {
  if (idioma == "es") {
    paste0("La frecuencia de ", etiqueta, " fue de ",
           formatear_porcentaje(p, idioma), " (n = ", formatear_n(n, idioma), ").")
  } else {
    paste0("The frequency of ", etiqueta, " was ",
           formatear_porcentaje(p, idioma), " (n = ", formatear_n(n, idioma), ").")
  }
}

#' Oración de una variable numérica (media o mediana)
#' @noRd
oracion_continua <- function(etiqueta, datos, idioma, unidad = NULL) {
  media   <- valor_ard(datos, "summary", "mean")
  de      <- valor_ard(datos, "summary", "sd")
  mediana <- valor_ard(datos, "summary", "median")
  p25     <- valor_ard(datos, "summary", "p25")
  p75     <- valor_ard(datos, "summary", "p75")
  f <- function(v) formatear_numero(v, 1, idioma)
  u <- function(v) con_unidad(f(v), unidad)

  if (length(media) == 1 && length(de) == 1) {
    if (idioma == "es") {
      paste0("La media de ", etiqueta, " fue de ", u(media), " (DE = ", f(de), ").")
    } else {
      paste0("The mean ", etiqueta, " was ", u(media), " (SD = ", f(de), ").")
    }
  } else if (length(mediana) == 1 && length(p25) == 1 && length(p75) == 1) {
    if (idioma == "es") {
      paste0("La mediana de ", etiqueta, " fue de ", u(mediana), " (Q1-Q3: ",
             f(p25), "-", f(p75), ").")
    } else {
      paste0("The median ", etiqueta, " was ", u(mediana), " (Q1-Q3: ",
             f(p25), "-", f(p75), ").")
    }
  } else {
    character(0)
  }
}

#' Oración final con los datos perdidos
#' @noRd
frase_perdidos <- function(perdidos, idioma) {
  if (length(perdidos) == 0) {
    return(character(0))
  }
  items <- paste0(names(perdidos), " (n = ", formatear_n(perdidos, idioma), ")")
  if (idioma == "es") {
    paste0("Se registraron datos perdidos en ", lista_texto(items, idioma), ".")
  } else {
    paste0("Missing data were recorded for ", lista_texto(items, idioma), ".")
  }
}

#' Poner en minúscula la primera letra, salvo siglas
#'
#' "Sexo" pasa a "sexo", pero "SIS" o "Q1" se mantienen.
#' @noRd
minuscula_inicial <- function(x) {
  segunda <- substr(x, 2, 2)
  cambiar <- nchar(x) > 1 & segunda == tolower(segunda) & segunda != toupper(segunda)
  x[cambiar] <- paste0(tolower(substr(x[cambiar], 1, 1)), substring(x[cambiar], 2))
  x
}

#' Reconocer categorías "Sí" y "No" (en español o inglés)
#' @noRd
es_si <- function(x) {
  tolower(trimws(x)) %in% c("s\u00ed", "si", "yes", "1", "true")
}

#' @noRd
es_no <- function(x) {
  tolower(trimws(x)) %in% c("no", "0", "false")
}

#' Unidad de medida de una variable, tomada del argumento `unidades`
#' @noRd
unidad_de <- function(unidades, variable) {
  if (is.null(unidades) || !variable %in% names(unidades)) {
    return(NULL)
  }
  unidades[[variable]]
}

#' Agrega la unidad a un número: "26,3 años" o, si termina en espacio,
#' antes del número: "S/ 3,2"
#' @noRd
con_unidad <- function(numero, unidad) {
  if (is.null(unidad) || is.na(unidad) || unidad == "") {
    return(numero)
  }
  if (grepl(" $", unidad)) {
    paste0(unidad, numero)
  } else {
    paste(numero, unidad)
  }
}
