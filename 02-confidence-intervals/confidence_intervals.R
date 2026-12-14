# =============================================================================
# Práctica 2 · Intervalos de confianza sobre salarios
# Inferencia Estadística · Business Analytics (UAM)
#
# Grupo de referencia G19: máster o doctorado, departamento de Operaciones
# (600 empleados). Datos sintéticos facilitados en clase.
# Comparación X − Y: hombres de G19 menos mujeres de G19.
#
# Afirmaciones a valorar con intervalos del 95 % (sin contrastes de hipótesis):
#   1. El salario medio poblacional de G19 es 2.900 €/mes.
#   2. El 74 % de los trabajadores de G19 tiene Salario_JC superior a 2.500 €.
#   3. La diferencia poblacional μX − μY es +80 €/mes.
#
# Ejecutar con la carpeta raíz del repositorio como directorio de trabajo.
# =============================================================================

# install.packages(c("dplyr", "DescTools"))   # solo la primera vez
library(dplyr)

# -----------------------------------------------------------------------------
# 1. Preparación de los datos
# -----------------------------------------------------------------------------
datos <- read.csv("02-confidence-intervals/data/empleados_G19.csv",
                  fileEncoding = "UTF-8")

# Salario_JC: salario equivalente a jornada completa (40 horas)
# Salario_alto: 1 si Salario_JC > 2500, 0 en caso contrario
datos <- datos %>%
  mutate(
    Salario_JC = Salario_bruto_mensual_EUR * (40 / Horas_semanales),
    Salario_alto = ifelse(Salario_JC > 2500, 1, 0)
  )

# Colectivo de referencia: G19 (Máster o doctorado - Operaciones)
colectivo_G19 <- datos %>% filter(Grupo == "G19")

# Colectivos de comparación: X = hombres de G19, Y = mujeres de G19
hombres_G19 <- colectivo_G19 %>% filter(Genero == "Hombre")
mujeres_G19 <- colectivo_G19 %>% filter(Genero == "Mujer")

nrow(colectivo_G19)
nrow(hombres_G19)
nrow(mujeres_G19)

# -----------------------------------------------------------------------------
# 2. Estadísticos descriptivos
# -----------------------------------------------------------------------------

# 2.1. Salario en el grupo de referencia
salarios_g19 <- colectivo_G19$Salario_JC

length(salarios_g19)
mean(salarios_g19)
median(salarios_g19)
sd(salarios_g19)
min(salarios_g19)
max(salarios_g19)
quantile(salarios_g19, 0.25)
quantile(salarios_g19, 0.75)

# 2.2. Número de empleados con salario alto y proporción muestral
exitos <- sum(colectivo_G19$Salario_alto)
n <- length(colectivo_G19$Salario_alto)
prop <- exitos / n

exitos
prop
prop * 100

# 2.3. Descripción de los colectivos comparados
x <- hombres_G19$Salario_JC
y <- mujeres_G19$Salario_JC

length(x)
mean(x)
sd(x)

length(y)
mean(y)
sd(y)

mean(x) - mean(y)

# 2.4. Histograma de Salario_JC en G19
hist(salarios_g19,
     main = "Distribución de Salario_JC en G19 (Máster/doctorado - Operaciones)",
     xlab = "Salario equivalente a jornada completa (euros/mes)",
     ylab = "Frecuencia",
     col = "lightblue")

# 2.5. Diagrama de cajas comparativo: hombres (X) y mujeres (Y)
boxplot(x, y,
        names = c("X: Hombres G19", "Y: Mujeres G19"),
        main = "Comparación de Salario_JC por género en G19",
        xlab = "Género",
        ylab = "Salario a jornada completa (euros/mes)",
        col = c("lightblue", "lightgreen"))

# -----------------------------------------------------------------------------
# 3. IC 95 % para el salario medio de G19
# -----------------------------------------------------------------------------
t.test(salarios_g19, conf.level = 0.95)$conf.int

# -----------------------------------------------------------------------------
# 4. IC 95 % para la proporción de salarios altos (método de Wald)
# -----------------------------------------------------------------------------
DescTools::BinomCI(
  x = exitos,
  n = n,
  conf.level = 0.95,
  method = "wald"
)

# -----------------------------------------------------------------------------
# 5. IC 95 % para la diferencia de medias (hombres - mujeres),
#    suponiendo varianzas iguales
# -----------------------------------------------------------------------------
t.test(x, y, var.equal = TRUE, conf.level = 0.95)$conf.int
