# Pruebas de hipótesis

Haces tu prueba como siempre y
[`redactar()`](https://ganthonyr19.github.io/redactaR/reference/redactar.md)
escribe el resultado:

``` r

library(redactaR)

prueba <- chisq.test(x = matrix(data = c(30, 10, 15, 25), nrow = 2))
redactar(x = prueba, variables = c("anemia", "sexo"))
#> [1] "Se encontró una asociación estadísticamente significativa entre anemia y sexo (χ²(1) = 9,96; p = 0,002)."
```

Con la prueba exacta de Fisher en tablas de 2×2 también se incluye el OR
con su intervalo de confianza:

``` r

fisher <- fisher.test(x = matrix(data = c(12, 3, 5, 10), nrow = 2))
redactar(x = fisher, variables = c("anemia", "sexo"))
#> [1] "Se encontró una asociación estadísticamente significativa entre anemia y sexo (prueba exacta de Fisher; OR = 7,38; IC95%: 1,22 a 60,99; p = 0,025)."
```

Con la t de Student para dos grupos independientes se redactan las
medias, la diferencia y su intervalo de confianza:

``` r

t_hb <- t.test(x = c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4),
               y = c(10.8, 11.2, 10.5, 11.9, 10.9, 11.1))
redactar(x = t_hb,
         variables = "hemoglobina",
         grupos = c("varones", "mujeres"))
#> [1] "Se encontró una diferencia estadísticamente significativa en hemoglobina entre varones y mujeres (medias: 12,32 frente a 11,07; diferencia = 1,25; IC95%: 0,53 a 1,97; t(9,4) = 3,93; p = 0,003)."
```

La U de Mann-Whitney redacta la mediana y el RIC de cada grupo cuando le
pasas los datos en `muestras`:

``` r

hb_v <- c(12.1, 11.5, 13.2, 12.8, 11.9, 12.4)
hb_m <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
redactar(x = wilcox.test(x = hb_v, y = hb_m),
         variables = "hemoglobina",
         muestras = list(varones = hb_v, mujeres = hb_m))
#> [1] "Se encontró una diferencia estadísticamente significativa en hemoglobina entre varones y mujeres (medianas: 12,25 [RIC: 11,95 a 12,70] frente a 11,00 [RIC: 10,83 a 11,17]; U = 35; p = 0,004)."
```

Para mediciones repetidas en los mismos pacientes (antes y después), usa
la t pareada o la prueba de Wilcoxon pareada:

``` r

antes   <- c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1)
despues <- c(11.8, 12.5, 11.1, 12.7, 11.4, 12.3)
redactar(x = t.test(x = antes, y = despues, paired = TRUE),
         variables = "hemoglobina",
         muestras = list(antes = antes, "después" = despues))
#> [1] "Se encontró una diferencia estadísticamente significativa en hemoglobina entre antes y después (medias: 11,05 frente a 11,97; diferencia media = -0,92; IC95%: -1,25 a -0,58; t(5) = -7,04; p < 0,001)."
```

Para tres o más grupos, el ANOVA de un factor redacta las medias de cada
grupo, F y el tamaño del efecto (η²); Kruskal-Wallis funciona igual que
Mann-Whitney:

``` r

datos_edad <- data.frame(
  hb   = c(10.8, 11.2, 10.5, 11.8, 10.9, 11.1,
           12.1, 11.5, 13.2, 12.8, 11.9, 12.4,
           13.0, 13.6, 12.9, 14.1, 13.4, 13.8),
  edad = factor(rep(c("adolescentes", "adultos", "adultos mayores"), each = 6))
)
redactar(x = aov(formula = hb ~ edad, data = datos_edad),
         variables = "hemoglobina")
#> [1] "Se encontró una diferencia estadísticamente significativa en hemoglobina entre adolescentes, adultos y adultos mayores (medias: 11,05, 12,32 y 13,47; F(2, 15) = 33,24; p < 0,001; η² = 0,82)."
```

Las correlaciones de Pearson, Spearman y Kendall incluyen el sentido y
la fuerza de la relación (umbrales de Cohen, 1988):

``` r

edad <- c(18, 22, 25, 30, 34, 38, 42, 47, 51, 55)
hb   <- c(11.2, 11.0, 11.8, 12.1, 11.9, 12.6, 12.4, 13.1, 12.9, 13.5)
redactar(x = cor.test(x = edad, y = hb),
         variables = c("edad", "hemoglobina"))
#> [1] "Se encontró una correlación positiva fuerte y estadísticamente significativa entre edad y hemoglobina (r = 0,96; IC95%: 0,82 a 0,99; p < 0,001)."
```

Después de un ANOVA o de Kruskal-Wallis, también puedes redactar las
comparaciones post hoc con
[`TukeyHSD()`](https://rdrr.io/r/stats/TukeyHSD.html),
[`pairwise.wilcox.test()`](https://rdrr.io/r/stats/pairwise.wilcox.test.html)
o [`pairwise.t.test()`](https://rdrr.io/r/stats/pairwise.t.test.html):

``` r

redactar(x = TukeyHSD(x = aov(formula = hb ~ edad, data = datos_edad)))
#> [1] "Las comparaciones post hoc de Tukey mostraron diferencias estadísticamente significativas entre adultos y adolescentes (diferencia = 1,27; IC95%: 0,50 a 2,04; p = 0,002), entre adultos mayores y adolescentes (diferencia = 2,42; IC95%: 1,65 a 3,19; p < 0,001) y entre adultos mayores y adultos (diferencia = 1,15; IC95%: 0,38 a 1,92; p = 0,004)."
```
