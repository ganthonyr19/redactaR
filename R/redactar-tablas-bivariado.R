#' Redactar una tabla de gtsummary con `by`
#' @noRd
redactar_bivariado <- function(x, numero, contenido, grupo, alfa, idioma,
                               unidades = NULL) {
  by       <- x$inputs$by
  by_var   <- x$inputs$data[[by]]
  grupos   <- if (is.factor(by_var)) levels(droplevels(by_var)) else sort(unique(stats::na.omit(by_var)))
  grupos   <- as.character(grupos)
  cuerpo   <- x$table_body
  by_label <- grupo
  if (is.null(by_label)) by_label <- attr(by_var, "label")
  if (is.null(by_label)) by_label <- by
  by_label <- minuscula_inicial(by_label)

  ard <- as.data.frame(gtsummary::gather_ard(x)$tbl_summary)
  ard$grupo <- vapply(ard$group1_level, function(v) {
    if (is.null(v) || length(v) == 0) NA_character_ else as.character(v)
  }, character(1))

  if (idioma == "es") {
    if (is.null(contenido)) contenido <- paste("la distribuci\u00f3n de las variables seg\u00fan", by_label)
    tabla <- if (is.null(numero)) "La tabla" else paste("La tabla", numero)
    oraciones <- paste0(tabla, " presenta ", contenido, ".")
  } else {
    if (is.null(contenido)) contenido <- paste("the distribution of the variables by", by_label)
    tabla <- if (is.null(numero)) "The table" else paste("Table", numero)
    oraciones <- paste0(tabla, " presents ", contenido, ".")
  }

  turno <- 0
  for (var in unique(cuerpo$variable)) {
    filas    <- cuerpo[cuerpo$variable == var, ]
    tipo     <- filas$var_type[1]
    etiqueta <- minuscula_inicial(filas$var_label[1])
    datos    <- ard[ard$variable == var & !is.na(ard$grupo), ]
    grupos_txt <- minuscula_inicial(grupos)

    texto <- NULL
    if (tipo == "categorical") {
      niveles_txt <- filas$label[filas$row_type == "level"]
      n <- matriz_ard(datos, "tabulate", "n", grupos, length(niveles_txt))
      p <- matriz_ard(datos, "tabulate", "p", grupos, length(niveles_txt))
      si <- es_si(niveles_txt)
      if (length(niveles_txt) == 2 && any(si) && any(es_no(niveles_txt))) {
        texto <- frase_frecuencia_grupos(etiqueta, n[si, ], p[si, ], grupos_txt, idioma)
      } else {
        turno <- turno + 1
        texto <- frase_categorica_grupos(etiqueta, niveles_txt, n, p, grupos_txt,
                                         idioma, turno)
      }
    } else if (tipo == "dichotomous") {
      n <- matriz_ard(datos, "tabulate_value", "n", grupos, 1)
      p <- matriz_ard(datos, "tabulate_value", "p", grupos, 1)
      texto <- frase_frecuencia_grupos(etiqueta, n[1, ], p[1, ], grupos_txt, idioma)
    } else if (tipo %in% c("continuous", "continuous2")) {
      texto <- frase_continua_grupos(etiqueta, datos, grupos, grupos_txt, idioma,
                                     unidad_de(unidades, var))
    }
    if (is.null(texto)) next

    oraciones <- c(oraciones, paste0(texto, frase_prueba(filas, by_label, alfa, idioma)))
  }

  paste(oraciones, collapse = " ")
}

#' Matriz de un estadístico del ARD: filas = categorías, columnas = grupos
#' @noRd
matriz_ard <- function(datos, contexto, estadistico, grupos, n_niveles) {
  m <- matrix(NA_real_, nrow = n_niveles, ncol = length(grupos))
  for (j in seq_along(grupos)) {
    v <- valor_ard(datos[datos$grupo == grupos[j], ], contexto, estadistico)
    if (length(v) == n_niveles) m[, j] <- v
  }
  m
}

#' "79,3% (n = 84 571) en A, 88,3% (n = 60 707) en B y ..."
#' @noRd
frase_frecuencia_grupos <- function(etiqueta, n, p, grupos_txt, idioma) {
  en    <- if (idioma == "es") " en " else " in "
  items <- paste0(formatear_porcentaje(p, idioma), " (n = ",
                  formatear_n(n, idioma), ")", en, grupos_txt)
  if (idioma == "es") {
    paste0("La frecuencia de ", etiqueta, " fue de ", lista_texto(items, idioma))
  } else {
    paste0("The frequency of ", etiqueta, " was ", lista_texto(items, idioma))
  }
}

#' Variable categórica por grupos
#'
#' Con dos categorías se redacta la más frecuente en el total, con su
#' porcentaje en cada grupo. Con tres o más, la categoría más frecuente de
#' cada grupo.
#' @noRd
frase_categorica_grupos <- function(etiqueta, niveles_txt, n, p, grupos_txt,
                                    idioma, turno) {
  inicios <- if (idioma == "es") {
    c("En cuanto a", "Respecto a", "En relaci\u00f3n con")
  } else {
    c("Regarding", "As for", "In terms of")
  }
  inicio  <- inicios[(turno - 1) %% length(inicios) + 1]
  en      <- if (idioma == "es") " en " else " in "
  niveles <- minuscula_inicial(niveles_txt)

  if (length(niveles) == 2) {
    k     <- which.max(rowSums(n, na.rm = TRUE))
    items <- paste0(formatear_porcentaje(p[k, ], idioma), " (n = ",
                    formatear_n(n[k, ], idioma), ")", en, grupos_txt)
    if (idioma == "es") {
      return(paste0(inicio, " ", etiqueta, ", la categor\u00eda ", niveles[k],
                    " represent\u00f3 ", lista_texto(items, idioma)))
    }
    return(paste0(inicio, " ", etiqueta, ", the category ", niveles[k],
                  " represented ", lista_texto(items, idioma)))
  }

  moda <- apply(n, 2, which.max)
  pct  <- p[cbind(moda, seq_along(moda))]
  if (length(unique(moda)) == 1) {
    items <- paste0(formatear_porcentaje(pct, idioma), en, grupos_txt)
    if (idioma == "es") {
      paste0(inicio, " ", etiqueta, ", la categor\u00eda m\u00e1s frecuente fue ",
             niveles[moda[1]], " en todos los grupos (", lista_texto(items, idioma), ")")
    } else {
      paste0(inicio, " ", etiqueta, ", the most frequent category was ",
             niveles[moda[1]], " in all groups (", lista_texto(items, idioma), ")")
    }
  } else {
    items <- paste0(niveles[moda], en, grupos_txt, " (",
                    formatear_porcentaje(pct, idioma), ")")
    if (idioma == "es") {
      paste0(inicio, " ", etiqueta, ", la categor\u00eda m\u00e1s frecuente fue ",
             lista_texto(items, idioma))
    } else {
      paste0(inicio, " ", etiqueta, ", the most frequent category was ",
             lista_texto(items, idioma))
    }
  }
}

#' Variable numérica por grupos (media o mediana)
#' @noRd
frase_continua_grupos <- function(etiqueta, datos, grupos, grupos_txt, idioma,
                                  unidad = NULL) {
  f   <- function(v) formatear_numero(v, 1, idioma)
  u   <- function(v) con_unidad(f(v), unidad)
  en  <- if (idioma == "es") " en " else " in "
  obtener <- function(est) {
    vapply(grupos, function(g) {
      v <- valor_ard(datos[datos$grupo == g, ], "summary", est)
      if (length(v) == 1) v else NA_real_
    }, numeric(1))
  }
  media <- obtener("mean")
  de    <- obtener("sd")
  med   <- obtener("median")
  p25   <- obtener("p25")
  p75   <- obtener("p75")

  if (!anyNA(media) && !anyNA(de)) {
    sd_txt <- if (idioma == "es") "DE = " else "SD = "
    items  <- paste0(u(media), " (", sd_txt, f(de), ")", en, grupos_txt)
    if (idioma == "es") {
      paste0("La media de ", etiqueta, " fue de ", lista_texto(items, idioma))
    } else {
      paste0("The mean ", etiqueta, " was ", lista_texto(items, idioma))
    }
  } else if (!anyNA(med) && !anyNA(p25) && !anyNA(p75)) {
    items <- paste0(u(med), " (Q1-Q3: ", f(p25), "-", f(p75), ")", en, grupos_txt)
    if (idioma == "es") {
      paste0("La mediana de ", etiqueta, " fue de ", lista_texto(items, idioma))
    } else {
      paste0("The median ", etiqueta, " was ", lista_texto(items, idioma))
    }
  } else {
    NULL
  }
}

#' Cierre de la oración con la prueba de add_p()
#'
#' Devuelve ", con diferencias estadísticamente significativas según X
#' (chi cuadrado, p < 0,001)." o solo "." si la tabla no tiene add_p().
#' @noRd
frase_prueba <- function(filas, by_label, alfa, idioma) {
  if (!"p.value" %in% names(filas) || all(is.na(filas$p.value))) {
    return(".")
  }
  p_valor <- filas$p.value[!is.na(filas$p.value)][1]
  prueba  <- nombre_prueba(filas$test_name[!is.na(filas$test_name)][1], idioma)
  p_txt   <- formatear_p(p_valor, idioma = idioma)

  if (idioma == "es") {
    efecto <- if (p_valor < alfa) ", con diferencias" else ", sin diferencias"
    paste0(efecto, " estad\u00edsticamente significativas seg\u00fan ", by_label,
           " (", prueba, ", ", p_txt, ").")
  } else {
    efecto <- if (p_valor < alfa) ", with statistically significant" else ", with no statistically significant"
    paste0(efecto, " differences by ", by_label, " (", prueba, ", ", p_txt, ").")
  }
}

#' Nombre de la prueba de add_p() para el texto
#' @noRd
nombre_prueba <- function(test_name, idioma) {
  es <- c(chisq.test = "chi cuadrado", chisq.test.no.correct = "chi cuadrado",
          fisher.test = "prueba exacta de Fisher", kruskal.test = "Kruskal-Wallis",
          wilcox.test = "U de Mann-Whitney", t.test = "t de Student",
          aov = "ANOVA", oneway.test = "ANOVA de Welch")
  en <- c(chisq.test = "chi-square test", chisq.test.no.correct = "chi-square test",
          fisher.test = "Fisher's exact test", kruskal.test = "Kruskal-Wallis test",
          wilcox.test = "Mann-Whitney U test", t.test = "t test",
          aov = "ANOVA", oneway.test = "Welch's ANOVA")
  nombres <- if (idioma == "es") es else en
  if (!is.na(test_name) && test_name %in% names(nombres)) nombres[[test_name]] else test_name
}
