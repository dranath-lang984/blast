
# ==============================================================================
# SCRIPT: 00_ORGANIZADOR_GENOMAS_OPTIMIZADO.R
# Descripción: Organiza, estandariza y verifica genomas (Tolerante a faltantes).
# ==============================================================================

# --- 1. Cargar / Instalar paquetes necesarios ---
pkgs <- c("rstudioapi", "fs", "dplyr", "purrr", "stringr", "tibble", "R.utils", "cli")
for (pkg in pkgs) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    install.packages(pkg, quiet = TRUE)
    library(pkg, character.only = TRUE)
  }
}
cli::cli_rule("INICIO DEL PROCESO")
cli::cli_alert_info("Organizador de Genomas - Versión Optimizada v2")

# --- 2. Seleccionar carpeta de origen ---
if (interactive()) {
  origen_dir <- rstudioapi::selectDirectory(caption = "Selecciona la carpeta 'Phytozome_bruto'")
} else {
  cli::cli_alert_warning("Modo no interactivo: Asegúrate de configurar la ruta manualmente si falla.")
  origen_dir <- NULL  # O define una ruta default si quieres
}
if (is.null(origen_dir)) {
  cli::cli_abort("❌ Operación cancelada: No seleccionaste ninguna carpeta.")
}
origen_dir <- fs::path(origen_dir)
base_dir <- fs::path_dir(origen_dir)
dest_dir <- fs::path(base_dir, "Genomas")
cli::cli_alert_success("✅ Origen: {.path {origen_dir}}")
cli::cli_alert_success("📂 Destino: {.path {dest_dir}}")
if (!dir_exists(dest_dir)) dir_create(dest_dir, recurse = TRUE)

# --- 3. Definir el plan maestro (mapeo de renombres) ---
plan_maestro <- tribble(
  ~especie, ~nombre_local, ~archivo_original,
  
  # --- BLOQUE A17 de INRAE (archivos descomprimidos originalmente) ---
  "M.truncatula_A17_v5.0", "anotacion.gff3.gz", "MtrunA17r5.0-ANR-EGN-r1.9.gff3",
  "M.truncatula_A17_v5.0", "genoma.fa.gz", "MtrunA17r5.0-20161119-ANR.genome.fasta",
  "M.truncatula_A17_v5.0", "proteinas.fa.gz", "MtrunA17r5.0-ANR-EGN-r1.9.prot.fasta",
  "M.truncatula_A17_v5.0", "transcritos_primarios.fa.gz", "MtrunA17r5.0-ANR-EGN-r1.9.mrna.fasta",
  
  # --- BLOQUE PHYTOZOME (archivos en .gz) ---
  "A.hypogaea_v1.0", "anotacion.gff3.gz", "Ahypogaea_530_v1.0.gene.gff3.gz",
  "A.hypogaea_v1.0", "genoma.fa.gz", "Ahypogaea_530_v1.0.softmasked.fa.gz",
  "A.hypogaea_v1.0", "proteinas.fa.gz", "Ahypogaea_530_v1.0.protein_primaryTranscriptOnly.fa.gz",
  "A.hypogaea_v1.0", "transcritos_primarios.fa.gz", "Ahypogaea_530_v1.0.transcript_primaryTranscriptOnly.fa.gz",
  
  "A.thaliana_Araport11", "anotacion.gff3.gz", "Athaliana_447_Araport11.gene.gff3.gz",
  "A.thaliana_Araport11", "genoma.fa.gz", "Athaliana_447_TAIR10.fa.gz",
  "A.thaliana_Araport11", "proteinas.fa.gz", "Athaliana_447_Araport11.protein_primaryTranscriptOnly.fa.gz",
  "A.thaliana_Araport11", "transcritos_primarios.fa.gz", "Athaliana_447_Araport11.transcript_primaryTranscriptOnly.fa.gz",
  
  "C.arietinum_v1.0", "anotacion.gff3.gz", "Carietinum_492_v1.0.gene.gff3.gz",
  "C.arietinum_v1.0", "genoma.fa.gz", "Carietinum_492_v1.0.softmasked.fa.gz",
  "C.arietinum_v1.0", "proteinas.fa.gz", "Carietinum_492_v1.0.protein_primaryTranscriptOnly.fa.gz",
  "C.arietinum_v1.0", "transcritos_primarios.fa.gz", "Carietinum_492_v1.0.transcript_primaryTranscriptOnly.fa.gz",
  
  "C.canadensis_V3.1", "anotacion.gff3.gz", "Ccanadensis_705_V3.1.gene.gff3.gz",
  "C.canadensis_V3.1", "genoma.fa.gz", "Ccanadensis_705_V3.0.softmasked.fa.gz",
  "C.canadensis_V3.1", "proteinas.fa.gz", "Ccanadensis_705_V3.1.protein_primaryTranscriptOnly.fa.gz",
  "C.canadensis_V3.1", "transcritos_primarios.fa.gz", "Ccanadensis_705_V3.1.transcript_primaryTranscriptOnly.fa.gz",
  
  "C.sativus_v1.0", "anotacion.gff3.gz", "Csativus_122_v1.0.gene.gff3.gz",
  "C.sativus_v1.0", "genoma.fa.gz", "Csativus_122_v1.softmasked.fa.gz",
  "C.sativus_v1.0", "proteinas.fa.gz", "Csativus_122_v1.0.protein_primaryTranscriptOnly.fa.gz",
  "C.sativus_v1.0", "transcritos_primarios.fa.gz", "Csativus_122_v1.0.transcript_primaryTranscriptOnly.fa.gz",
  
  "F.vesca_v4.0.a2", "anotacion.gff3.gz", "Fvesca_677_v4.0.a2.gene.gff3.gz",
  "F.vesca_v4.0.a2", "genoma.fa.gz", "Fvesca_677_v4.0.a1.softmasked.fa.gz",
  "F.vesca_v4.0.a2", "proteinas.fa.gz", "Fvesca_677_v4.0.a2.protein_primaryTranscriptOnly.fa.gz",
  "F.vesca_v4.0.a2", "transcritos_primarios.fa.gz", "Fvesca_677_v4.0.a2.transcript_primaryTranscriptOnly.fa.gz",
  
  "G.max_Wm82.a4.v1", "anotacion.gff3.gz", "Gmax_508_Wm82.a4.v1.gene.gff3.gz",
  "G.max_Wm82.a4.v1", "genoma.fa.gz", "Gmax_508_v4.0.softmasked.fa.gz",
  "G.max_Wm82.a4.v1", "proteinas.fa.gz", "Gmax_508_Wm82.a4.v1.protein_primaryTranscriptOnly.fa.gz",
  "G.max_Wm82.a4.v1", "transcritos_primarios.fa.gz", "Gmax_508_Wm82.a4.v1.transcript_primaryTranscriptOnly.fa.gz",
  
  "L.japonicus_Lj1.0v1", "anotacion.gff3.gz", "Ljaponicus_571_Lj1.0v1.gene.gff3.gz",
  "L.japonicus_Lj1.0v1", "genoma.fa.gz", "Ljaponicus_571_Lj1.0.fa.gz",
  "L.japonicus_Lj1.0v1", "proteinas.fa.gz", "Ljaponicus_571_Lj1.0v1.protein_primaryTranscriptOnly.fa.gz",
  "L.japonicus_Lj1.0v1", "transcritos_primarios.fa.gz", "Ljaponicus_571_Lj1.0v1.transcript_primaryTranscriptOnly.fa.gz",
  
  "M.truncatula_Mt4.0v1", "anotacion.gff3.gz", "Mtruncatula_285_Mt4.0v1.gene.gff3.gz",
  "M.truncatula_Mt4.0v1", "genoma.fa.gz", "Mtruncatula_285_Mt4.0.softmasked.fa.gz",
  "M.truncatula_Mt4.0v1", "proteinas.fa.gz", "Mtruncatula_285_Mt4.0v1.protein_primaryTranscriptOnly.fa.gz",
  "M.truncatula_Mt4.0v1", "transcritos_primarios.fa.gz", "Mtruncatula_285_Mt4.0v1.transcript_primaryTranscriptOnly.fa.gz",
  
  "O.sativa_v7.0", "anotacion.gff3.gz", "Osativa_323_v7.0.gene.gff3.gz",
  "O.sativa_v7.0", "genoma.fa.gz", "Osativa_323_v7.0.softmasked.fa.gz",
  "O.sativa_v7.0", "proteinas.fa.gz", "Osativa_323_v7.0.protein_primaryTranscriptOnly.fa.gz",
  "O.sativa_v7.0", "transcritos_primarios.fa.gz", "Osativa_323_v7.0.transcript_primaryTranscriptOnly.fa.gz",
  
  "P.lunatus_V1", "anotacion.gff3.gz", "Plunatus_563_V1.gene.gff3.gz",
  "P.lunatus_V1", "genoma.fa.gz", "Plunatus_563_V1.fa.gz",
  "P.lunatus_V1", "proteinas.fa.gz", "Plunatus_563_V1.protein_primaryTranscriptOnly.fa.gz",
  "P.lunatus_V1", "transcritos_primarios.fa.gz", "Plunatus_563_V1.transcript_primaryTranscriptOnly.fa.gz",
  
  "P.persica_v2.1", "anotacion.gff3.gz", "Ppersica_298_v2.1.gene.gff3.gz",
  "P.persica_v2.1", "genoma.fa.gz", "Ppersica_298_v2.0.softmasked.fa.gz",
  "P.persica_v2.1", "proteinas.fa.gz", "Ppersica_298_v2.1.protein_primaryTranscriptOnly.fa.gz",
  "P.persica_v2.1", "transcritos_primarios.fa.gz", "Ppersica_298_v2.1.transcript_primaryTranscriptOnly.fa.gz",
  
  "P.vulgaris_v2.1", "anotacion.gff3.gz", "Pvulgaris_442_v2.1.gene.gff3.gz",
  "P.vulgaris_v2.1", "genoma.fa.gz", "Pvulgaris_442_v2.0.softmasked.fa.gz",
  "P.vulgaris_v2.1", "proteinas.fa.gz", "Pvulgaris_442_v2.1.protein_primaryTranscriptOnly.fa.gz",
  "P.vulgaris_v2.1", "transcritos_primarios.fa.gz", "Pvulgaris_442_v2.1.transcript_primaryTranscriptOnly.fa.gz",
  
  "Q.rubra_v2.1", "anotacion.gff3.gz", "Qrubra_687_v2.1.gene.gff3.gz",
  "Q.rubra_v2.1", "genoma.fa.gz", "Qrubra_687_v2.0.softmasked.fa.gz",
  "Q.rubra_v2.1", "proteinas.fa.gz", "Qrubra_687_v2.1.protein_primaryTranscriptOnly.fa.gz",
  "Q.rubra_v2.1", "transcritos_primarios.fa.gz", "Qrubra_687_v2.1.transcript_primaryTranscriptOnly.fa.gz",
  
  "R.argutus_v1.2", "anotacion.gff3.gz", "Rargutus_840_v1.2.gene.gff3.gz",
  "R.argutus_v1.2", "genoma.fa.gz", "Rargutus_840_v1.2.softmasked.fa.gz",
  "R.argutus_v1.2", "proteinas.fa.gz", "Rargutus_840_v1.2.protein_primaryTranscriptOnly.fa.gz",
  "R.argutus_v1.2", "transcritos_primarios.fa.gz", "Rargutus_840_v1.2.transcript_primaryTranscriptOnly.fa.gz",
  
  "T.repens_1.0", "anotacion.gff3.gz", "Trepens_865_1.0.gene.gff3.gz",
  "T.repens_1.0", "genoma.fa.gz", "Trepens_865_1.0.softmasked.fa.gz",
  "T.repens_1.0", "proteinas.fa.gz", "Trepens_865_1.0.protein_primaryTranscriptOnly.fa.gz",
  "T.repens_1.0", "transcritos_primarios.fa.gz", "Trepens_865_1.0.transcript_primaryTranscriptOnly.fa.gz",
  
  "V.unguiculata_v1.2", "anotacion.gff3.gz", "Vunguiculata_540_v1.2.gene.gff3.gz",
  "V.unguiculata_v1.2", "genoma.fa.gz", "Vunguiculata_540_v1.0.softmasked.fa.gz",
  "V.unguiculata_v1.2", "proteinas.fa.gz", "Vunguiculata_540_v1.2.protein_primaryTranscriptOnly.fa.gz",
  "V.unguiculata_v1.2", "transcritos_primarios.fa.gz", "Vunguiculata_540_v1.2.transcript_primaryTranscriptOnly.fa.gz",
  
  "V.vinifera_v2.1", "anotacion.gff3.gz", "Vvinifera_457_v2.1.gene.gff3.gz",
  "V.vinifera_v2.1", "genoma.fa.gz", "Vvinifera_457_Genoscope.12X.fa.gz",
  "V.vinifera_v2.1", "proteinas.fa.gz", "Vvinifera_457_v2.1.protein_primaryTranscriptOnly.fa.gz",
  "V.vinifera_v2.1", "transcritos_primarios.fa.gz", "Vvinifera_457_v2.1.transcript_primaryTranscriptOnly.fa.gz",
  
  "Z.mays_v5.0.55", "anotacion.gff3.gz", "Zmays_833_Zm-B73-REFERENCE-NAM-5.0.55.gene.gff3.gz",
  "Z.mays_v5.0.55", "genoma.fa.gz", "Zmays_833_Zm-B73-REFERENCE-NAM-5.0.softmasked.fa.gz",
  "Z.mays_v5.0.55", "proteinas.fa.gz", "Zmays_833_Zm-B73-REFERENCE-NAM-5.0.55.protein_primaryTranscriptOnly.fa.gz",
  "Z.mays_v5.0.55", "transcritos_primarios.fa.gz", "Zmays_833_Zm-B73-REFERENCE-NAM-5.0.55.transcript_primaryTranscriptOnly.fa.gz"
)

# --- 4. Escanear archivos en origen y preparar plan final ---
cli::cli_alert_info("🔍 Escaneando archivos en Phytozome_bruto...")

todos_los_brutos <- list.files(origen_dir, recursive = TRUE, full.names = TRUE)

plan_final <- plan_maestro %>%
  mutate(
    path_origen = map_chr(archivo_original, ~ {
      match <- todos_los_brutos[basename(todos_los_brutos) == .x]
      if (length(match) > 0) match[1] else NA_character_
    }),
    path_destino_folder = fs::path(dest_dir, especie),
    path_dest_gz = fs::path(dest_dir, especie, nombre_local),  # Siempre .gz
    existe = !is.na(path_origen)
  ) %>%
  filter(existe)  # Procesar solo los que existen

if (nrow(plan_final) == 0) {
  cli::cli_abort("🚨 No se encontraron archivos válidos. Verifica Phytozome_bruto.")
}

faltantes <- plan_maestro %>% filter(!archivo_original %in% plan_final$archivo_original)
if (nrow(faltantes) > 0) {
  cli::cli_alert_warning("⚠️ {nrow(faltantes)} archivos no encontrados (se omiten):")
  print(faltantes %>% select(especie, archivo_original))
}

# --- 5. Ejecutar el procesamiento ---
cli::cli_alert_info("📦 Estandarizando y comprimiendo a .gz...")

pb <- txtProgressBar(min = 0, max = nrow(plan_final), style = 3)

pwalk(list(plan_final$path_destino_folder,
           plan_final$path_origen,
           plan_final$path_dest_gz,
           seq_len(nrow(plan_final))),
      function(dir_dest, origen, dest_gz, i) {
        setTxtProgressBar(pb, i)
        
        if (!dir_exists(dir_dest)) dir_create(dir_dest, recurse = TRUE)
        
        if (str_detect(origen, "\\.gz$")) {
          # Caso Phytozome: Ya .gz, solo copiar
          file_copy(origen, dest_gz, overwrite = TRUE)
        } else {
          # Caso INRAE: Plano, copiar temporal + comprimir
          temp_plano <- str_remove(dest_gz, "\\.gz$")
          file_copy(origen, temp_plano, overwrite = TRUE)
          R.utils::gzip(temp_plano, destname = dest_gz, remove = TRUE, overwrite = TRUE)
        }
      })

close(pb)

# --- 6. Verificación de integridad (Safe Mode para Windows) ---
cli::cli_alert_info("✅ Procesamiento completado. Iniciando auditoría de archivos...")

# Detectamos si gzip está disponible
gzip_disponible <- Sys.which("gzip") != ""

verificacion <- plan_final %>%
  mutate(
    existe_dest = file_exists(path_dest_gz),
    tamano_mb = ifelse(existe_dest, round(file_size(path_dest_gz) / 1e6, 2), NA_real_),
    
    # Check de integridad
    integridad_gz = ifelse(existe_dest, {
      if (gzip_disponible) {
        # Usar system2 si disponible
        res <- system2("gzip", args = c("-t", shQuote(path_dest_gz)), stdout = FALSE, stderr = FALSE)
        res == 0
      } else {
        # Fallback R-native: Intentar abrir conexión gzip (sin leer)
        tryCatch({
          con <- gzfile(path_dest_gz, open = "rb")
          on.exit(close(con))  # Asegura cierre
          readBin(con, what = "raw", n = 10)  # Leer pocos bytes para test
          TRUE
        }, error = function(e) FALSE)
      }
    }, NA),
    
    status = case_when(
      !existe_dest ~ "❌ No existe",
      is.na(tamano_mb) | tamano_mb == 0 ~ "⚠️ Vacío (0 MB)",
      is.na(integridad_gz) ~ "⚠️ Chequeo parcial (sin gzip)",
      !integridad_gz ~ "🚨 Error GZIP",
      TRUE ~ "✅ OK"
    )
  )

# Resumen Final
problemas <- verificacion %>% filter(status != "✅ OK")
if (nrow(problemas) > 0) {
  cli::cli_alert_danger("🚨 Se detectaron problemas en {nrow(problemas)} archivos:")
  print(knitr::kable(problemas %>% select(especie, nombre_local, status, tamano_mb), format = "simple"))
  # Opcional: Guardar reporte
  write_csv(problemas, fs::path(base_dir, "problemas_genomas.csv"))
  cli::cli_alert_info("Reporte de problemas guardado en 'problemas_genomas.csv'.")
} else {
  cli::cli_alert_success("¡ÉXITO! {nrow(plan_final)} archivos procesados y verificados.")
  cli::cli_alert_info("Tabla resumen: Todo está ✅ OK")
  print(knitr::kable(verificacion %>% select(especie, nombre_local, status, tamano_mb), format = "simple"))
}
if (!gzip_disponible) {
  cli::cli_alert_info("Nota: Verificación profunda GZIP omitida (no disponible en sistema). Instala Git Bash o Rtools en Windows y agrega al PATH para chequeos completos.")
}

cli::cli_rule("Fin del script")
