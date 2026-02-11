


#######################







# ==============================================================================
# SCRIPT: 05_Generar_Figuras_v16_FinalCosmetic.R
# DESC: Visualizador Evolutivo Final.
# ESTILO: Minimalismo Científico (Cuadrícula tenue, encabezados grises, Eje Y 0.1).
# ==============================================================================

if (!require("pacman")) install.packages("pacman")
pacman::p_load(tidyverse, ggrepel, fs, stringr, scales, utils, rstudioapi, cli)

# --- 1. SELECCIÓN DE CARPETAS (Modo Manual Seguro) ---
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
if (is.null(PROYECTO_ROOT)) PROYECTO_ROOT <- rstudioapi::selectDirectory(caption = "Raíz del Proyecto")
DIR_RESULTS <- fs::path(PROYECTO_ROOT, "results")

path_sugerido <- fs::dir_ls(fs::path(DIR_RESULTS, "Proyecto4_Procesamiento_BLASTs"), type = "directory") %>% tail(1)
if(length(path_sugerido) == 0) path_sugerido <- DIR_RESULTS

cli::cli_h1("SELECCIÓN DE DATOS")

# Selección PROTEÍNAS
DIR_PROT <- rstudioapi::selectDirectory(
  path = if(dir_exists(fs::path(path_sugerido, "Proteinas_Top3"))) fs::path(path_sugerido, "Proteinas_Top3") else path_sugerido,
  caption = "Selecciona Proteinas_Top3"
)

# Selección NUCLEÓTIDOS
DIR_ADN <- rstudioapi::selectDirectory(
  path = if(dir_exists(fs::path(path_sugerido, "Nucleotidos_Top3"))) fs::path(path_sugerido, "Nucleotidos_Top3") else path_sugerido,
  caption = "Selecciona Nucleotidos_Top3"
)

if (is.null(DIR_PROT) | is.null(DIR_ADN)) cli::cli_abort("❌ Cancelado. Se requieren ambas carpetas.")

# Salida
TIMESTAMP <- format(Sys.time(), "%Y%m%d_%H%M%S")
DIR_FIGS  <- fs::path(PROYECTO_ROOT, "figures", paste0("Figuras_Finales_", TIMESTAMP))
fs::dir_create(DIR_FIGS)

# --- 2. DICCIONARIO DE ESPECIES ---
# ==============================================================================
meta <- tribble(
  ~Orden, ~ID, ~Label, ~Group,
  1,  "P.vulgaris_v2.1",      "P.vulgaris",      "1. Frijol y Cercanos",
  2,  "P.lunatus_V1",         "P.lunatus",       "1. Frijol y Cercanos",
  3,  "V.unguiculata_v1.2",   "V.unguiculata",   "1. Frijol y Cercanos",
  4,  "G.max_Wm82.a4.v1",     "G.max (Soya)",    "2. WGD (Soya)",
  5,  "M.truncatula_Mt4.0v1", "M.truncatula",    "3. Hologalegina",
  6,  "T.repens_1.0",         "T.repens",        "3. Hologalegina",
  7,  "C.arietinum_v1.0",     "C.arietinum",     "3. Hologalegina",
  8,  "L.japonicus_Lj1.0v1",  "L.japonicus",     "3. Hologalegina",
  9,  "A.hypogaea_v1.0",      "A.hypogaea",      "4. Leguminosa Basal",
  10, "F.vesca_v4.0.a2",      "F.vesca",         "5. Rosaceae",
  11, "P.persica_v2.1",       "P.persica",       "5. Rosaceae",
  12, "R.argutus_v1.2",       "R.argutus",       "5. Rosaceae",
  13, "Q.rubra_v2.1",         "Q.rubra",         "6. Fabids",
  14, "C.sativus_v1.0",       "C.sativus",       "6. Fabids",
  15, "A.thaliana_Araport11", "A.thaliana",      "7. Modelo",
  16, "V.vinifera_v2.1",      "V.vinifera",      "8. Eudicotas Basales",
  17, "C.canadensis_V3.1",    "C.canadensis",    "8. Eudicotas Basales",
  18, "O.sativa_v7.0",        "O.sativa",        "9. Monocotiledóneas",
  19, "Z.mays_v5.0.55",       "Z.mays",          "9. Monocotiledóneas"
)

# --- 3. FUNCIÓN DE GRAFICADO (ESTÉTICA FINAL) ---
# ==============================================================================
plot_phylo <- function(dir_in, tipo) {
  files <- fs::dir_ls(dir_in, glob = "*.csv")
  if(length(files) == 0) return()
  
  out_folder <- fs::path(DIR_FIGS, tipo)
  fs::dir_create(out_folder)
  
  cli::cli_h1(paste0("GRAFICANDO: ", tipo))
  pb <- txtProgressBar(min = 0, max = length(files), style = 3)
  
  for(i in seq_along(files)) {
    setTxtProgressBar(pb, i)
    f <- files[i]
    dat <- read_csv(f, show_col_types = FALSE)
    if(nrow(dat) == 0) next
    
    # 1. Recuperar nombre del gen
    gen <- stringr::str_extract(fs::path_file(f), "(?<=MASTER_[A-Z]{3,4}_).+(?=\\.csv)")
    
    merged <- inner_join(dat, meta, by=c("Especie"="ID"))
    if(nrow(merged) == 0) next
    
    # 2. Cálculos y Etiquetas
    max_bs <- max(merged$Bitscore, na.rm=T)
    
    # Lógica de reordenamiento centrada en el mejor hit (Tu lógica original)
    prot_ord <- merged %>% filter(Bitscore == max_bs) %>% pull(Orden) %>% head(1)
    
    df <- merged %>% 
      mutate(Ord_Fin = ifelse(Orden == prot_ord, 0, Orden)) %>% 
      arrange(Ord_Fin) %>%
      mutate(
        Label = factor(Label, levels=unique(Label)), 
        Group = factor(Group, levels=unique(meta$Group))
      ) %>%
      mutate(Rel_BS = Bitscore/max_bs) %>%
      mutate(
        Class = case_when(
          Rank == 1 ~ "Ortólogo (Mejor)", 
          Rank > 1 & Ratio_Local >= 0.85 ~ "Parálogo (Cercano)", 
          TRUE ~ "Homólogo (Distante)"
        )
      ) %>%
      mutate(Class = factor(Class, levels=c("Ortólogo (Mejor)","Parálogo (Cercano)","Homólogo (Distante)"))) %>%
      # FIX CRÍTICO: Usar GeneID_Clean para que no falle
      mutate(Tag = paste0(GeneID_Clean, "\n(", sprintf("%.2f", Rel_BS), ")")) # 2 decimales es más limpio
    
    # --- 3. GGPLOT COSMÉTICO ---
    p <- ggplot(df, aes(x=Label, y=Rel_BS)) +
      
      # A) LÍNEAS GUÍA (Thresholds)
      geom_hline(yintercept = 1.0, linetype="solid", color="grey92", size=0.6) +
      geom_hline(yintercept = 0.85, linetype="dotted", color="#E74C3C", alpha=0.4, size=0.4) +
      
      # B) CONEXIÓN VERTICAL (Tu estilo preferido)
      # Conecta los puntos de la misma especie (Lollipop Stem)
      geom_line(aes(group=Label), color="grey80", linewidth=0.4) +
      
      # C) PUNTOS
      geom_point(data=subset(df, Rank > 1), aes(y=Rel_BS), color="grey70", alpha=0.6, size=1.8) +
      geom_point(data=subset(df, Rank == 1), aes(color=Class, size=Cobertura), alpha=1) +
      
      # D) ETIQUETAS ELEGANTES
      # Best Hit
      geom_text_repel(
        data=subset(df, Rank == 1), 
        aes(label=Tag), 
        size=2.2, fontface="bold", color="grey10", 
        direction="y", box.padding=0.6, min.segment.length = 0
      ) +
      # Secondary Hits (Más pequeños y tenues)
      geom_text_repel(
        data=subset(df, Rank > 1), 
        aes(label=Tag), 
        size=1.8, fontface="italic", color="grey50", 
        direction="y", box.padding=0.2, min.segment.length = 0.2
      ) +
      
      # E) PANELES Y EJES
      facet_grid(.~Group, scales="free_x", space="free") +
      
      # Eje Y: 0 a 1.05 (espacio para etiqueta), Saltos de 0.1
      scale_y_continuous(
        limits = c(0, 1.05), 
        breaks = seq(0, 1.0, 0.1),
        labels = number_format(accuracy = 0.1), # Muestra 0.1, 0.2... no porcentajes
        expand = expansion(mult = c(0, 0.02))
      ) +
      
      scale_color_manual(values=c("#2E86C1", "#E74C3C", "#95A5A6")) +
      scale_size_continuous(range = c(2, 5)) +
      
      # F) TEMA PERSONALIZADO (Lo que pediste)
      theme_bw(base_size = 11) + 
      theme(
        # Texto ejes: Elegante y legible
        axis.text.x = element_text(angle=45, hjust=1, vjust=1, face="italic", size=9, color="grey30"),
        axis.text.y = element_text(size=9, color="grey30"),
        axis.title.y = element_text(size=10, face="bold", color="grey30"),
        
        # Leyenda
        legend.position = "bottom",
        legend.title = element_text(size=9, face="bold", color="grey30"),
        legend.text = element_text(size=9, color="grey30"),
        
        # Encabezados (Facets): Gris muy claro, borde sutil
        strip.background = element_rect(fill="#F5F5F5", color="grey85", size=0.5),
        strip.text = element_text(face="bold", size=8, color="grey20"),
        
        # Cuadrícula: Tenue pero visible en Major, oculta en Minor
        panel.grid.major.y = element_line(color="grey92", size=0.3), # Líneas horizontales tenues
        panel.grid.major.x = element_line(color="grey95", size=0.2, linetype="dotted"), # Líneas verticales muy tenues
        panel.grid.minor = element_blank(),
        
        # Borde del panel
        panel.border = element_rect(color="grey70", fill=NA, size=0.5)
      ) +
      
      labs(
        title = paste0("Perfil Evolutivo: ", gen),
        subtitle = paste0("Análisis: ", tipo, " | Similitud Normalizada (1.0 = Máximo Histórico)"),
        y = "Indice de Similitud (Bitscore Relativo)", 
        x = "", 
        color = "Categoría", 
        size = "Cobertura"
      )
    
    # Guardar PDF Panorámico
    ggsave(fs::path(out_folder, paste0("Phylo_", gen, ".pdf")), p, width=18, height=9)
  }
  close(pb)
  cli::cli_alert_success("✅ {length(files)} figuras en {.path {out_folder}}")
}

# --- 4. EJECUCIÓN ---
# ==============================================================================
plot_phylo(DIR_PROT, "Proteinas")
plot_phylo(DIR_ADN, "Nucleotidos")

cli::cli_alert_success("🎉 ¡PROCESO FINALIZADO!")
cli::cli_text("Gráficos listos en: {.path {DIR_FIGS}}")








