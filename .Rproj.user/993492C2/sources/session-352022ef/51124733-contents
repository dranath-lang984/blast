


# ==============================================================================
# SCRIPT: 04_Procesar_Resultados_v2_ClassicBar.R
# DESC: Consolida resultados.
# MEJORA VISUAL: Usa barra de progreso clásica para evitar "pirámides" en consola.
# ==============================================================================

if (!require("pacman")) install.packages("pacman")
pacman::p_load(tidyverse, fs, stringr, utils, rstudioapi, cli, janitor)

# --- 1. SELECCIÓN INTELIGENTE DE CARPETAS ---
# ==============================================================================
encontrar_raiz <- function() {
  wd <- getwd()
  for (i in 1:5) {
    if (dir_exists(fs::path(wd, "results"))) return(wd)
    wd <- fs::path_dir(wd)
    if (wd == fs::path_dir(wd)) break
  }
  return(NULL)
}

PROYECTO_ROOT <- encontrar_raiz()
if (is.null(PROYECTO_ROOT)) {
  cli::cli_alert_info("Selecciona la carpeta RAÍZ de tu proyecto...")
  PROYECTO_ROOT <- rstudioapi::selectDirectory()
}

if (is.null(PROYECTO_ROOT)) cli::cli_abort("❌ Cancelado.")
DIR_RESULTS <- fs::path(PROYECTO_ROOT, "results")

# Intentar adivinar carpetas
dirs_prot <- fs::dir_ls(fs::path(DIR_RESULTS, "Proyecto2_Blast_Evidence"), type = "directory")
dirs_nucl <- fs::dir_ls(fs::path(DIR_RESULTS, "Proyecto3_Blast_Nucleotidos"), type = "directory")

# Selección PROTEÍNAS
cli::cli_alert_info("Selecciona carpeta de resultados BLASTP (Proteínas)...")
DIR_IN_PROT <- if(length(dirs_prot) > 0) {
  rstudioapi::selectDirectory(path = tail(dirs_prot, 1), caption = "Resultados BLASTP")
} else {
  rstudioapi::selectDirectory(path = DIR_RESULTS, caption = "Resultados BLASTP")
}

# Selección NUCLEÓTIDOS
cli::cli_alert_info("Selecciona carpeta de resultados TBLASTN (Nucleótidos)...")
DIR_IN_ADN <- if(length(dirs_nucl) > 0) {
  rstudioapi::selectDirectory(path = tail(dirs_nucl, 1), caption = "Resultados TBLASTN")
} else {
  rstudioapi::selectDirectory(path = DIR_RESULTS, caption = "Resultados TBLASTN")
}

if (is.null(DIR_IN_PROT) | is.null(DIR_IN_ADN)) cli::cli_abort("❌ Debes seleccionar ambas carpetas.")

# --- 2. CONFIGURACIÓN DE SALIDA (TRAZABILIDAD TOTAL) ---
# ==============================================================================
# Extraemos el nombre de las carpetas de entrada (ej: "orto_AT2G..._20260209")
nombre_input_prot <- fs::path_file(DIR_IN_PROT)
nombre_input_adn  <- fs::path_file(DIR_IN_ADN)

# Creamos un nombre descriptivo que diga DE DÓNDE vienen los datos
# Estructura: "Maestro__PROT-[OrigenProt]__ADN-[OrigenADN]"
nombre_consolidado <- paste0(
  "Maestro_PROT-", nombre_input_prot, 
  "_ADN-", nombre_input_adn
)

# Limpieza por si los nombres son muy largos (Windows tiene límite de 260 caracteres)
# Si el nombre resultante es gigante, lo cortamos un poco por seguridad
if(nchar(nombre_consolidado) > 150) {
  nombre_consolidado <- paste0(
    "Maestro_PROT-", str_sub(nombre_input_prot, 1, 30), "...",
    "_ADN-", str_sub(nombre_input_adn, 1, 30), "...",
    "_", format(Sys.time(), "%H%M%S") # Timestamp corto
  )
}

DIR_BASE_OUT <- fs::path(
  DIR_RESULTS, 
  "Proyecto4_Procesamiento_BLASTs", # Tu excelente cambio
  nombre_consolidado
)

DIR_OUT_PROT <- fs::path(DIR_BASE_OUT, "Proteinas_Top3")
DIR_OUT_ADN  <- fs::path(DIR_BASE_OUT, "Nucleotidos_Top3")

fs::dir_create(DIR_OUT_PROT, recurse = TRUE)
fs::dir_create(DIR_OUT_ADN, recurse = TRUE)

cli::cli_alert_success("📂 Salida configurada con Trazabilidad:")
cli::cli_text("{.path {DIR_BASE_OUT}}")
# --- 3. FUNCIÓN MAESTRA (CON BARRA CLÁSICA) ---
# ==============================================================================
procesar_top3 <- function(dir_in, dir_out, tipo) {
  cli::cli_h1(paste0("PROCESANDO ", tipo))
  
  # Prefijo flexible: Acepta "HITS_" y "HITS_BLASTP_"
  prefijo <- if(tipo == "Prot") "^HITS_" else "^HITS_TBLASTN_"
  
  files <- fs::dir_ls(dir_in, glob = "*.csv")
  files <- files[stringr::str_detect(fs::path_file(files), prefijo)]
  
  if(length(files) == 0) {
    cli::cli_alert_warning("⚠️ No se encontraron archivos en {.path {dir_in}}")
    return(NULL)
  }
  
  # Extraer nombres de genes
  genes <- unique(stringr::str_extract(fs::path_file(files), "(?<=_vs_).+(?=_Query|\\.csv)"))
  genes <- genes[!is.na(genes)]
  
  cli::cli_alert_info("Genes a procesar: {length(genes)}")
  
  # --- CAMBIO: BARRA DE PROGRESO CLÁSICA ---
  pb <- txtProgressBar(min = 0, max = length(genes), style = 3)
  
  for(i in seq_along(genes)) {
    setTxtProgressBar(pb, i) # Actualiza la barra suavemente
    g <- genes[i]
    
    # Filtrar archivos de este gen
    fs_gen <- files[stringr::str_detect(files, fixed(paste0("_vs_", g)))]
    if(length(fs_gen) == 0) next
    
    # Consolidar
    df_consolidado <- purrr::map_dfr(fs_gen, function(f) {
      tryCatch({
        d <- read_csv(f, show_col_types = FALSE)
        if(nrow(d) == 0) return(NULL)
        return(d)
      }, error = function(e) NULL)
    })
    
    # Procesar Top 3
    if(nrow(df_consolidado) > 0) {
      df_final <- df_consolidado %>%
        mutate(
          bitscore = as.numeric(bitscore),
          evalue = as.numeric(evalue),
          Query_Cov = if("Query_Cov" %in% names(.)) as.numeric(Query_Cov) else as.numeric(Query_Coverage)
        ) %>%
        filter(evalue < 1e-5, Query_Cov >= 30) %>%
        group_by(Especie) %>% 
        arrange(desc(bitscore)) %>% 
        mutate(
          Rank = row_number(),
          Max_BS = max(bitscore),
          Ratio_Local = round(bitscore/Max_BS, 3)
        ) %>% 
        filter(Rank <= 3) %>% 
        ungroup() %>%
        select(Especie, GeneID_Clean, Rank, Bitscore = bitscore, Ratio_Local, Cobertura = Query_Cov, evalue, sseqid)
      
      # Guardar
      nombre_master <- paste0(if(tipo == "Prot") "MASTER_PROT_" else "MASTER_ADN_", g, ".csv")
      write_csv(df_final, fs::path(dir_out, nombre_master))
    }
  }
  close(pb) # Cierra la barra correctamente
  cli::cli_alert_success("✅ {length(genes)} tablas maestras generadas para {tipo}.")
}

# --- 4. EJECUCIÓN ---
# ==============================================================================
procesar_top3(DIR_IN_PROT, DIR_OUT_PROT, "Prot")
procesar_top3(DIR_IN_ADN,  DIR_OUT_ADN,  "ADN")

cli::cli_h1("RESUMEN GLOBAL")
cli::cli_text("Se han generado tablas filtradas (Top 3 hits).")
cli::cli_alert_info("📂 Resultados finales en: {.path {DIR_BASE_OUT}}")






