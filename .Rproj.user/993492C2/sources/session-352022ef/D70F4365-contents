

# ==============================================================================
# SCRIPT: 01_Extraer_Queries_Smart.R
# DESC: Extrae secuencias FASTA.
# MEJORA: Solo pide el archivo CSV y deduce la ruta del proyecto automáticamente.
# ==============================================================================

if (!require("pacman")) install.packages("pacman")
pacman::p_load(Biostrings, fs, tidyverse, tools, janitor, rstudioapi)

# 1. SELECCIÓN DEL ARCHIVO (Único paso manual)
# ==============================================================================
message(">>> 📂 Por favor, selecciona tu archivo CSV de genes...")

path_csv <- rstudioapi::selectFile(
  caption = "Selecciona el CSV con los Genes de Interés",
  filter = "Archivos CSV (*.csv)"
)

if (is.null(path_csv)) stop("❌ Cancelado. No seleccionaste ningún archivo.")

# 2. INTELIGENCIA DE RUTAS (Búsqueda Automática del Proyecto)
# ==============================================================================
# Función para buscar la carpeta 'data' subiendo niveles desde el CSV
encontrar_raiz_proyecto <- function(archivo_inicio) {
  dir_actual <- fs::path_dir(archivo_inicio)
  
  # Subimos hasta 5 niveles buscando la carpeta 'data/Genomas'
  for (i in 1:5) {
    candidato_data <- fs::path(dir_actual, "data")
    candidato_genomas <- fs::path(candidato_data, "Genomas")
    
    if (dir_exists(candidato_data) && dir_exists(candidato_genomas)) {
      return(dir_actual) # ¡Encontramos la raíz!
    }
    
    # Subir un nivel
    dir_parent <- fs::path_dir(dir_actual)
    if (dir_parent == dir_actual) break # Llegamos al disco C:/ (fin)
    dir_actual <- dir_parent
  }
  return(NULL)
}

message("🔍 Buscando la carpeta del proyecto basada en la ubicación del CSV...")
PROYECTO_ROOT <- encontrar_raiz_proyecto(path_csv)

# Plan B: Si el CSV estaba en "Descargas" o fuera del proyecto, preguntamos la ruta.
if (is.null(PROYECTO_ROOT)) {
  message("⚠️ No pude deducir la carpeta del proyecto (el CSV parece estar fuera de la estructura).")
  message("📂 Por favor, selecciona la carpeta RAÍZ de tu proyecto manualmente.")
  PROYECTO_ROOT <- rstudioapi::selectDirectory()
}

if (is.null(PROYECTO_ROOT) || !dir_exists(fs::path(PROYECTO_ROOT, "data", "Genomas"))) {
  stop("❌ ERROR: No se encuentra la estructura 'data/Genomas'. Asegúrate de tener la carpeta 'data' creada.")
}

# Rutas Autoconfiguradas
DIR_GENOMAS <- fs::path(PROYECTO_ROOT, "data", "Genomas")
DIR_RESULTS <- fs::path(PROYECTO_ROOT, "results")

message("✅ Proyecto detectado en: ", PROYECTO_ROOT)
message("✅ Genomas localizados en: ", DIR_GENOMAS)


# 3. PROCESAMIENTO Y LIMPIEZA
# ==============================================================================
df_genes <- read.csv(path_csv, stringsAsFactors = FALSE) %>%
  janitor::clean_names()

# Validación flexible de columnas
cols_requeridas <- c("gene_id", "especie")
if(!all(cols_requeridas %in% colnames(df_genes))) {
  stop("❌ El CSV debe tener columnas 'GeneID' y 'Especie'. Columnas detectadas: ", paste(colnames(df_genes), collapse=", "))
}

# Carpeta de salida
timestamp    <- format(Sys.time(), "%Y%m%d_%H%M%S")
nombre_base  <- tools::file_path_sans_ext(basename(path_csv))
dir_salida   <- fs::path(DIR_RESULTS, "Proyecto1_Extraer_Queries", paste0(nombre_base, "_", timestamp))

if(!dir_exists(dir_salida)) dir_create(dir_salida, recurse = TRUE)

# 4. EXTRACCIÓN MASIVA OPTIMIZADA
# ==============================================================================
genes_por_especie <- df_genes %>% group_split(especie)

message("🧬 Iniciando extracción de secuencias...")
pb <- txtProgressBar(min = 0, max = length(genes_por_especie), style = 3)

walk2(genes_por_especie, seq_along(genes_por_especie), function(grupo, i) {
  setTxtProgressBar(pb, i)
  
  especie_actual <- unique(grupo$especie)
  genes_buscados <- grupo$gene_id
  
  # Buscar .gz (prioridad) o .fa
  ruta_proteinas <- fs::path(DIR_GENOMAS, especie_actual, "proteinas.fa.gz")
  if(!file_exists(ruta_proteinas)) ruta_proteinas <- fs::path(DIR_GENOMAS, especie_actual, "proteinas.fa")
  
  if(!file_exists(ruta_proteinas)) {
    warning(paste0("\n⚠️ Falta genoma: ", especie_actual)); return(NULL)
  }
  
  # Cargar y Buscar
  aa_set <- readAAStringSet(ruta_proteinas)
  nombres_proteinas <- names(aa_set)
  
  walk(genes_buscados, function(gen_id) {
    hits <- grep(paste0("^", gen_id), nombres_proteinas)
    if(length(hits) > 0) {
      writeXStringSet(aa_set[hits[1]], fs::path(dir_salida, paste0(gen_id, "_Query.fasta")))
    }
  })
})

close(pb)
message("\n✅ ¡LISTO! Resultados en: ", dir_salida)


###################################
##########################



# ==============================================================================
# SCRIPT: 01_Extraer_Queries_Smart_v2.R
# DESC: Extrae secuencias FASTA de proteínas (Batch Processing).
# MEJORAS: Regex seguro, reporte detallado y eficiencia de memoria.
# ==============================================================================

if (!require("pacman")) install.packages("pacman")
pacman::p_load(Biostrings, fs, tidyverse, tools, janitor, rstudioapi, cli)

# --- 1. SELECCIÓN DEL ARCHIVO ---
cli::cli_alert_info("Por favor, selecciona tu archivo CSV de genes...")
path_csv <- rstudioapi::selectFile(
  caption = "Selecciona el CSV con los Genes de Interés",
  filter = "Archivos CSV (*.csv)"
)
if (is.null(path_csv)) cli::cli_abort("❌ Cancelado. No seleccionaste ningún archivo.")

# --- 2. INTELIGENCIA DE RUTAS ---
encontrar_raiz_proyecto <- function(archivo_inicio) {
  dir_actual <- fs::path_dir(archivo_inicio)
  for (i in 1:5) {
    if (dir_exists(fs::path(dir_actual, "data", "Genomas"))) return(dir_actual)
    dir_parent <- fs::path_dir(dir_actual)
    if (dir_parent == dir_actual) break
    dir_actual <- dir_parent
  }
  return(NULL)
}

cli::cli_alert_info("🔍 Buscando entorno del proyecto...")
PROYECTO_ROOT <- encontrar_raiz_proyecto(path_csv)

if (is.null(PROYECTO_ROOT)) {
  cli::cli_alert_warning("⚠️ No se pudo deducir la ruta. Selecciónala manualmente.")
  PROYECTO_ROOT <- rstudioapi::selectDirectory()
}

if (is.null(PROYECTO_ROOT) || !dir_exists(fs::path(PROYECTO_ROOT, "data", "Genomas"))) {
  cli::cli_abort("❌ ERROR CRÍTICO: No se encuentra la carpeta 'data/Genomas'.")
}

DIR_GENOMAS <- fs::path(PROYECTO_ROOT, "data", "Genomas")
DIR_RESULTS <- fs::path(PROYECTO_ROOT, "results")
cli::cli_alert_success("✅ Proyecto: {.path {PROYECTO_ROOT}}")

# --- 3. PREPARACIÓN ---
df_genes <- read.csv(path_csv, stringsAsFactors = FALSE) %>% janitor::clean_names()

if (!all(c("gene_id", "especie") %in% colnames(df_genes))) {
  cli::cli_abort("❌ El CSV debe tener columnas 'gene_id' y 'especie'.")
}

# Crear carpeta de salida
timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
dir_salida <- fs::path(DIR_RESULTS, "Proyecto1_Extraer_Queries", 
                       paste0(tools::file_path_sans_ext(basename(path_csv)), "_", timestamp))
dir_create(dir_salida, recurse = TRUE)

# --- 4. EXTRACCIÓN MASIVA (CORE) ---
genes_por_especie <- df_genes %>% group_split(especie)
cli::cli_alert_info("🧬 Iniciando extracción de {nrow(df_genes)} genes en {length(genes_por_especie)} especies...")

pb <- txtProgressBar(min = 0, max = length(genes_por_especie), style = 3)

# Usamos map_dfr para acumular el estatus de cada gen de forma eficiente
log_global <- map_dfr(seq_along(genes_por_especie), function(i) {
  setTxtProgressBar(pb, i)
  
  grupo <- genes_por_especie[[i]]
  especie_actual <- unique(grupo$especie)
  genes_buscados <- grupo$gene_id
  
  # Buscar genoma (.gz o .fa)
  ruta_proteinas <- fs::path(DIR_GENOMAS, especie_actual, "proteinas.fa.gz")
  if (!file_exists(ruta_proteinas)) ruta_proteinas <- fs::path(DIR_GENOMAS, especie_actual, "proteinas.fa")
  
  # CASO 1: GENOMA NO EXISTE
  if (!file_exists(ruta_proteinas)) {
    return(tibble(
      especie = especie_actual, 
      gene_id = genes_buscados, 
      status = "GENOMA_NO_ENCONTRADO"
    ))
  }
  
  # CASO 2: PROCESAMIENTO NORMAL
  aa_set <- readAAStringSet(ruta_proteinas)
  nombres_proteinas <- names(aa_set)
  
  # Iterar sobre cada gen de esta especie
  resultados_especie <- map_dfr(genes_buscados, function(gen_id) {
    # REGEX SEGURA: ^ID busca al inicio. Evita falsos positivos como ACT1 vs ACT12
    pattern <- paste0("^", gen_id) 
    hits <- grep(pattern, nombres_proteinas)
    
    if (length(hits) == 0) {
      return(tibble(especie = especie_actual, gene_id = gen_id, status = "GEN_NO_ENCONTRADO"))
    } 
    
    # Extraer y Guardar
    secuencia <- aa_set[hits[1]] # Tomar primera isoforma
    writeXStringSet(secuencia, fs::path(dir_salida, paste0(gen_id, "_Query.fasta")))
    
    return(tibble(especie = especie_actual, gene_id = gen_id, status = "OK"))
  })
  
  return(resultados_especie)
})

close(pb)

# --- 5. REPORTES ---
write_csv(log_missing <- log_global %>% filter(status != "OK"), fs::path(dir_salida, "missing_genes.csv"))
write_csv(log_global, fs::path(dir_salida, "reporte_completo.csv"))

# Tabla Resumen Consolidada
resumen <- log_global %>%
  count(especie, status) %>%
  pivot_wider(names_from = status, values_from = n, values_fill = 0)

cli::cli_rule("RESUMEN FINAL")
print(resumen)

cli::cli_alert_success("📂 Resultados guardados en: {.path {dir_salida}}")

if (nrow(log_missing) > 0) {
  cli::cli_alert_warning("⚠️  Atención: {nrow(log_missing)} genes no fueron encontrados. Revisa 'missing_genes.csv'.")
}

