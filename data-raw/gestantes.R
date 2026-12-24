# Código que crea el conjunto de datos `gestantes`
#
# Datos SIMULADOS de un estudio de anemia en gestantes atendidas en
# establecimientos de salud de primer nivel. No corresponden a personas
# reales. Sirven para los ejemplos de redactaR.

set.seed(2026)
n <- 300

grupo <- factor(rep(c("Control", "Intervenci\u00f3n"), each = n / 2),
                levels = c("Control", "Intervenci\u00f3n"))

edad <- round(pmin(pmax(rnorm(n, mean = 26, sd = 6), 15), 45))

zona <- factor(sample(c("Urbana", "Rural"), n, replace = TRUE,
                      prob = c(0.55, 0.45)),
               levels = c("Urbana", "Rural"))

nivel_educativo <- factor(
  ifelse(zona == "Rural",
         sample(c("Primaria", "Secundaria", "Superior"), n, replace = TRUE,
                prob = c(0.40, 0.48, 0.12)),
         sample(c("Primaria", "Secundaria", "Superior"), n, replace = TRUE,
                prob = c(0.15, 0.55, 0.30))),
  levels = c("Primaria", "Secundaria", "Superior")
)

edad_gestacional <- round(runif(n, min = 12, max = 38))

# Hemoglobina (g/dL): mayor con la intervención, menor en zona rural
hemoglobina <- round(
  11.1 + 0.6 * (grupo == "Intervenci\u00f3n") - 0.4 * (zona == "Rural") -
    0.015 * (edad_gestacional - 25) + rnorm(n, sd = 1.0),
  1
)

anemia <- factor(ifelse(hemoglobina < 11, "S\u00ed", "No"),
                 levels = c("No", "S\u00ed"))

# Bajo peso al nacer: más frecuente con anemia y en zona rural
prob_bpn <- 0.07 * ifelse(anemia == "S\u00ed", 2.5, 1) *
  ifelse(zona == "Rural", 1.4, 1)
bajo_peso <- factor(ifelse(runif(n) < prob_bpn, "S\u00ed", "No"),
                    levels = c("No", "S\u00ed"))

# Algunos datos perdidos, como en un estudio real
nivel_educativo[sample(n, 8)] <- NA
edad_gestacional[sample(n, 5)] <- NA

gestantes <- data.frame(
  id = seq_len(n),
  grupo, edad, zona, nivel_educativo, edad_gestacional,
  hemoglobina, anemia, bajo_peso
)

# Etiquetas en español: gtsummary las usa como nombres de las variables
etiquetas <- c(
  id = "Identificador",
  grupo = "Grupo de estudio",
  edad = "Edad",
  zona = "Zona de residencia",
  nivel_educativo = "Nivel educativo",
  edad_gestacional = "Edad gestacional",
  hemoglobina = "Hemoglobina",
  anemia = "Anemia",
  bajo_peso = "Bajo peso al nacer"
)
for (v in names(etiquetas)) {
  attr(gestantes[[v]], "label") <- etiquetas[[v]]
}

usethis::use_data(gestantes, overwrite = TRUE, compress = "xz")
