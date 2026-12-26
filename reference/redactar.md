# Redactar un resultado estadístico

Convierte el resultado de una prueba estadística en el párrafo de
resultados, en español o en inglés.

## Usage

``` r
redactar(x, ...)

redactar.htest(
  x,
  variables = NULL,
  grupos = NULL,
  muestras = NULL,
  alfa = 0.05,
  idioma = c("es", "en"),
  ...
)
```

## Arguments

- x:

  Objeto con el resultado de una prueba, por ejemplo el que devuelve
  [`chisq.test()`](https://rdrr.io/r/stats/chisq.test.html).

- ...:

  Argumentos que dependen del tipo de prueba.

- variables:

  Para chi cuadrado, Fisher y correlaciones: vector con los nombres de
  las dos variables, por ejemplo `c("anemia", "sexo")`. Para la t de
  Student: nombre de la variable numérica, por ejemplo `"hemoglobina"`.
  Si se omite, se usa un texto general.

- grupos:

  Para las pruebas que comparan dos grupos o dos mediciones: vector con
  sus nombres, por ejemplo `c("mujeres", "hombres")` o
  `c("antes", "después")`. Si se omite, se toman de `muestras` o de los
  niveles del factor.

- muestras:

  Para la U de Mann-Whitney y las pruebas pareadas: lista con los dos
  vectores de datos, en el mismo orden que en la prueba, por ejemplo
  `list(varones = hb_v, mujeres = hb_m)` o
  `list(antes = hb_0, despues = hb_1)`. Se usa para redactar las medias
  (t pareada) o las medianas y el RIC (Mann-Whitney y Wilcoxon); si la
  lista tiene nombres, se usan como `grupos`.

- alfa:

  Nivel de significancia. Por defecto, 0,05.

- idioma:

  `"es"` o `"en"`.

## Value

Texto con el párrafo de resultados. En la consola se muestra como un
párrafo, sin comillas; se puede usar como cualquier texto, por ejemplo
con [`paste()`](https://rdrr.io/r/base/paste.html),
[`cat()`](https://rdrr.io/r/base/cat.html) o
[`exportar_word()`](https://ganthonyr19.github.io/redactaR/reference/exportar_word.md).

## Examples

``` r
prueba <- chisq.test(matrix(c(30, 10, 15, 25), nrow = 2))
redactar(prueba, variables = c("anemia", "sexo"))
#> Se encontró una asociación estadísticamente significativa entre anemia y sexo
#> (χ²(1) = 9,96; p = 0,002).
#> 
redactar(prueba, variables = c("anemia", "sex"), idioma = "en")
#> A statistically significant association was found between anemia and sex
#> (χ²(1) = 9.96, p = 0.002).
#> 

fisher <- fisher.test(matrix(c(12, 3, 5, 10), nrow = 2))
redactar(fisher, variables = c("anemia", "sexo"))
#> Se encontró una asociación estadísticamente significativa entre anemia y sexo
#> (prueba exacta de Fisher; OR = 7,38; IC95%: 1,22 a 60,99; p = 0,025).
#> 

t_hb <- t.test(c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4),
               c(10.8, 11.2, 10.5, 11.9, 10.9, 11.1))
redactar(t_hb, variables = "hemoglobina", grupos = c("varones", "mujeres"))
#> Se encontró una diferencia estadísticamente significativa en hemoglobina
#> entre varones y mujeres (medias: 12,32 frente a 11,07; diferencia = 1,25;
#> IC95%: 0,53 a 1,97; t(9,4) = 3,93; p = 0,003).
#> 

hb_v <- c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4)
hb_m <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
redactar(wilcox.test(hb_v, hb_m), variables = "hemoglobina",
         muestras = list(varones = hb_v, mujeres = hb_m))
#> Se encontró una diferencia estadísticamente significativa en hemoglobina
#> entre varones y mujeres (medianas: 12,25 [RIC: 11,95 a 12,70] frente a 11,00
#> [RIC: 10,83 a 11,17]; U = 35; p = 0,004).
#> 

antes   <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
despues <- c(11.8, 12.5, 11.1, 12.7, 11.4, 12.3)
redactar(t.test(antes, despues, paired = TRUE), variables = "hemoglobina",
         muestras = list(antes = antes, despues = despues))
#> Se encontró una diferencia estadísticamente significativa en hemoglobina
#> entre antes y despues (medias: 11,05 frente a 11,97; diferencia media =
#> -0,92; IC95%: -1,25 a -0,58; t(5) = -7,04; p < 0,001).
#> 
```
