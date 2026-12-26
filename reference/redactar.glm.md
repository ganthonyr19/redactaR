# Redactar una regresión logística o de Poisson

Redacta cada variable de un modelo
[`glm()`](https://rdrr.io/r/stats/glm.html) como una oración con su
medida de asociación (OR o RP), su intervalo de confianza y su valor p.
Para la regresión de Poisson usa por defecto varianza robusta
(sandwich), como se recomienda para estimar razones de prevalencia con
desenlaces binarios.

## Usage

``` r
# S3 method for class 'glm'
redactar(
  x,
  desenlace = NULL,
  terminos = NULL,
  etiquetas = NULL,
  medida = NULL,
  robusta = NULL,
  crudos = FALSE,
  nivel = 95,
  alfa = 0.05,
  idioma = c("es", "en"),
  ...
)
```

## Arguments

- x:

  Modelo creado con [`glm()`](https://rdrr.io/r/stats/glm.html):
  `family = binomial` (enlace logit) o `family = poisson` (enlace log).

- desenlace:

  Nombre del desenlace para el texto, por ejemplo `"anemia"`. Si se
  omite, se usa el nombre de la variable del modelo.

- terminos:

  Variables del modelo que se quieren redactar, por ejemplo `"sexo"`. Si
  se omite, se redactan todas.

- etiquetas:

  Vector con nombres para el texto, por ejemplo
  `c(edad = "edad (años)")`. Las variables sin etiqueta usan su nombre.

- medida:

  Nombre de la medida: por defecto `"OR"` para la logística y `"RP"`
  para Poisson. Puede cambiarse, por ejemplo a `"RR"`.

- robusta:

  Si se usa varianza robusta. Por defecto `TRUE` para Poisson y `FALSE`
  para la logística.

- crudos:

  Si se redactan también las medidas crudas junto a las ajustadas (por
  ejemplo, RPc y RPa). Por defecto `FALSE`.

- nivel:

  Nivel de confianza en porcentaje. Por defecto, 95.

- alfa:

  Nivel de significancia. Por defecto, 0,05.

- idioma:

  `"es"` o `"en"`.

- ...:

  No se usa.

## Value

Texto con una oración por cada variable redactada.

## Details

Con `crudos = TRUE`, cada variable se redacta con su medida cruda (de un
modelo con esa sola variable) y la ajustada (del modelo completo). Los
modelos crudos usan las mismas observaciones que el modelo ajustado.

Los intervalos de confianza son de Wald: exp(coeficiente ± z × error
estándar), con el error estándar robusto cuando `robusta = TRUE`.

## Examples

``` r
datos <- data.frame(
  anemia = c(1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0,
             0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  sexo   = factor(rep(c("mujer", "varon"), each = 20)),
  edad   = c(25, 42, 29, 45, 47, 17, 33, 45, 34, 31, 48, 30, 38, 34, 18,
             46, 23, 16, 26, 47, 45, 39, 37, 49, 37, 39, 33, 35, 25, 20,
             48, 46, 38, 42, 16, 31, 41, 22, 26, 23)
)
modelo <- glm(anemia ~ sexo + edad, family = poisson, data = datos)
redactar(modelo, terminos = "sexo")
#> No se encontró una asociación estadísticamente significativa entre sexo
#> (varon frente a mujer) y anemia (RP = 0,72; IC95%: 0,24 a 2,12; p = 0,550).
#> 
redactar(modelo, terminos = "edad", crudos = TRUE)
#> Se encontró una asociación estadísticamente significativa entre edad y
#> anemia, tanto en el análisis crudo (RPc = 0,94; IC95%: 0,90 a 0,98; p =
#> 0,007) como en el ajustado (RPa = 0,94; IC95%: 0,91 a 0,98; p = 0,006).
#> 
```
