#' Redactar el apartado de análisis estadístico
#'
#' Escribe el apartado de análisis estadístico de una tesis o artículo a
#' partir de las mismas tablas de gtsummary que presentas en los resultados,
#' para que métodos y resultados siempre coincidan. Deduce de las tablas:
#'
#' * la versión de R y de gtsummary;
#' * qué estadísticos se usaron para describir las variables;
#' * qué pruebas usó `add_p()` en el análisis bivariado;
#' * el modelo de regresión (logística, Poisson, lineal o Cox), si la varianza es robusta,
#'   si hay análisis crudo y ajustado o estratificado, y las variables del
#'   modelo ajustado.
#'
#' Lo que no se puede deducir de una tabla se indica con los argumentos. Si
#' falta algo necesario, el texto deja un espacio marcado como
#' `[COMPLETAR: ...]` para que no se olvide; [exportar_word()] lo resalta en
#' amarillo.
#'
#' Cada sección aparece solo si pasas tablas de ese tipo: sin tablas de
#' regresión no hay sección de regresión, y sin `add_p()` no hay análisis
#' bivariado.
#'
#' @param ... Tablas de gtsummary del estudio: `tbl_summary()` (con o sin
#'   `by` y `add_p()`), `tbl_stack()`, `tbl_regression()`,
#'   `tbl_uvregression()` o `tbl_merge()`.
#' @param normalidad Cómo se evaluó la normalidad de las variables numéricas,
#'   por ejemplo `"la prueba de Shapiro-Wilk, histogramas y gráficos Q-Q"`.
#' @param seleccion Cómo se eligieron las variables del modelo ajustado, por
#'   ejemplo `"criterio epidemiológico y un valor p menor de 0,20 en el
#'   análisis crudo"`.
#' @param supuestos Qué supuestos del modelo se verificaron, por ejemplo
#'   `"la multicolinealidad mediante el factor de inflación de la varianza
#'   (VIF < 10)"`.
#' @param perdidos Cómo se trataron los datos perdidos, por ejemplo
#'   `"un análisis de casos completos"`. Solo se pide si las tablas tienen
#'   datos perdidos.
#' @param diseno Diseño muestral, si corresponde, por ejemplo `"el diseño
#'   muestral complejo de la ENAHO (factores de expansión, conglomerados y
#'   estratos)"`. Si se omite, no se menciona.
#' @param ide Entorno de trabajo, por ejemplo `"RStudio"`. Si se omite, no se
#'   menciona.
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#'
#' @return Un objeto de clase `metodos_redactar` con las secciones del
#'   apartado. Se imprime como texto y se puede pasar a [exportar_word()].
#' @export
#' @examplesIf requireNamespace("gtsummary", quietly = TRUE)
#' tabla_1 <- gtsummary::tbl_summary(data = gestantes, include = c(edad, zona))
#' tabla_2 <- gtsummary::add_p(
#'   gtsummary::tbl_summary(data = gestantes, by = grupo,
#'                          include = c(edad, anemia))
#' )
#' redactar_metodos(tabla_1, tabla_2,
#'                  normalidad = "la prueba de Shapiro-Wilk",
#'                  ide = "RStudio")
redactar_metodos <- function(..., normalidad = NULL, seleccion = NULL,
                             supuestos = NULL, perdidos = NULL, diseno = NULL,
                             ide = NULL, alfa = 0.05, idioma = c("es", "en")) {
  idioma <- match.arg(idioma)
  tablas <- list(...)
  if (length(tablas) == 0) {
    stop("Pasa al menos una tabla de gtsummary.", call. = FALSE)
  }
  if (!all(vapply(tablas, inherits, logical(1), what = "gtsummary"))) {
    stop("redactar_metodos() solo acepta tablas de gtsummary.", call. = FALSE)
  }

  resumenes   <- tablas_resumen(tablas)
  regresiones <- Filter(es_tabla_regresion, tablas)
  bivariadas  <- Filter(function(t) "test_name" %in% names(t$table_body), resumenes)

  secciones <- list(
    list(titulo = NULL,
         texto  = metodos_software(tablas, resumenes, perdidos, diseno, ide,
                                   idioma))
  )
  if (length(resumenes) > 0) {
    secciones <- c(secciones, list(list(
      titulo = if (idioma == "es") "An\u00e1lisis descriptivo" else "Descriptive analysis",
      texto  = metodos_descriptivo(resumenes, normalidad, idioma)
    )))
  }
  if (length(bivariadas) > 0) {
    secciones <- c(secciones, list(list(
      titulo = if (idioma == "es") "An\u00e1lisis bivariado" else "Bivariate analysis",
      texto  = metodos_bivariado(bivariadas, idioma)
    )))
  }
  if (length(regresiones) > 0) {
    secciones <- c(secciones, list(list(
      titulo = if (idioma == "es") "Modelo de regresi\u00f3n" else "Regression model",
      texto  = metodos_regresion(regresiones, seleccion, supuestos, idioma)
    )))
  }

  if (length(bivariadas) > 0 || length(regresiones) > 0) {
    ultima <- length(secciones)
    secciones[[ultima]]$texto <- paste(secciones[[ultima]]$texto,
                                       frase_significancia(alfa, idioma))
  }

  structure(list(secciones = secciones), class = "metodos_redactar")
}

#' @export
print.metodos_redactar <- function(x, ...) {
  for (seccion in x$secciones) {
    if (!is.null(seccion$titulo)) cat(seccion$titulo, "\n\n", sep = "")
    cat(strwrap(seccion$texto), sep = "\n")
    cat("\n")
  }
  invisible(x)
}

#' @export
as.character.metodos_redactar <- function(x, ...) {
  vapply(x$secciones, function(s) {
    if (is.null(s$titulo)) s$texto else paste0(s$titulo, "\n\n", s$texto)
  }, character(1))
}

#' Espacio para completar: `[COMPLETAR: ...]`
#' @noRd
completar <- function(texto, idioma) {
  if (idioma == "es") {
    paste0("[COMPLETAR: ", texto, "]")
  } else {
    paste0("[TO COMPLETE: ", texto, "]")
  }
}

#' ¿Es una tabla de regresión?
#' @noRd
es_tabla_regresion <- function(tabla) {
  if (inherits(tabla, c("tbl_regression", "tbl_uvregression"))) {
    return(TRUE)
  }
  inherits(tabla, "tbl_merge") &&
    all(vapply(tabla$tbls, inherits, logical(1),
               what = c("tbl_regression", "tbl_uvregression")))
}

#' Tablas tbl_summary(), sacando las que están dentro de tbl_stack()
#' @noRd
tablas_resumen <- function(tablas) {
  salida <- list()
  for (tabla in tablas) {
    if (inherits(tabla, "tbl_summary")) {
      salida <- c(salida, list(tabla))
    } else if (inherits(tabla, "tbl_stack")) {
      salida <- c(salida, tablas_resumen(tabla$tbls))
    }
  }
  salida
}

#' Primer párrafo: software, entorno, diseño y datos perdidos
#' @noRd
metodos_software <- function(tablas, resumenes, perdidos, diseno, ide, idioma) {
  version_r <- paste(R.version$major, R.version$minor, sep = ".")
  anio_r    <- R.version$year
  version_gt <- as.character(utils::packageVersion("gtsummary"))

  if (idioma == "es") {
    texto <- paste0("Los datos se analizaron con R versi\u00f3n ", version_r,
                    " (R Core Team, ", anio_r, ")",
                    if (!is.null(ide)) paste0(", utilizando ", ide), ". ",
                    "Las tablas se elaboraron con el paquete gtsummary ",
                    "(versi\u00f3n ", version_gt, ").")
    if (!is.null(diseno)) {
      texto <- paste0(texto, " Los an\u00e1lisis consideraron ", diseno, ".")
    }
  } else {
    texto <- paste0("Data were analyzed with R version ", version_r,
                    " (R Core Team, ", anio_r, ")",
                    if (!is.null(ide)) paste0(", using ", ide), ". ",
                    "Tables were produced with the gtsummary package ",
                    "(version ", version_gt, ").")
    if (!is.null(diseno)) {
      texto <- paste0(texto, " The analyses accounted for ", diseno, ".")
    }
  }

  if (hay_perdidos(resumenes)) {
    detalle <- if (!is.null(perdidos)) {
      perdidos
    } else if (idioma == "es") {
      completar("c\u00f3mo se trataron los datos perdidos, por ejemplo, un an\u00e1lisis de casos completos", idioma)
    } else {
      completar("how missing data were handled, for example, a complete-case analysis", idioma)
    }
    texto <- paste0(texto, if (idioma == "es") {
      paste0(" Los datos perdidos se manejaron mediante ", detalle, ".")
    } else {
      paste0(" Missing data were handled through ", detalle, ".")
    })
  }
  texto
}

#' ¿Alguna tabla descriptiva tiene datos perdidos?
#' @noRd
hay_perdidos <- function(resumenes) {
  for (tabla in resumenes) {
    ard <- as.data.frame(gtsummary::gather_ard(tabla)$tbl_summary)
    n_miss <- unlist(ard$stat[ard$stat_name == "N_miss"])
    if (any(n_miss > 0, na.rm = TRUE)) return(TRUE)
  }
  FALSE
}

#' Párrafo del análisis descriptivo
#' @noRd
metodos_descriptivo <- function(resumenes, normalidad, idioma) {
  tipos <- unique(unlist(lapply(resumenes, function(t) t$table_body$var_type)))
  hay_categoricas <- any(tipos %in% c("categorical", "dichotomous"))
  hay_numericas   <- any(tipos %in% c("continuous", "continuous2"))

  estadisticos <- unique(unlist(lapply(resumenes, function(t) {
    ard <- as.data.frame(gtsummary::gather_ard(t)$tbl_summary)
    ard$stat_name[ard$context == "summary"]
  })))
  usa_media   <- "mean" %in% estadisticos
  usa_mediana <- "median" %in% estadisticos

  if (idioma == "es") {
    resumen_num <- if (usa_media && usa_mediana) {
      paste0("media y desviaci\u00f3n est\u00e1ndar o mediana y rango ",
             "intercuart\u00edlico (Q1-Q3), seg\u00fan la distribuci\u00f3n de ",
             "cada variable")
    } else if (usa_media) {
      "media y desviaci\u00f3n est\u00e1ndar"
    } else {
      "mediana y rango intercuart\u00edlico (Q1-Q3)"
    }
    partes <- c(
      if (hay_categoricas) "las variables categ\u00f3ricas se presentaron mediante frecuencias absolutas y relativas",
      if (hay_numericas) paste0("las variables num\u00e9ricas mediante ", resumen_num)
    )
    texto <- paste0(toupper(substr(partes[1], 1, 1)), substring(partes[1], 2))
    if (length(partes) == 2) texto <- paste0(texto, ", y ", partes[2])
    texto <- paste0(texto, ".")
    if (hay_numericas) {
      detalle <- if (!is.null(normalidad)) {
        normalidad
      } else {
        completar("m\u00e9todo, por ejemplo, la prueba de Shapiro-Wilk e histogramas", idioma)
      }
      texto <- paste0(texto, " La normalidad de las variables num\u00e9ricas se ",
                      "evalu\u00f3 mediante ", detalle, ".")
    }
  } else {
    resumen_num <- if (usa_media && usa_mediana) {
      "mean and standard deviation or median and interquartile range (Q1-Q3), according to the distribution of each variable"
    } else if (usa_media) {
      "mean and standard deviation"
    } else {
      "median and interquartile range (Q1-Q3)"
    }
    partes <- c(
      if (hay_categoricas) "categorical variables were described with absolute and relative frequencies",
      if (hay_numericas) paste0("numerical variables with ", resumen_num)
    )
    texto <- paste0(toupper(substr(partes[1], 1, 1)), substring(partes[1], 2))
    if (length(partes) == 2) texto <- paste0(texto, ", and ", partes[2])
    texto <- paste0(texto, ".")
    if (hay_numericas) {
      detalle <- if (!is.null(normalidad)) {
        normalidad
      } else {
        completar("method, for example, the Shapiro-Wilk test and histograms", idioma)
      }
      texto <- paste0(texto, " Normality of numerical variables was assessed with ",
                      detalle, ".")
    }
  }
  texto
}

#' Nombre de una prueba de add_p() para el apartado de métodos
#' @noRd
prueba_metodos <- function(test_name, idioma) {
  es <- c(chisq.test = "la prueba de chi cuadrado de Pearson",
          chisq.test.no.correct = "la prueba de chi cuadrado de Pearson",
          fisher.test = "la prueba exacta de Fisher",
          kruskal.test = "la prueba de Kruskal-Wallis",
          wilcox.test = "la prueba U de Mann-Whitney",
          t.test = "la prueba t de Student",
          aov = "el an\u00e1lisis de varianza (ANOVA)",
          oneway.test = "el ANOVA de Welch")
  en <- c(chisq.test = "Pearson's chi-square test",
          chisq.test.no.correct = "Pearson's chi-square test",
          fisher.test = "Fisher's exact test",
          kruskal.test = "the Kruskal-Wallis test",
          wilcox.test = "the Mann-Whitney U test",
          t.test = "Student's t test",
          aov = "analysis of variance (ANOVA)",
          oneway.test = "Welch's ANOVA")
  nombres <- if (idioma == "es") es else en
  ifelse(test_name %in% names(nombres), nombres[test_name], test_name)
}

#' Une pruebas con "o": "la prueba de chi cuadrado o la prueba exacta de Fisher"
#' @noRd
lista_pruebas <- function(pruebas, idioma) {
  pruebas <- unique(pruebas)
  conector <- if (idioma == "es") " o " else " or "
  if (length(pruebas) == 1) return(pruebas)
  paste0(paste(pruebas[-length(pruebas)], collapse = ", "), conector,
         pruebas[length(pruebas)])
}

#' Párrafo del análisis bivariado
#' @noRd
metodos_bivariado <- function(bivariadas, idioma) {
  filas <- do.call(rbind, lapply(bivariadas, function(t) {
    cuerpo <- t$table_body
    cuerpo <- cuerpo[!is.na(cuerpo$test_name) & cuerpo$row_type == "label", ]
    data.frame(tipo = cuerpo$var_type, prueba = cuerpo$test_name)
  }))
  categoricas <- prueba_metodos(filas$prueba[filas$tipo %in% c("categorical", "dichotomous")], idioma)
  numericas   <- prueba_metodos(filas$prueba[filas$tipo %in% c("continuous", "continuous2")], idioma)

  if (idioma == "es") {
    partes <- c(
      if (length(categoricas) > 0) paste0("las variables categ\u00f3ricas se compararon entre grupos mediante ", lista_pruebas(categoricas, idioma)),
      if (length(numericas) > 0) paste0(if (length(categoricas) > 0) "las variables num\u00e9ricas, mediante " else "las variables num\u00e9ricas se compararon entre grupos mediante ", lista_pruebas(numericas, idioma))
    )
    texto <- paste(partes, collapse = ", y ")
    paste0(toupper(substr(texto, 1, 1)), substring(texto, 2), ".")
  } else {
    partes <- c(
      if (length(categoricas) > 0) paste0("categorical variables were compared between groups with ", lista_pruebas(categoricas, idioma)),
      if (length(numericas) > 0) paste0("numerical variables with ", lista_pruebas(numericas, idioma))
    )
    texto <- paste(partes, collapse = ", and ")
    paste0(toupper(substr(texto, 1, 1)), substring(texto, 2), ".")
  }
}

#' Párrafo del modelo de regresión
#' @noRd
metodos_regresion <- function(regresiones, seleccion, supuestos, idioma) {
  modelos <- list()
  crudo_ajustado <- FALSE
  estratos <- NULL
  robusta <- FALSE
  for (tabla in regresiones) {
    partes <- if (inherits(tabla, "tbl_merge")) tabla$tbls else list(tabla)
    if (inherits(tabla, "tbl_merge")) {
      if (any(vapply(partes, inherits, logical(1), what = "tbl_uvregression"))) {
        crudo_ajustado <- TRUE
      } else {
        estratos <- c(estratos, nombres_estratos(tabla))
      }
    }
    if (inherits(tabla, "tbl_uvregression")) crudo_ajustado <- TRUE
    for (parte in partes) {
      if (es_robusta(parte)) robusta <- TRUE
      if (inherits(parte, "tbl_regression")) {
        modelos <- c(modelos, list(parte))
      }
    }
  }
  solo_crudo <- length(modelos) == 0
  if (solo_crudo) {
    crudos <- Filter(function(t) inherits(t, "tbl_uvregression"),
                     unlist(lapply(regresiones, function(t) {
                       if (inherits(t, "tbl_merge")) t$tbls else list(t)
                     }), recursive = FALSE))
    modelos <- list(crudos[[1]]$tbls[[1]])
    if (es_robusta(crudos[[1]])) robusta <- TRUE
  }

  ajustado <- modelos[[1]]
  tipo     <- tipo_modelo(ajustado$inputs$x)
  nivel <- ajustado$inputs$conf.level
  nivel <- if (is.null(nivel) || is.na(nivel)) 95 else 100 * nivel
  variables <- unique(ajustado$table_body$var_label[ajustado$table_body$row_type == "label"])
  variables <- minuscula_inicial(variables)

  if (idioma == "es") {
    medida <- switch(tipo, logistica = "odds ratios (OR)",
                     poisson = "razones de prevalencia (RP)",
                     lineal = "coeficientes de regresi\u00f3n (\u03b2)",
                     cox = "hazard ratios (HR)")
    sigla  <- switch(tipo, logistica = "las OR", poisson = "las RP",
                     lineal = "los coeficientes \u03b2", cox = "los HR")
    metodo <- if (tipo == "cox") {
      "regresi\u00f3n de riesgos proporcionales de Cox"
    } else {
      nombre_modelo(tipo, idioma)
    }
    if (robusta) {
      metodo <- paste(metodo, if (tipo == "lineal") "con errores est\u00e1ndar robustos" else "con varianza robusta")
    }
    texto <- paste0("Se estimaron ", medida, " mediante ", metodo)
    if (crudo_ajustado && !solo_crudo) texto <- paste0(texto, ", en an\u00e1lisis crudo y ajustado")
    if (!is.null(estratos)) {
      texto <- paste0(texto, ", en modelos estratificados (", lista_texto(estratos, idioma), ")")
    }
    if (solo_crudo) {
      texto <- paste0(texto, ", en an\u00e1lisis crudo.")
    } else {
      texto <- paste0(texto, ". El modelo ajustado incluy\u00f3 ",
                      lista_texto(variables, idioma), ".")
      texto <- paste0(texto, " Las variables del modelo se seleccionaron seg\u00fan ",
                      if (!is.null(seleccion)) seleccion else completar("criterio, por ejemplo, criterio epidemiol\u00f3gico o un valor p menor de 0,20 en el an\u00e1lisis crudo", idioma),
                      ".")
    }
    ejemplo_supuestos <- if (tipo == "lineal") {
      "supuestos del modelo, por ejemplo, la normalidad y homocedasticidad de los residuos y la multicolinealidad"
    } else if (tipo == "cox") {
      "supuestos del modelo, por ejemplo, el supuesto de riesgos proporcionales mediante los residuos de Schoenfeld"
    } else {
      "supuestos del modelo, por ejemplo, la multicolinealidad mediante el factor de inflaci\u00f3n de la varianza"
    }
    texto <- paste0(texto, " Se evalu\u00f3 ",
                    if (!is.null(supuestos)) supuestos else completar(ejemplo_supuestos, idioma),
                    ".")
    texto <- paste0(texto, " Se reportaron ", sigla,
                    " con sus intervalos de confianza al ", nivel,
                    "% (IC", nivel, "%).")
  } else {
    medida <- switch(tipo, logistica = "odds ratios (OR)",
                     poisson = "prevalence ratios (PR)",
                     lineal = "regression coefficients (\u03b2)",
                     cox = "hazard ratios (HR)")
    sigla  <- switch(tipo, logistica = "ORs", poisson = "PRs",
                     lineal = "\u03b2 coefficients", cox = "HRs")
    metodo <- if (tipo == "cox") {
      "Cox proportional hazards regression"
    } else {
      nombre_modelo(tipo, idioma)
    }
    if (robusta) {
      metodo <- paste(metodo, if (tipo == "lineal") "with robust standard errors" else "with robust variance")
    }
    texto <- paste0(toupper(substr(medida, 1, 1)), substring(medida, 2),
                    " were estimated with ", metodo)
    if (crudo_ajustado && !solo_crudo) texto <- paste0(texto, ", in crude and adjusted analyses")
    if (!is.null(estratos)) {
      texto <- paste0(texto, ", in stratified models (", lista_texto(estratos, idioma), ")")
    }
    if (solo_crudo) {
      texto <- paste0(texto, ", in crude analyses.")
    } else {
      texto <- paste0(texto, ". The adjusted model included ",
                      lista_texto(variables, idioma), ".")
      texto <- paste0(texto, " Variables were selected based on ",
                      if (!is.null(seleccion)) seleccion else completar("criterion, for example, epidemiological criteria or p < 0.20 in the crude analysis", idioma),
                      ".")
    }
    ejemplo_supuestos <- if (tipo == "lineal") {
      "model assumptions, for example, normality and homoscedasticity of residuals and multicollinearity"
    } else if (tipo == "cox") {
      "model assumptions, for example, the proportional hazards assumption with Schoenfeld residuals"
    } else {
      "model assumptions, for example, multicollinearity with the variance inflation factor"
    }
    texto <- paste0(texto, " We assessed ",
                    if (!is.null(supuestos)) supuestos else completar(ejemplo_supuestos, idioma),
                    ".")
    texto <- paste0(texto, " ", sigla, " are reported with their ", nivel,
                    "% confidence intervals (", nivel, "% CI).")
  }
  texto
}

#' ¿La tabla se hizo con varianza robusta (tidy_robust o vcov)?
#' @noRd
es_robusta <- function(tabla) {
  if (inherits(tabla$inputs$x, "svyglm")) return(TRUE)
  if (inherits(tabla$inputs$x, "coxph") && !is.null(tabla$inputs$x$naive.var)) return(TRUE)
  funcion <- tabla$inputs$tidy_fun
  if (is.null(funcion)) return(FALSE)
  codigo <- paste(deparse(funcion), collapse = " ")
  grepl("tidy_robust|vcov", codigo)
}

#' "En todos los análisis se consideró un nivel de significancia de 0,05."
#' @noRd
frase_significancia <- function(alfa, idioma) {
  if (idioma == "es") {
    paste0("En todos los an\u00e1lisis se consider\u00f3 un nivel de ",
           "significancia de ", formatear_numero(alfa, 2, idioma), ".")
  } else {
    paste0("A significance level of ", formatear_numero(alfa, 2, idioma),
           " was used in all analyses.")
  }
}
