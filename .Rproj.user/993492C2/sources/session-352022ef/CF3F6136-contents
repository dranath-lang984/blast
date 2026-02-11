




# ==============================================================================
# SCRIPT: 03_Blast_Nucleotidos_Evidence_v9_FinalUX.R
# DESC: TBLASTN masivo (Proteína vs Transcritos).
# MEJORAS: Reporte final detallado idéntico al de BLASTP.
# ==============================================================================

if (!require("pacman")) install.packages("pacman")
pacman::p_load(fs, tidyverse, tools, utils, rstudioapi, cli, janitor)

# --- 1. DETECCIÓN BLAST (ShortPath Fix) ---
# ==============================================================================
detectar_blast <- function() {
  sys_blast <- Sys.which("tblastn")
  found_path <- ""
  
  if (nzchar(sys_blast)) {
    found_path <- fs::path_dir(sys_blast)
  } else if (Sys.info()[["sysname"]] == "Windows") {
    candidates <- fs::dir_ls("C:/Program Files/NCBI", glob = "*blast*", type = "directory")
    if (length(candidates) > 0) {
      bin_path <- fs::path(tail(candidates, 1), "bin")
      if (fs::file_exists(fs::path(bin_path, "tblastn.exe"))) found_path <- bin_path
    }
  }
  
  if (found_path == "") cli::cli_abort("❌ CRÍTICO: No se encontró 'tblastn'.")
  
  if (Sys.info()[["sysname"]] == "Windows") {
    return(utils::shortPathName(found_path))
  } else {
    return(found_path)
  }
}

PATH_BLAST_BIN <- detectar_blast()
cli::cli_alert_success("✅ BLAST Configurado: {.path {PATH_BLAST_BIN}}")

get_tool <- function(tool) {
  exe <- if (Sys.info()[["sysname"]] == "Windows") paste0(tool, ".exe") else tool
  fs::path(PATH_BLAST_BIN, exe)
}

# --- 2. INPUTS ---
# ==============================================================================
cli::cli_alert_info("Selecciona carpeta de Queries (Proteínas)...")
DIR_QUERIES <- rstudioapi::selectDirectory(caption = "Carpeta de Queries")
if (is.null(DIR_QUERIES)) cli::cli_abort("❌ Cancelado.")

buscar_raiz <- function(path) {
  path <- fs::path(path)
  for (i in 1:5) {
    if (fs::dir_exists(fs::path(path, "data", "Genomas"))) return(path)
    path <- fs::path_dir(path)
    if (path == fs::path_dir(path)) break
  }
  return(NULL)
}

PROYECTO_ROOT <- buscar_raiz(DIR_QUERIES)
if (is.null(PROYECTO_ROOT)) PROYECTO_ROOT <- rstudioapi::selectDirectory(caption = "Raíz del Proyecto")

DIR_GENOMAS <- fs::path(PROYECTO_ROOT, "data", "Genomas")
DIR_INDICES <- fs::path(PROYECTO_ROOT, "data", "BLAST_Indices_Nucl")
TIMESTAMP   <- format(Sys.time(), "%Y%m%d_%H%M%S")
DIR_SALIDA  <- fs::path(PROYECTO_ROOT, "results", "Proyecto3_Blast_Nucleotidos", paste0(basename(DIR_QUERIES), "_", TIMESTAMP))

fs::dir_create(DIR_INDICES)
fs::dir_create(DIR_SALIDA, recurse = TRUE)

# --- 3. PARÁMETROS ---
PARAMS <- list(
  EVALUE      = 1e-5,
  THREADS     = 6,
  MAX_HITS    = 10,
  OUT_FMT_STR = "6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore qlen slen",
  COLS_NAMES  = c("qseqid", "sseqid", "pident", "length", "mismatch", "gapopen", 
                  "qstart", "qend", "sstart", "send", "evalue", "bitscore", "qlen", "slen")
)

# --- 4. INDEXADO ---
# ==============================================================================
cli::cli_h1("1. VERIFICANDO ÍNDICES (TRANSCRITOS)")
especies <- fs::dir_ls(DIR_GENOMAS, type = "directory")
db_map <- list()

for (sp in especies) {
  sp_name <- fs::path_file(sp)
  db_out  <- fs::path(DIR_INDICES, sp_name)
  
  fa_gz <- fs::path(sp, "transcritos_primarios.fa.gz")
  fa_plano <- fs::path(sp, "transcritos_primarios.fa")
  input <- if (fs::file_exists(fa_gz)) fa_gz else if (fs::file_exists(fa_plano)) fa_plano else NULL
  
  if (is.null(input)) {
    cli::cli_alert_warning("⚠️ Skip {sp_name}: No hay transcritos.")
    next
  }
  
  input_safe <- if(Sys.info()[["sysname"]] == "Windows") utils::shortPathName(input) else input
  
  if (!fs::file_exists(paste0(db_out, ".nin"))) {
    cli::cli_text("🔨 Indexando {sp_name}...")
    cmd <- paste(get_tool("makeblastdb"), "-in", input_safe, "-dbtype nucl", "-out", db_out, "-title", sp_name, "-parse_seqids")
    system(cmd, ignore.stdout = TRUE)
  }
  db_map[[sp_name]] <- db_out
}

# --- 5. EJECUCIÓN TBLASTN ---
# ==============================================================================
cli::cli_h1("2. EJECUTANDO TBLASTN")
queries <- fs::dir_ls(DIR_QUERIES, regexp = "\\.(fasta|fa)$")
if (length(queries) == 0) cli::cli_abort("❌ No hay queries FASTA.")

resumen_hits <- tibble()
archivos_generados <- 0
total_steps <- length(queries) * length(db_map)
pb <- txtProgressBar(min = 0, max = total_steps, style = 3)
counter <- 0

for (q_file in queries) {
  q_name <- fs::path_ext_remove(fs::path_file(q_file))
  q_safe <- if(Sys.info()[["sysname"]] == "Windows") utils::shortPathName(q_file) else q_file
  
  for (sp_name in names(db_map)) {
    counter <- counter + 1
    setTxtProgressBar(pb, counter)
    
    db_path <- db_map[[sp_name]]
    tmp_out <- fs::path(DIR_SALIDA, paste0("tmp_", sp_name, "_", q_name, ".txt"))
    
    cmd <- paste(
      get_tool("tblastn"),
      "-query", q_safe,
      "-db", db_path,
      "-out", tmp_out,
      "-evalue", PARAMS$EVALUE,
      "-num_threads", PARAMS$THREADS,
      "-max_target_seqs", PARAMS$MAX_HITS,
      "-outfmt", shQuote(PARAMS$OUT_FMT_STR)
    )
    
    system(cmd, ignore.stdout = TRUE, ignore.stderr = TRUE)
    
    hits_count <- 0
    if (fs::file_exists(tmp_out) && fs::file_size(tmp_out) > 0) {
      try({
        df <- read_tsv(tmp_out, col_names = PARAMS$COLS_NAMES, show_col_types = FALSE)
        if (nrow(df) > 0) {
          hits_count <- nrow(df)
          df_clean <- df %>%
            mutate(
              Especie = sp_name,
              GeneID_Clean = str_extract(sseqid, "^[^\\s]+"), 
              Query_Cov = round((length/qlen)*100, 1)
            ) %>%
            select(Especie, GeneID_Clean, everything()) %>%
            arrange(desc(bitscore))
          
          write_csv(df_clean, fs::path(DIR_SALIDA, paste0("HITS_TBLASTN_", sp_name, "_vs_", q_name, ".csv")))
          archivos_generados <- archivos_generados + 1
        }
      })
    }
    if (fs::file_exists(tmp_out)) fs::file_delete(tmp_out)
    resumen_hits <- bind_rows(resumen_hits, tibble(Query=q_name, Especie=sp_name, Hits=hits_count))
  }
}

close(pb)

# --- 6. REPORTE FINAL ---
# ==============================================================================
cli::cli_h1("🏁 REPORTE FINAL")
csv_resumen <- fs::path(DIR_SALIDA, "Resumen_General_TBLASTN.csv")
write_csv(resumen_hits, csv_resumen)

if (archivos_generados > 0) {
  cli::cli_alert_success("✅ TBLASTN COMPLETADO EXITOSAMENTE")
  cli::cli_text("📊 Estadísticas:")
  cli::cli_ul()
  cli::cli_li("Total Queries procesados: {length(queries)}")
  cli::cli_li("Total Especies analizadas: {length(db_map)}")
  cli::cli_li("Archivos de Hits generados: {archivos_generados}")
  cli::cli_end()
  
  cli::cli_alert_info("📂 Los resultados están en la carpeta:")
  cli::cli_text("{.path {DIR_SALIDA}}")
  cli::cli_alert_info("📄 Revisa el archivo resumen global:")
  cli::cli_text("{.path {csv_resumen}}")
  
  # Matriz rápida
  print(resumen_hits %>% pivot_wider(names_from = Especie, values_from = Hits, values_fill = 0))
} else {
  cli::cli_alert_danger("🚨 0 Hits. Algo falló (o no hay homología a nivel de ADN).")
}









