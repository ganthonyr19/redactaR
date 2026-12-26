#' Redactar un resultado estadístico
#'
#' Convierte el resultado de una prueba estadística en el párrafo de
#' resultados, en español o en inglés.
#'
#' @param x Objeto con el resultado de una prueba, por ejemplo el que
#'   devuelve `chisq.test()`.
#' @param ... Argumentos que dependen del tipo de prueba.
#'
#' @return Texto con el párrafo de resultados. En la consola se muestra como
#'   un párrafo, sin comillas; se puede usar como cualquier texto, por
#'   ejemplo con `paste()`, `cat()` o [exportar_word()].
#' @export
redactar <- function(x, ...) {
  texto <- redactar_metodo(x, ...)
  structure(texto, class = c("texto_redactar", "character"))
}

#' Elige el método de redactar() según la clase de `x`
#' @noRd
redactar_metodo <- function(x, ...) {
  UseMethod("redactar")
}

#' Mostrar un texto de redactar() como párrafo
#'
#' Muestra el texto sin comillas ni `[1]`, ajustado al ancho de la consola.
#'
#' @param x Texto creado con [redactar()].
#' @param ... No se usa.
#' @return `x`, de forma invisible.
#' @export
#' @keywords internal
print.texto_redactar <- function(x, ...) {
  parrafos <- vapply(unclass(x), function(p) {
    paste(strwrap(p, width = getOption("width", 80) - 2), collapse = "\n")
  }, character(1))
  cat(parrafos, sep = "\n\n")
  cat("\n")
  invisible(x)
}

#' @export
as.character.texto_redactar <- function(x, ...) {
  as.character(unclass(x))
}

#' @exportS3Method redactar default
redactar.default <- function(x, ...) {
  stop("redactaR todav\u00eda no sabe redactar objetos de clase ",
       paste(class(x), collapse = "/"), ".", call. = FALSE)
}

#' @rdname redactar
#' @param variables Para chi cuadrado, Fisher y correlaciones: vector con los
#'   nombres de las dos variables, por ejemplo `c("anemia", "sexo")`. Para la t de Student:
#'   nombre de la variable numérica, por ejemplo `"hemoglobina"`. Si se omite,
#'   se usa un texto general.
#' @param grupos Para las pruebas que comparan dos grupos o dos mediciones:
#'   vector con sus nombres, por ejemplo `c("mujeres", "hombres")` o
#'   `c("antes", "después")`. Si se omite, se toman de `muestras` o de los
#'   niveles del factor.
#' @param muestras Para la U de Mann-Whitney y las pruebas pareadas: lista
#'   con los dos vectores de datos, en el mismo orden que en la prueba, por
#'   ejemplo `list(varones = hb_v, mujeres = hb_m)` o
#'   `list(antes = hb_0, despues = hb_1)`. Se usa para redactar las medias (t
#'   pareada) o las medianas y el RIC (Mann-Whitney y Wilcoxon); si la lista
#'   tiene nombres, se usan como `grupos`.
#' @param alfa Nivel de significancia. Por defecto, 0,05.
#' @param idioma `"es"` o `"en"`.
#' @exportS3Method redactar htest
#' @examples
#' prueba <- chisq.test(matrix(c(30, 10, 15, 25), nrow = 2))
#' redactar(prueba, variables = c("anemia", "sexo"))
#' redactar(prueba, variables = c("anemia", "sex"), idioma = "en")
#'
#' fisher <- fisher.test(matrix(c(12, 3, 5, 10), nrow = 2))
#' redactar(fisher, variables = c("anemia", "sexo"))
#'
#' t_hb <- t.test(c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4),
#'                c(10.8, 11.2, 10.5, 11.9, 10.9, 11.1))
#' redactar(t_hb, variables = "hemoglobina", grupos = c("varones", "mujeres"))
#'
#' hb_v <- c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4)
#' hb_m <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
#' redactar(wilcox.test(hb_v, hb_m), variables = "hemoglobina",
#'          muestras = list(varones = hb_v, mujeres = hb_m))
#'
#' antes   <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
#' despues <- c(11.8, 12.5, 11.1, 12.7, 11.4, 12.3)
#' redactar(t.test(antes, despues, paired = TRUE), variables = "hemoglobina",
#'          muestras = list(antes = antes, despues = despues))
redactar.htest <- function(x, variables = NULL, grupos = NULL, muestras = NULL,
                           alfa = 0.05, idioma = c("es", "en"), ...) {
  idioma <- match.arg(idioma)

  if (grepl("Chi-squared", x$method, fixed = TRUE) ||
      grepl("Fisher's Exact Test", x$method, fixed = TRUE)) {
    redactar_asociacion(x, variables, alfa, idioma)
  } else if (grepl("Two Sample t-test", x$method, fixed = TRUE)) {
    redactar_t(x, variables, grupos, alfa, idioma)
  } else if (grepl("Paired t-test", x$method, fixed = TRUE)) {
    redactar_t_pareada(x, variables, grupos, muestras, alfa, idioma)
  } else if (grepl("Wilcoxon rank sum", x$method, fixed = TRUE) ||
             (grepl("Wilcoxon signed rank", x$method, fixed = TRUE) &&
              es_pareada(x))) {
    redactar_mw(x, variables, grupos, muestras, alfa, idioma)
  } else if (grepl("Kruskal-Wallis", x$method, fixed = TRUE)) {
    redactar_kw(x, variables, grupos, muestras, alfa, idioma)
  } else if (grepl("correlation", x$method, fixed = TRUE)) {
    redactar_cor(x, variables, alfa, idioma)
  } else {
    stop("Por ahora redactar() solo admite chi cuadrado, la prueba exacta ",
         "de Fisher, la t de Student (independiente o pareada), la U de ",
         "Mann-Whitney, la prueba de Wilcoxon pareada, Kruskal-Wallis y ",
         "las correlaciones de Pearson, Spearman y Kendall.",
         call. = FALSE)
  }
}

#' Redactar chi cuadrado o Fisher
#' @noRd
redactar_asociacion <- function(x, variables, alfa, idioma) {
  es_chi <- grepl("Chi-squared", x$method, fixed = TRUE)

  if (is.null(variables)) {
    vars <- if (idioma == "es") "las variables" else "the variables"
  } else {
    if (length(variables) != 2) {
      stop("`variables` debe tener dos nombres.", call. = FALSE)
    }
    vars <- paste(variables, collapse = if (idioma == "es") " y " else " and ")
  }

  sep <- if (idioma == "es") "; " else ", "
  p   <- formatear_p(x$p.value, idioma = idioma)

  if (es_chi) {
    chi <- formatear_numero(unname(x$statistic), 2, idioma)
    gl  <- unname(x$parameter)
    estadistico <- paste0("\u03c7\u00b2(", gl, ") = ", chi, sep, p)
  } else {
    nombre <- if (idioma == "es") "prueba exacta de Fisher" else "Fisher's exact test"
    if (!is.null(x$estimate)) {
      or    <- paste0("OR = ", formatear_numero(unname(x$estimate), 2, idioma))
      nivel <- round(100 * attr(x$conf.int, "conf.level"))
      ic    <- formatear_ic(x$conf.int[1], x$conf.int[2], nivel = nivel, idioma = idioma)
      estadistico <- paste0(nombre, sep, or, sep, ic, sep, p)
    } else {
      estadistico <- paste0(nombre, sep, p)
    }
  }

  inicio <- frase_inicio(x$p.value < alfa, "asociacion", idioma)
  entre  <- if (idioma == "es") " entre " else " between "
  paste0(inicio, entre, vars, " (", estadistico, ").")
}

#' Redactar la t de Student para dos muestras independientes
#' @noRd
redactar_t <- function(x, variables, grupos, alfa, idioma) {
  if (!is.null(variables) && length(variables) != 1) {
    stop("Para la t de Student, `variables` debe ser un solo nombre.", call. = FALSE)
  }

  medias <- unname(x$estimate)
  if (is.null(grupos)) {
    grupos <- sub("^mean in group ", "", names(x$estimate))
    if (any(grepl("^mean of ", grupos))) {
      grupos <- if (idioma == "es") c("el grupo 1", "el grupo 2") else c("group 1", "group 2")
    }
  } else if (length(grupos) != 2) {
    stop("`grupos` debe tener dos nombres.", call. = FALSE)
  }

  sep   <- if (idioma == "es") "; " else ", "
  gl    <- unname(x$parameter)
  gl    <- if (gl == round(gl)) as.character(gl) else formatear_numero(gl, 1, idioma)
  t_val <- formatear_numero(unname(x$statistic), 2, idioma)
  p     <- formatear_p(x$p.value, idioma = idioma)
  nivel <- round(100 * attr(x$conf.int, "conf.level"))
  ic    <- formatear_ic(x$conf.int[1], x$conf.int[2], nivel = nivel, idioma = idioma)
  m1    <- formatear_numero(medias[1], 2, idioma)
  m2    <- formatear_numero(medias[2], 2, idioma)
  dif   <- formatear_numero(medias[1] - medias[2], 2, idioma)

  if (idioma == "es") {
    medias_txt <- paste0("medias: ", m1, " frente a ", m2)
    dif_txt    <- paste0("diferencia = ", dif)
  } else {
    medias_txt <- paste0("means: ", m1, " vs. ", m2)
    dif_txt    <- paste0("difference = ", dif)
  }

  estadistico <- paste0(medias_txt, sep, dif_txt, sep, ic, sep,
                        "t(", gl, ") = ", t_val, sep, p)
  inicio <- frase_inicio(x$p.value < alfa, "diferencia", idioma)
  paste0(inicio, frase_grupos(variables, grupos, idioma), " (", estadistico, ").")
}

#' Frase inicial según significancia y tipo de resultado
#' @noRd
frase_inicio <- function(significativa, tipo, idioma) {
  if (idioma == "es") {
    objeto <- if (tipo == "asociacion") {
      "una asociaci\u00f3n estad\u00edsticamente significativa"
    } else {
      "una diferencia estad\u00edsticamente significativa"
    }
    paste(if (significativa) "Se encontr\u00f3" else "No se encontr\u00f3", objeto)
  } else {
    objeto <- if (tipo == "asociacion") "association" else "difference"
    if (significativa) {
      paste("A statistically significant", objeto, "was found")
    } else {
      paste("No statistically significant", objeto, "was found")
    }
  }
}


#' Redactar la U de Mann-Whitney o la prueba de Wilcoxon pareada
#' @noRd
redactar_mw <- function(x, variables, grupos, muestras, alfa, idioma) {
  if (!is.null(variables) && length(variables) != 1) {
    stop("Para esta prueba, `variables` debe ser un solo nombre.",
         call. = FALSE)
  }

  pareada <- grepl("signed rank", x$method, fixed = TRUE)
  grupos  <- elegir_grupos(grupos, muestras, pareada, idioma)

  sep   <- if (idioma == "es") "; " else ", "
  u     <- unname(x$statistic)
  u     <- if (u == round(u)) as.character(u) else formatear_numero(u, 1, idioma)
  p     <- formatear_p(x$p.value, idioma = idioma)
  letra <- if (pareada) "V" else "U"
  estadistico <- paste0(letra, " = ", u, sep, p)

  if (!is.null(muestras)) {
    validar_muestras(muestras)
    resumen <- vapply(muestras, mediana_ric, character(1), idioma = idioma)
    medianas_txt <- if (idioma == "es") {
      paste0("medianas: ", resumen[1], " frente a ", resumen[2])
    } else {
      paste0("medians: ", resumen[1], " vs. ", resumen[2])
    }
    estadistico <- paste0(medianas_txt, sep, estadistico)
  }

  inicio <- frase_inicio(x$p.value < alfa, "diferencia", idioma)
  paste0(inicio, frase_grupos(variables, grupos, idioma), " (", estadistico, ").")
}

#' Texto de variable y grupos comparados
#'
#' Arma " en hemoglobina entre varones y mujeres" (o su versión en inglés).
#' Admite dos o más grupos: " entre A, B y C".
#' @noRd
frase_grupos <- function(variables, grupos, idioma) {
  if (idioma == "es") {
    en_var <- if (is.null(variables)) "" else paste0(" en ", variables)
    paste0(en_var, " entre ", lista_texto(grupos, idioma))
  } else {
    en_var <- if (is.null(variables)) "" else paste0(" in ", variables)
    paste0(en_var, " between ", lista_texto(grupos, idioma))
  }
}

#' Unir elementos en una lista de texto
#'
#' `c("A", "B", "C")` se vuelve "A, B y C" en español y "A, B, and C" en
#' inglés. Con dos elementos: "A y B" / "A and B".
#' @noRd
lista_texto <- function(x, idioma) {
  n <- length(x)
  if (n == 1) {
    return(x)
  }
  conector <- if (idioma == "es") " y " else " and "
  if (n == 2) {
    return(paste0(x[1], conector, x[2]))
  }
  ultimo <- if (idioma == "es") " y " else ", and "
  paste0(paste(x[-n], collapse = ", "), ultimo, x[n])
}

#' Redactar la t de Student pareada
#' @noRd
redactar_t_pareada <- function(x, variables, grupos, muestras, alfa, idioma) {
  if (!is.null(variables) && length(variables) != 1) {
    stop("Para la t pareada, `variables` debe ser un solo nombre.", call. = FALSE)
  }
  grupos <- elegir_grupos(grupos, muestras, pareada = TRUE, idioma)

  sep   <- if (idioma == "es") "; " else ", "
  gl    <- unname(x$parameter)
  t_val <- formatear_numero(unname(x$statistic), 2, idioma)
  p     <- formatear_p(x$p.value, idioma = idioma)
  nivel <- round(100 * attr(x$conf.int, "conf.level"))
  ic    <- formatear_ic(x$conf.int[1], x$conf.int[2], nivel = nivel, idioma = idioma)
  dif   <- formatear_numero(unname(x$estimate), 2, idioma)
  dif_txt <- paste0(if (idioma == "es") "diferencia media = " else "mean difference = ", dif)

  estadistico <- paste0(dif_txt, sep, ic, sep, "t(", gl, ") = ", t_val, sep, p)

  if (!is.null(muestras)) {
    validar_muestras(muestras)
    m1 <- formatear_numero(mean(muestras[[1]], na.rm = TRUE), 2, idioma)
    m2 <- formatear_numero(mean(muestras[[2]], na.rm = TRUE), 2, idioma)
    medias_txt <- if (idioma == "es") {
      paste0("medias: ", m1, " frente a ", m2)
    } else {
      paste0("means: ", m1, " vs. ", m2)
    }
    estadistico <- paste0(medias_txt, sep, estadistico)
  }

  inicio <- frase_inicio(x$p.value < alfa, "diferencia", idioma)
  paste0(inicio, frase_grupos(variables, grupos, idioma), " (", estadistico, ").")
}

#' Saber si una prueba de Wilcoxon de rangos con signo es pareada
#'
#' La versión de una muestra (`wilcox.test(x, mu = 0)`) tiene el mismo
#' nombre de método; la pareada compara dos vectores ("a and b") o usa
#' `Pair(a, b)` en la fórmula.
#' @noRd
es_pareada <- function(x) {
  grepl(" and ", x$data.name, fixed = TRUE) || grepl("^Pair\\(", x$data.name)
}

#' Elegir los nombres de los grupos o mediciones
#'
#' Usa `grupos` si se dieron; si no, los nombres de `muestras`; si tampoco,
#' un texto por defecto. `k` es el número de grupos (2 por defecto).
#' @noRd
elegir_grupos <- function(grupos, muestras, pareada, idioma, k = 2) {
  if (!is.null(grupos)) {
    if (length(grupos) != k) {
      stop("`grupos` debe tener ", k, " nombres.", call. = FALSE)
    }
    return(grupos)
  }
  if (!is.null(muestras) && !is.null(names(muestras))) {
    return(names(muestras))
  }
  if (pareada) {
    if (idioma == "es") {
      c("la primera medici\u00f3n", "la segunda medici\u00f3n")
    } else {
      c("the first measurement", "the second measurement")
    }
  } else {
    if (idioma == "es") paste("el grupo", seq_len(k)) else paste("group", seq_len(k))
  }
}

#' Validar el argumento muestras
#'
#' Debe ser una lista de `k` vectores numéricos (2 por defecto).
#' @noRd
validar_muestras <- function(muestras, k = 2) {
  if (!is.list(muestras) || length(muestras) != k ||
      !all(vapply(muestras, is.numeric, logical(1)))) {
    stop("`muestras` debe ser una lista con ", k, " vectores num\u00e9ricos.",
         call. = FALSE)
  }
  invisible(TRUE)
}

#' Resumir un vector como mediana y rango intercuartílico (P25 a P75)
#' @noRd
mediana_ric <- function(v, idioma) {
  q   <- stats::quantile(v, c(0.5, 0.25, 0.75), na.rm = TRUE, names = FALSE)
  ric <- if (idioma == "es") "RIC" else "IQR"
  paste0(formatear_numero(q[1], 2, idioma), " [", ric, ": ",
         formatear_numero(q[2], 2, idioma),
         if (idioma == "es") " a " else " to ",
         formatear_numero(q[3], 2, idioma), "]")
}
