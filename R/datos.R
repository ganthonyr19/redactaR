#' Gestantes: datos simulados de un estudio de anemia
#'
#' Datos **simulados** de 300 gestantes atendidas en establecimientos de salud
#' de primer nivel, divididas en un grupo control y un grupo de intervención
#' para prevenir la anemia. No corresponden a personas reales: sirven para
#' los ejemplos de redactaR.
#'
#' Cada variable tiene una etiqueta en español (atributo `label`), que
#' gtsummary usa como nombre de la variable en las tablas y que redactaR usa
#' en el texto.
#'
#' @format Un data frame con 300 filas y 9 variables:
#' \describe{
#'   \item{id}{Identificador de la gestante.}
#'   \item{grupo}{Grupo de estudio: Control o Intervención.}
#'   \item{edad}{Edad, en años.}
#'   \item{zona}{Zona de residencia: Urbana o Rural.}
#'   \item{nivel_educativo}{Nivel educativo: Primaria, Secundaria o Superior.
#'     Tiene 8 datos perdidos.}
#'   \item{edad_gestacional}{Edad gestacional, en semanas. Tiene 5 datos
#'     perdidos.}
#'   \item{hemoglobina}{Hemoglobina, en g/dL.}
#'   \item{anemia}{Anemia (hemoglobina menor de 11 g/dL): No o Sí.}
#'   \item{bajo_peso}{Bajo peso al nacer: No o Sí.}
#' }
#'
#' @source Datos simulados con el código de `data-raw/gestantes.R` en el
#'   repositorio de redactaR.
#'
#' @examples
#' head(gestantes)
#' table(gestantes$grupo, gestantes$anemia)
"gestantes"
