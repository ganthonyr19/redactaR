#' Redactar comparaciones post hoc de Tukey
#'
#' Redacta el resultado de `TukeyHSD()` sobre un ANOVA de un factor: qué
#' pares de grupos difieren, con la diferencia de medias, su intervalo de
#' confianza y el valor p ajustado.
#'
#' @param x Objeto creado con `TukeyHSD()` sobre un modelo `aov()` de un
#'   factor.
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @param ... No se usa.
#'
#' @return Texto con el párrafo de las comparaciones.
#' @exportS3Method redactar TukeyHSD
#' @examples
#' datos <- data.frame(
#'   hb   = c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1,
#'            12.1, 11.5, 13.2, 12.8, 11.9, 12.4,
#'            13.0, 13.6, 12.9, 14.1, 13.4, 13.8),
#'   edad = factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
#' )
#' redactar(TukeyHSD(aov(hb ~ edad, data = datos)))
redactar.TukeyHSD <- function(x, alfa = 0.05, idioma = c("es", "en"), ...) {
  idioma <- match.arg(idioma)
  if (length(x) != 1) {
    stop("Por ahora redactar() solo admite Tukey para un factor.", call. = FALSE)
  }

  tabla <- x[[1]]
  pares <- separar_pares(rownames(tabla))
  nivel <- round(100 * attr(x, "conf.level"))
  sep   <- if (idioma == "es") "; " else ", "
  palabra <- if (idioma == "es") "diferencia = " else "difference = "

  estadisticos <- paste0(
    palabra, formatear_numero(tabla[, "diff"], 2, idioma), sep,
    formatear_ic(tabla[, "lwr"], tabla[, "upr"], nivel = nivel, idioma = idioma),
    sep, formatear_p(tabla[, "p adj"], idioma = idioma)
  )

  intro <- if (idioma == "es") {
    "Las comparaciones post hoc de Tukey"
  } else {
    "Tukey's post hoc comparisons"
  }
  redactar_comparaciones(intro, pares, estadisticos, tabla[, "p adj"] < alfa,
                         idioma)
}

#' Redactar comparaciones por pares
#'
#' Redacta el resultado de `pairwise.wilcox.test()` o `pairwise.t.test()`:
#' qué pares de grupos difieren, con el valor p ajustado por comparaciones
#' múltiples. Sirve como análisis post hoc de Kruskal-Wallis o de un ANOVA.
#'
#' @param x Objeto creado con `pairwise.wilcox.test()` o `pairwise.t.test()`.
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @param ... No se usa.
#'
#' @return Texto con el párrafo de las comparaciones.
#' @exportS3Method redactar pairwise.htest
#' @examples
#' hb   <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1,
#'          12.1, 11.5, 13.2, 12.8, 11.9, 12.4,
#'          13.0, 13.6, 12.9, 14.1, 13.4, 13.8)
#' edad <- factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
#' redactar(pairwise.wilcox.test(hb, edad))
redactar.pairwise.htest <- function(x, alfa = 0.05, idioma = c("es", "en"), ...) {
  idioma <- match.arg(idioma)

  prueba <- if (grepl("Wilcoxon", x$method, fixed = TRUE)) {
    if (idioma == "es") "la U de Mann-Whitney" else "Mann-Whitney U tests"
  } else if (grepl("t tests", x$method, fixed = TRUE)) {
    if (idioma == "es") "la t de Student" else "t tests"
  } else {
    stop("Por ahora redactar() solo admite pairwise.wilcox.test() y ",
         "pairwise.t.test().", call. = FALSE)
  }

  ajuste <- nombre_ajuste(x$p.adjust.method, idioma)

  matriz <- x$p.value
  filas  <- rownames(matriz)[row(matriz)]
  cols   <- colnames(matriz)[col(matriz)]
  usar   <- !is.na(matriz)
  pares  <- cbind(filas[usar], cols[usar])
  p      <- matriz[usar]

  intro <- if (idioma == "es") {
    paste0("Las comparaciones por pares con ", prueba, " (", ajuste, ")")
  } else {
    paste0("Pairwise ", prueba, " (", ajuste, ")")
  }
  redactar_comparaciones(intro, pares, formatear_p(p, idioma = idioma),
                         p < alfa, idioma)
}

#' Armar el párrafo de comparaciones múltiples
#'
#' `pares` es una matriz de dos columnas con los grupos de cada comparación.
#' @noRd
redactar_comparaciones <- function(intro, pares, estadisticos, significativas,
                                   idioma) {
  entre   <- if (idioma == "es") "entre " else "between "
  y       <- if (idioma == "es") " y " else " and "
  items   <- paste0(entre, pares[, 1], y, pares[, 2], " (", estadisticos, ")")
  sig     <- items[significativas]
  no_sig  <- items[!significativas]

  if (length(sig) == 0) {
    if (idioma == "es") {
      return(paste0(intro, " no mostraron diferencias estad\u00edsticamente ",
                    "significativas ", lista_texto(no_sig, idioma), "."))
    }
    return(paste0(intro, " showed no statistically significant differences ",
                  lista_texto(no_sig, idioma), "."))
  }

  texto <- if (idioma == "es") {
    paste0(intro, " mostraron diferencias estad\u00edsticamente significativas ",
           lista_texto(sig, idioma), ".")
  } else {
    paste0(intro, " showed statistically significant differences ",
           lista_texto(sig, idioma), ".")
  }
  if (length(no_sig) > 0) {
    texto <- if (idioma == "es") {
      paste0(texto, " No se encontraron diferencias estad\u00edsticamente ",
             "significativas ", lista_texto(no_sig, idioma), ".")
    } else {
      paste0(texto, " No statistically significant differences were found ",
             lista_texto(no_sig, idioma), ".")
    }
  }
  texto
}

#' Separar los nombres de pares de Tukey ("b-a") en dos columnas
#'
#' Los nombres de los grupos pueden tener guiones, así que no basta con
#' cortar en el guion. Tukey ordena las filas como combinaciones: las primeras
#' k - 1 terminan todas en "-" seguido del primer nivel. Con eso se recupera
#' el primer nivel y, a partir de él, todos los demás.
#' @noRd
separar_pares <- function(nombres) {
  m <- length(nombres)
  k <- (1 + sqrt(1 + 8 * m)) / 2
  primeras <- nombres[seq_len(k - 1)]

  posiciones <- gregexpr("-", primeras[1], fixed = TRUE)[[1]]
  primer_nivel <- NULL
  for (pos in posiciones) {
    candidato <- substring(primeras[1], pos + 1)
    if (all(endsWith(primeras, paste0("-", candidato)))) {
      primer_nivel <- candidato
      break
    }
  }
  if (is.null(primer_nivel)) {
    stop("No se pudieron identificar los grupos de las comparaciones.",
         call. = FALSE)
  }

  otros   <- substr(primeras, 1, nchar(primeras) - nchar(primer_nivel) - 1)
  niveles <- c(primer_nivel, otros)
  combinaciones <- utils::combn(k, 2)
  cbind(niveles[combinaciones[2, ]], niveles[combinaciones[1, ]])
}

#' Nombre del método de ajuste de p para el texto
#' @noRd
nombre_ajuste <- function(metodo, idioma) {
  nombres <- c(holm = "Holm", hochberg = "Hochberg", hommel = "Hommel",
               bonferroni = "Bonferroni", BH = "Benjamini-Hochberg",
               fdr = "Benjamini-Hochberg", BY = "Benjamini-Yekutieli")
  if (metodo == "none") {
    return(if (idioma == "es") "sin correcci\u00f3n" else "no correction")
  }
  nombre <- if (metodo %in% names(nombres)) nombres[[metodo]] else metodo
  if (idioma == "es") paste("correcci\u00f3n de", nombre) else paste(nombre, "correction")
}
