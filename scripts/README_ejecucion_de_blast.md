#  Pipeline_de_Análisis_de_Ortólogos

##### **Proyecto:** BLAST  
##### **Objetivo:** Este repositorio contiene un flujo de trabajo bioinformático automatizado para la identificación, filtrado y visualización de ortólogos en genomas de 19 genomas de plantas mediante **BLASTP** y **TBLASTN**. Está diseñado para conservar un estrutura universal que permite el analsis masivo de 19 genomas diferentes al mismo tipo que se mantiene la trazabilidad mediante *timestamps* para evitar la sobrescritura de datos.
##### **Autor:** Laboratorio Genomica Funcional de Leguminosas
##### **Fuente de Datos:** [Phytozome v13/v14 para todas las especies](https://phytozome-next.jgi.doe.gov/) [INRAE solo para *Medicago truncatula A17*](https://medicago.toulouse.inra.fr/MtrunA17r5.0-ANR/)  
##### **Última Actualización:** 06-02-2026  

## Tabla de Contenidos
1. [Requisitos del Sistema](#-requisitos-del-sistema)
2. [Estructura del Proyecto](#-estructura-del-proyecto)
3. [Flujo de Trabajo (Scripts)](#-flujo-de-trabajo)
4. [Ejecución Paso a Paso](#-ejecución-paso-a-paso)
5. [Notas Técnicas](#-notas-técnicas)
6. [Troubleshooting](#-troubleshooting)

---

## Requisitos del Sistema

### Software Base
* **R:** Versión **4.2.0** o superior (Probado en 4.3.2).
* **NCBI BLAST+:** Versión 2.13.0+ (Debe estar en el PATH del sistema).  

### Librerías de R (Dependencias)
El script gestiona la instalación automática de **9 paquetes**:

| Fuente | Paquete |
| :--- | :--- | 
| **CRAN** | `tidyverse` | 
| **CRAN** | `fs` | 
| **CRAN** | `rstudioapi` | 
| **CRAN** | `cli` | 
| **CRAN** | `janitor` | 
| **CRAN** | `ggrepel` | 
| **CRAN** | `scales` | 
| **CRAN** | `pacman` | 
| **Bioc** | `Biostrings` | 

---

## Estructura del Proyecto

Para que la automatización funcione, mantén esta estructura de carpetas:


PROYECTO_RAIZ/

├── data/Genomas/  
├── figures/                     
├── scripts/  
├── results/  
├── instalar_blast/  
└── results/           


---

## Flujo de Trabajo

### **01. Extracción de Queries**
* **Script:** `01_Extraer_Queries_Smart_v2.R`
* **Función:** Lee el CSV de entrada y extrae las secuencias de aminoácidos correspondientes desde los genomas fuente.
* **Input:** Archivo `.csv` (el archivo que contiene los genes a analizar) estrictamente formateado con dos columnas obligatorias: `gene_id` y `especie`.
* **Output:** Carpeta en `results/` con archivos `.fasta` individuales para cada gen.

#### Estructura Obligatoria del CSV
El archivo a analizar `XXXXXXXX.csv` (cualquier nombre) con los genes de interes debe seguir este **formato exacto**:

| gene_id | especie |
| :--- | :--- |
| `AT2G01060.1` | `A.thaliana_Araport11` |
| `Phvul.006G134700.1` | `P.vulgaris_v2.1` |
| `Glyma.09G017400.1` | `G.max_Wm82.a4.v1` |

###### **¡Atención!**
###### El texto en la columna **`especie`** indica la version de genoma que en donde se buscara el ID por lo cual debe ser **IDÉNTICO** (letra por letra) al nombre de la carpeta en `data/Genomas/`. Cualquier variación (espacios, mayúsculas) causará error.
###### Se debe asegurar de que cada ID tenga anotado el correspondiente nombre de genoma en la columna `especie` . En caso de no tenerlo causará error.
###### Asegure de no repetir IDs, este script **no extrae secuencias de ISOFORMAS, solo extrae la seceuncia primaria de cada gen**. En caso de repetir IDs causará error. 

---

#### Catálogo de Nombres Válidos 
En esta tabla se encuentran los nombres exactos para el uso en la columna `especie`. Asegúrese que sean compatibles para la versión de ID utilizada:

| Clado | Nombre |
| :--- | :--- |
| **Frijol** | `P.vulgaris_v2.1` |
| | `P.lunatus_V1` |
| | `V.unguiculata_v1.2` |
| **Soya** | `G.max_Wm82.a4.v1` |
| **Hologalegina** | `M.truncatula_Mt4.0v1` |
| | `M.truncatula_A17_v5.0` |
| | `T.repens_1.0` |
| | `C.arietinum_v1.0` |
| | `L.japonicus_Lj1.0v1` |
| **Basal** | `A.hypogaea_v1.0` |
| **Rosaceae** | `F.vesca_v4.0.a2` |
| | `P.persica_v2.1` |
| | `R.argutus_v1.2` |
| **Fabids** | `Q.rubra_v2.1` |
| | `C.sativus_v1.0` |
| **Modelo** | `A.thaliana_Araport11` |
| **Eudicotas** | `V.vinifera_v2.1` |
| | `C.canadensis_V3.1` |
| **Monocots** | `O.sativa_v7.0` |
| | `Z.mays_v5.0.55` |

---

### **02. BLASTP (Proteínas)**
* **Script:** `02_Blast_Proteinas.R`
* **Función:** Ejecuta **BLASTP** (Protein-Protein o la secuencia de aminoacidos contra la seceuncia de aminoacidos) contra los 20 genomas de 19 especies.
* **Output:** Archivos .csv por cada gen contra cada genoma (20 .csv por gen)  `HITS_BLASTP_...csv`(estos csv generados siempre tendran este formato de inicio + el ID del genvs el genoma) con los Top 10 hits del blast crudos.
* **Detalles Clave:** En este paso se genera índices de BLAST automáticament en la carpeta `data/BLAST_Indices_Prot`, esta carpeta no se debe borrar.

###### **Notas** Los archivos .csv generados del análisis BLASTP se encontrarán en una carpeta dentro de resultados llamada: `Proyecto2_Blast_Proteinas/`. Dentro de esta carpeta se generará una carpeta única para cada análisis llevado a cabo por este script (`02_Blast_Proteinas.R`) que tendrá el nombre del archivo analizado seguido de la fecha y hora en la que se ejecuto el script

---

### **03. TBLASTN (Nucleótidos)**
* **Script:** `03_Blast_Nucleotidos.R`
* **Función:** Ejecuta **TBLASTN** (Protein-Transcripts o la secuencia de aminoacidos contra la seceuncia de nucleotidos) contra los 20 genomas de 19 especies.
* **Output:** Archivos .csv por cada gen contra cada genoma (20 .csv por gen) `HITS_TBLASTN_...csv`. (estos csv generados siempre tendran este formato de inicio + el ID del gen vs el genoma) con los Top 10 hits del blast crudos.
* **Detalles Clave:** En este paso tambien se genera índices de BLAST automáticament en la carpeta `data/BLAST_Indices_Nucl`, esta carpeta no se debe borrar.

###### **Notas** Los archivos .csv generados del análisis BLASTN se encontrarán en una carpeta dentro de resultados llamada: `Proyecto3_Blast_Nucleotidos/`. Dentro de esta carpeta se generará una carpeta única para cada análisis llevado a cabo por este script (`03_Blast_Nucleotidos.R`) que tendrá el nombre del archivo analizado seguido de la fecha y hora en la que se ejecuto el script

---

### **04. Procesamiento de Resultados**
* **Script:** `04_Procesar_Resultados.R`
* **Función:** Limpia y filtra los resultados crudos (10 por cada uno de los ID vs cada genoma).
* **Output:** Tablas limpias (`MASTER_PROT_GenXXXX.csv`) con el **Top 3** tanto de nucleotidos como de proteinas de hits de cada ID por especie.
* **Filtros Aplicados:** Mediante los E-value < 1e-5, query Coverage

###### **Notas** En este paso se hace preprocesamiento (para la posterior generación de figuras) de los datos del BLASTP y BLASTN por lo cual si se desea se pueden tomar estos datos y exportar individualmente o en conjunto para hacer análisis específicos (se pueden tomar las 20 especies o solo 1, con los 10 o solo el ID best hit). Este paso es solo una opción para la generación de las figuras posteriores.

---

### **05. Visualización Evolutiva**
* **Script:** `05_Generar_Figuras.R`
* **Función:** Genera figuras con en donde se observa los mejores candidatos a ortologos de cada ID con 20 genomas.
* **Output:** Archivos PDF panorámicos en `figures/`.
* **Características de las figuras:**
    * **Normalización:** Bitscore relativo (0.0 - 1.0) respecto al mejor hit global.
    * **Clasificación:** Distingue visualmente entre el best hit, potencial **Ortólogo** (Negrita) y **Parálogos** (Gris).
    * **Agrupación:** Organiza las especies por clados evolutivos (Frijol, Soya, Rosáceas, etc.).

---


## Ejecución Paso a Paso

1.  **Prepara:** Despues de copiar y renombrar los archivos de los genomas en `data/Genomas` y tu lista de genes (**recuerda que tiene que tener columna de ID y columna de Genoma que especifica a que genoma pertenece**) en `genes_interes.csv`.
2.  **Ejecuta Script 01:** Selecciona tu CSV. Revisa y si hubo genes perdidos (porque puede estar mal anaotado o no corresponder con la version de genoma). Este script generara los *Queries* en un archivo fasta para cada gen
3.  **Ejecuta Script 02:** Selecciona la carpeta de *Queries* generada en el paso 1.
4.  **Ejecuta Script 03:** Selecciona la misma carpeta de *Queries* generada en el paso 1.
5.  **Ejecuta Script 04:** Selecciona las carpetas de resultados de los pasos 2 (Prot) y 3 (ADN).
6.  **Ejecuta Script 05:** Selecciona las carpetas maestras generadas en el paso 4 y se obtendran las figuras

---

## Notas

* **Es totalmente compatible con Windows** 
* **Trazabilidad:** Las carpetas de salida incluyen la fecha y hora (`YYYYMMDD_HHMMSS`) para mantener un historial de ejecuciones sin sobrescribir datos previos.

---

## Posibles problemas que pueden presentarse

* **Error: "blastp not found":** Asegúrate de que la ruta a `bin` de NCBI BLAST+ esté en la variables de entorno (revise cuidadosmente la configuracion en el archivo `README_instalacion_blast.md` en la carpeta `instalar_blast`). Si no, el script intentará buscar en `C:/Program Files/NCBI`, pero es mejor tenerlo en el PATH.
* **Gráficas vacías:** Verifica que los nombres de las carpetas en `data/Genomas` coincidan **exactamente** con la columna `ID` en el diccionario meta del Script 05.
* **0 Hits en BLAST:** Revisa si tus archivos `.fasta` de genomas tienen las secuencias correctamente formateadas y no están corruptos.

---

## Limitaciones 

* **NOTA** Hasta el momento no es automatico el reducir el numero de genomas que se comparan durante la generacion de las figuras por lo que es limitado a la personalización. 





