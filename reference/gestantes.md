# Gestantes: datos simulados de un estudio de anemia

Datos **simulados** de 300 gestantes atendidas en establecimientos de
salud de primer nivel, divididas en un grupo control y un grupo de
intervención para prevenir la anemia. No corresponden a personas reales:
sirven para los ejemplos de redactaR.

## Usage

``` r
gestantes
```

## Format

Un data frame con 300 filas y 9 variables:

- id:

  Identificador de la gestante.

- grupo:

  Grupo de estudio: Control o Intervención.

- edad:

  Edad, en años.

- zona:

  Zona de residencia: Urbana o Rural.

- nivel_educativo:

  Nivel educativo: Primaria, Secundaria o Superior. Tiene 8 datos
  perdidos.

- edad_gestacional:

  Edad gestacional, en semanas. Tiene 5 datos perdidos.

- hemoglobina:

  Hemoglobina, en g/dL.

- anemia:

  Anemia (hemoglobina menor de 11 g/dL): No o Sí.

- bajo_peso:

  Bajo peso al nacer: No o Sí.

## Source

Datos simulados con el código de `data-raw/gestantes.R` en el
repositorio de redactaR.

## Details

Cada variable tiene una etiqueta en español (atributo `label`), que
gtsummary usa como nombre de la variable en las tablas y que redactaR
usa en el texto.

## Examples

``` r
head(gestantes)
#>   id   grupo edad   zona nivel_educativo edad_gestacional hemoglobina anemia
#> 1  1 Control   29 Urbana        Superior               30        11.3     No
#> 2  2 Control   20  Rural        Primaria               25        10.3     Sí
#> 3  3 Control   27 Urbana      Secundaria               26        10.5     Sí
#> 4  4 Control   25  Rural      Secundaria               14        11.8     No
#> 5  5 Control   22 Urbana      Secundaria               28        12.0     No
#> 6  6 Control   15 Urbana        Superior               18        11.9     No
#>   bajo_peso
#> 1        No
#> 2        No
#> 3        No
#> 4        No
#> 5        No
#> 6        No
table(gestantes$grupo, gestantes$anemia)
#>               
#>                 No  Sí
#>   Control       63  87
#>   Intervención 105  45
```
