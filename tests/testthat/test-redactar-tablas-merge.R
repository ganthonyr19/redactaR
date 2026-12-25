datos_merge <- gestantes
datos_merge$an <- as.integer(datos_merge$anemia != "No")

tabla_crudo_ajustado <- function() {
  robusta <- function(x, ...) gtsummary::tidy_robust(x, vcov = "HC0", ...)
  crudo <- gtsummary::tbl_uvregression(
    datos_merge, y = an,
    include = c(grupo, zona, nivel_educativo, edad_gestacional, edad),
    method = glm, method.args = list(family = poisson),
    exponentiate = TRUE, tidy_fun = robusta
  )
  ajustado <- gtsummary::tbl_regression(
    glm(an ~ grupo + zona + nivel_educativo + edad_gestacional + edad,
        family = poisson, data = datos_merge),
    exponentiate = TRUE, tidy_fun = robusta
  )
  gtsummary::tbl_merge(list(crudo, ajustado))
}

test_that("redacta las medidas crudas y ajustadas de las variables principales", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  skip_if_not_installed("parameters")
  skip_if_not(l10n_info()$`UTF-8`)
  texto <- redactar(tabla_crudo_ajustado(), desenlace = "anemia", numero = 5,
                    medida = c("RPcr", "RPaj"))

  expect_match(texto, "^La tabla 5 presenta los modelos de regresi\u00f3n de Poisson crudo y ajustado para anemia\\.")
  expect_match(texto, "entre grupo de estudio (intervenci\u00f3n frente a control) y anemia, tanto en el an\u00e1lisis crudo (RPcr = 0,52; IC95%: 0,39 a 0,68; p < 0,001) como en el ajustado (RPaj = 0,52; IC95%: 0,39 a 0,69; p < 0,001)", fixed = TRUE)
  expect_match(texto, "entre edad gestacional y anemia en el an\u00e1lisis crudo (RPcr = 1,02; IC95%: 0,998 a 1,033; p = 0,078), pero s\u00ed en el ajustado (RPaj = 1,02; IC95%: 1,004 a 1,036; p = 0,014)", fixed = TRUE)
  expect_false(grepl("nivel educativo", texto))
  expect_false(grepl("entre edad y", texto))
})

test_that("incluir = 'todas' y una sola medida", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  skip_if_not_installed("parameters")
  texto <- redactar(tabla_crudo_ajustado(), desenlace = "anemia", incluir = "todas")
  expect_match(texto, "ni en el an\u00e1lisis crudo (RPc = ", fixed = TRUE)
  expect_match(texto, "entre edad y anemia", fixed = TRUE)
})

test_that("rechaza otras combinaciones de tbl_merge()", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  m <- glm(an ~ grupo, family = poisson, data = datos_merge)
  t1 <- gtsummary::tbl_regression(m, exponentiate = TRUE)
  t2 <- gtsummary::tbl_summary(datos_merge[c("grupo", "an")], by = grupo)
  expect_error(redactar(gtsummary::tbl_merge(list(t1, t2), quiet = TRUE)), "estratificados")
})

test_that("la medida cruda y ajustada acepta uno o dos nombres", {
  est <- list(estimado = 1.5, inferior = 1.2, superior = 1.9, p = 0.001)
  expect_match(oracion_cruda_ajustada("x", "y", "OR", est, est, 95, 0.05, "es"),
               "(ORc = 1,50", fixed = TRUE)
  expect_match(oracion_cruda_ajustada("x", "y", c("ORcr", "ORaj"), est, est, 95, 0.05, "es"),
               "(ORaj = 1,50", fixed = TRUE)
})

# Filtra filas sin perder las etiquetas de las variables
filtrar <- function(datos, filas) {
  out <- datos[filas, ]
  for (v in names(datos)) attr(out[[v]], "label") <- attr(datos[[v]], "label")
  out
}

tabla_por_zona <- function() {
  robusta <- function(x, ...) gtsummary::tidy_robust(x, vcov = "HC0", ...)
  tablas <- lapply(c("Urbana", "Rural"), function(z) {
    gtsummary::tbl_regression(
      glm(an ~ grupo + edad_gestacional + nivel_educativo, family = poisson,
          data = filtrar(datos_merge, datos_merge$zona == z)),
      exponentiate = TRUE, tidy_fun = robusta
    )
  })
  gtsummary::tbl_merge(tablas, tab_spanner = c("Urbana", "Rural"))
}

test_that("redacta tablas estratificadas por variable y estrato", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  skip_if_not_installed("parameters")
  skip_if_not(l10n_info()$`UTF-8`)
  texto <- redactar(tabla_por_zona(), desenlace = "anemia", numero = 6,
                    estrato = "zona", medida = "RPaj")

  expect_match(texto, "^La tabla 6 presenta los modelos de regresi\u00f3n de Poisson para anemia, estratificados por zona\\.")
  expect_match(texto, "En cuanto a grupo de estudio, frente a control, la categor\u00eda intervenci\u00f3n se asoci\u00f3 con menor prevalencia de anemia en urbana y rural (RPaj = 0,56 en urbana y 0,49 en rural; p = 0,018 y p < 0,001, respectivamente)", fixed = TRUE)
  expect_match(texto, "se asoci\u00f3 con mayor prevalencia de anemia en rural (RPaj = 1,02; p = 0,021), pero no en urbana (RPaj = 1,02; p = 0,234)", fixed = TRUE)
  expect_false(grepl("nivel educativo", texto))
})

test_that("ic = TRUE e incluir = 'todas' en tablas estratificadas", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  skip_if_not_installed("parameters")
  skip_if_not(l10n_info()$`UTF-8`)
  texto <- redactar(tabla_por_zona(), desenlace = "anemia", ic = TRUE,
                    incluir = "todas")
  expect_match(texto, "RP = 0,56 [IC95%: 0,35 a 0,91] en urbana", fixed = TRUE)
  expect_match(texto, "[IC95%: 1,003 a 1,039]", fixed = TRUE)
  expect_match(texto, "la categor\u00eda secundaria no se asoci\u00f3 de forma estad\u00edsticamente significativa con anemia (RP = ", fixed = TRUE)
})

test_that("cifras_estratos resume valores p iguales y distintos", {
  v <- data.frame(estrato = c("a", "b", "c"), estimado = c(1.5, 1.4, 1.3),
                  inferior = 1.1, superior = 1.9, p = c(0.0001, 0.0002, 0.0003))
  expect_equal(cifras_estratos(v, "RP", FALSE, 95, "es"),
               "RP = 1,50 en a, 1,40 en b y 1,30 en c; p < 0,001 en todos")
  v$p <- c(0.01, 0.02, 0.03)
  expect_match(cifras_estratos(v, "RP", FALSE, 95, "es"),
               "p = 0,010, p = 0,020 y p = 0,030, respectivamente", fixed = TRUE)
  expect_equal(cifras_estratos(v[1, ], "RP", FALSE, 95, "es"), "RP = 1,50; p = 0,010")
})

test_that("tablas lineales: crudo y ajustado, y estratificadas", {
  skip_if_not_installed("gtsummary")
  skip_if_not_installed("broom.helpers")
  skip_if_not(l10n_info()$`UTF-8`)
  ajustado <- gtsummary::tbl_regression(
    lm(hemoglobina ~ grupo + zona + edad_gestacional, data = gestantes)
  )
  crudo <- gtsummary::tbl_uvregression(
    gestantes, y = hemoglobina, include = c(grupo, zona, edad_gestacional),
    method = lm
  )
  texto <- redactar(gtsummary::tbl_merge(list(crudo, ajustado)),
                    desenlace = "hemoglobina", medida = c("\u03b2c", "\u03b2a"))
  expect_match(texto, "modelos de regresi\u00f3n lineal crudo y ajustado para hemoglobina", fixed = TRUE)
  expect_match(texto, "(\u03b2c = 0,75; IC95%: 0,51 a 0,98; p < 0,001)", fixed = TRUE)

  por_zona <- lapply(c("Urbana", "Rural"), function(z) {
    gtsummary::tbl_regression(
      lm(hemoglobina ~ grupo + edad_gestacional,
         data = filtrar(gestantes, gestantes$zona == z))
    )
  })
  estratos <- redactar(gtsummary::tbl_merge(por_zona, tab_spanner = c("Urbana", "Rural")),
                       desenlace = "hemoglobina", estrato = "zona")
  expect_match(estratos, "se asoci\u00f3 con mayor valor de hemoglobina en urbana y rural (\u03b2 = 0,57 en urbana y 0,90 en rural", fixed = TRUE)
  expect_match(estratos, "se asoci\u00f3 con menor valor de hemoglobina en urbana y rural", fixed = TRUE)
})
