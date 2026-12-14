# =============================================================================
# Práctica 1 · Muestreo estratificado proporcional con reemplazamiento
# Inferencia Estadística · Business Analytics (UAM)
#
# Datos: notas de admisión de la UAM, curso 2022-23 (datos abiertos y
# anonimizados de UniversiDATA). Estratos: centro de admisión.
# Ejecutar con la carpeta raíz del repositorio como directorio de trabajo.
# =============================================================================

# install.packages(c("dplyr", "sampling", "ggplot2"))   # solo la primera vez
library(dplyr)
library(sampling)
library(ggplot2)

# -----------------------------------------------------------------------------
# 1. Carga y preparación de los datos
# -----------------------------------------------------------------------------
datos <- read.csv("01-stratified-sampling/data/uam_acceso_2022_23.csv",
                  fileEncoding = "UTF-8")

# Quitamos los registros sin nota o sin centro, ordenamos por centro,
# nos quedamos con las variables necesarias y añadimos un identificador
datos <- datos %>%
  filter(!is.na(nota_admision) & !is.na(cod_centro)) %>%
  arrange(cod_centro) %>%
  select(cod_centro, des_centro, nota_admision) %>%
  mutate(ID_unit = row_number())

# -----------------------------------------------------------------------------
# 2. Tamaño de la muestra en cada estrato (asignación proporcional)
# -----------------------------------------------------------------------------
N_total <- nrow(datos)
n_muestra <- 150

tamanos_estratos <- datos %>%
  group_by(cod_centro, des_centro) %>%
  summarise(elementos = n(), .groups = "drop") %>%
  mutate(
    peso_relativo = elementos / N_total,
    tamano_muestra = round(n_muestra * peso_relativo)
  )

# Ningún estrato puede quedarse sin representación: mínimo 1 individuo
tamanos_estratos$tamano_muestra[tamanos_estratos$tamano_muestra == 0] <- 1

print(tamanos_estratos)

# -----------------------------------------------------------------------------
# 3. Extracción de la muestra (muestreo aleatorio simple con reemplazamiento
#    dentro de cada estrato)
# -----------------------------------------------------------------------------
set.seed(123)
muestra_indices <- strata(
  data = as.data.frame(datos),
  stratanames = "cod_centro",
  size = as.numeric(tamanos_estratos$tamano_muestra),
  method = "srswr"
)

# strata() solo devuelve identificadores: recuperamos el resto de variables
muestra_completa <- getdata(datos, muestra_indices)
muestra_completa$Stratum <- as.factor(muestra_completa$Stratum)

# -----------------------------------------------------------------------------
# 4. Análisis de la nota de admisión dentro de cada estrato
# -----------------------------------------------------------------------------
estadisticos <- muestra_completa %>%
  group_by(des_centro) %>%
  summarise(
    n = n(),
    Media = mean(nota_admision),
    Desviacion = sd(nota_admision),
    Minimo = min(nota_admision),
    Maximo = max(nota_admision)
  )

print(estadisticos)

boxplot_plot <- ggplot(muestra_completa,
                       aes(x = Stratum, y = nota_admision, fill = Stratum)) +
  geom_boxplot(alpha = 0.7) +
  theme_minimal() +
  labs(title = "Boxplots de la Nota de Admisión por Estrato",
       x = "Estrato (ID de Centro)", y = "Nota de Admisión") +
  theme(legend.position = "none")

print(boxplot_plot)

histogram_plot <- ggplot(muestra_completa, aes(x = nota_admision, fill = Stratum)) +
  geom_histogram(bins = 10, color = "black", alpha = 0.7) +
  facet_wrap(~des_centro, scales = "free_y") +
  theme_minimal() +
  labs(title = "Histogramas de Notas de Admisión por Centro",
       x = "Nota de Admisión", y = "Frecuencia") +
  theme(legend.position = "none", strip.text = element_text(size = 7))

print(histogram_plot)

density_plot <- ggplot(muestra_completa,
                       aes(x = nota_admision, color = Stratum, fill = Stratum)) +
  geom_density(alpha = 0.3) +
  theme_minimal() +
  labs(title = "Funciones de Densidad de Notas de Admisión",
       x = "Nota de Admisión", y = "Densidad")

print(density_plot)
