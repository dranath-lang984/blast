# Registro_de_Datos_para_la_Estandarización

##### **Proyecto:** Obtención de Datos Crudos de Genomas  
##### **Objetivo:** En este archivo `Registro_de_Datos_para_la_Estandarización.md` se explica detalladamente los pasos a seguir para descargar y renombrar los archivos crudos de los genomas de distintas plantas. De esta manera, se estandarizan los nombres y rutas de los archivos, lo cual asegura la reproducibilidad y eficiencia en la aplicacion de scripts masivos posteriores.
##### **Autor:** Laboratorio Genomica Funcional de Leguminosas
##### **Fuente de Datos:** [Phytozome v13/v14 para todas las especies](https://phytozome-next.jgi.doe.gov/) [INRAE solo para *Medicago truncatula A17*](https://medicago.toulouse.inra.fr/MtrunA17r5.0-ANR/)  
##### **Última Actualización:** 06-02-2026  


># Protocolo 

## &nbsp; 1. Descarga de Datos

#### &nbsp;&nbsp;&nbsp; a) Datos crudos de cada genoma:
##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Se descargan manualmente de [Phytozome](https://phytozome-next.jgi.doe.gov/) (o repositorios alternos como [INRAE](https://medicago.toulouse.inra.fr/MtrunA17r5.0-ANR/) para ***A17***). Se deben descargar cuatro tipos de archivos crudos por cada genoma. A continuación se explica el propósito de cada uno, basado en su contenido y aplicaciones.

---

##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Archivos renombrados como `anotacion.gff3.gz`  
- Contienen la **anotación estructural y funcional** del genoma en formato **GFF3** (*General Feature Format 3*).  
- Incluye metadatos de:  
  - Posicion de *genes*, *exones*, *regiones codificantes (CDS)*, *transcritos (mRNA)*  
  - Identificadores de genes (locus) y nombres funcionales  
  - Términos *GO (Gene Ontology)*  
  - Dominios proteicos (*PFAM*)  
- Aplicacion:  
  - Mapear la arquitectura genómica  
  - Realizar análisis funcional

---

##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Archivos renombrados como `genoma.fa.gz`
- Contienen la **secuencia íntegra del genoma** en formato **FASTA** (típicamente en *softmasked*).  
- Incluye:  
  - Todos los cromosomas y scaffolds
  - Intrones, exones  
  - Regiones intergénicas  
- Aplicacion:  
  - Extraer subsecuencias específicas por coordenadas (como las regiones promotoras)

---

##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Archivos renombrados como `proteinas.fa.gz`
- Contienen las **secuencias aminoacídicas de proteínas** en formato **FASTA**.  
- Incluye: 
  - Transcritos principales (sin isoformas alternativos)  
  - IDs y descripciones funcionales  
- Aplicacion:  
  - Análisis de similitud evolutiva a nivel aminoácido (*BLASTp*)  
  - Construcción de árboles filogenéticos (*PhyML*)  
  - Análisis de dominios (*HMMER*)

---

##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Archivos renombrados como `transcritos_primarios.fa.gz`
- Contienen las **secuencias nucleotídicas de transcritos primarios maduros** en formato **FASTA**.  
- Incluye: 
  - Transcritos principales codificantes  (*cDNA*, con exones spliced y UTRs) 
- Aplicaciones:  
  - Análisis de similitud a nivel nucleotídico (*BLASTn*)  
  - Alineamientos de secuencias (*Clustal Omega*)

---


#### &nbsp;&nbsp;&nbsp; b) Almacenamiento en un directorio especifico
##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Estos archivos se almacenan en`data/Phytozome_bruto` y **no se deben modificar** los nombres originales para preservar la trazabilidad y asegurar la coincidencia de las rutas utilizadas por el script `00_Organizador_Genomas.R` que se encarga de renombrar estos archivos para su posterior uso en script masivos y reproducibles. 

**Nota:** Para verificar que se estan descargando los archivos correctos se debe de consultar la tabla y buscar los archivos con los cuatro nombres exactos para cada genoma de interes que se deben descargar. 

**Nota:** Bajo ninguna circunstancia edite manualmente los archivos dentro de `data/Phytozome_bruto`o `data/Genomas`, evite abrir los archivos para evitar corrupcion de los datos

---

## &nbsp; 2. Tabla de Mapeo (Trazabilidad)
##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; La siguiente tabla relaciona el nombre estandarizado utilizado en los scripts de análisis con el archivo original de Phytozome (versión específica). Incluye el tipo de transcritos primarios para completitud. La columna "Versión Detectada" (chequeada el 06-02-2026) indica la versión usada y nota updates potenciales para refrescar datos. Usa la tabla para verificar el origen y estado de los datos crudos antes de ejecutar el script `00_Organizador_Genomas.R`

| Carpeta (Especie/Version)        | Tipo de Archivo | Ruta y Nombre Estandarizado de los Datos Crudos      | Nombre Original del Archivo  (Fuente)                        | Versión del archivo                     | Fuente     |
|----------------------------------|-----------------|------------------------------------------------------|--------------------------------------------------------------|----------------------------------------|------------|
| **A.hypogaea_v1.0**              | Anotación       | `Genomas/A.hypogaea_v1.0/anotacion.gff3.gz`          | `Ahypogaea_530_v1.0.gene.gff3.gz`                            | *Arachis hypogaea v1.0*| [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ahypogaea&expanded=530&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/A.hypogaea_v1.0/genoma.fa.gz`               | `Ahypogaea_530_v1.0.softmasked.fa.gz`                        | *Arachis hypogaea v1.0*| [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ahypogaea&expanded=530&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/A.hypogaea_v1.0/proteinas.fa.gz`            | `Ahypogaea_530_v1.0.protein_primaryTranscriptOnly.fa.gz`     | *Arachis hypogaea v1.0*| [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ahypogaea&expanded=530&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/A.hypogaea_v1.0/transcritos_primarios.fa.gz`| `Ahypogaea_530_v1.0.transcript_primaryTranscriptOnly.fa.gz`  | *Arachis hypogaea v1.0*| [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ahypogaea&expanded=530&phytozome_version=14)  |
| **A.thaliana_Araport11**         | Anotación       | `Genomas/A.thaliana_Araport11/anotacion.gff3.gz`     | `Athaliana_447_Araport11.gene.gff3.gz`                       | *Arabidopsis thaliana Araport11* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Athaliana&phytozome_version=14&expanded=Phytozome-447)  |
|                                  | Genoma          | `Genomas/A.thaliana_Araport11/genoma.fa.gz`          | `Athaliana_447_TAIR10.fa.gz`                                 | *Arabidopsis thaliana Araport11*       | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Athaliana&phytozome_version=14&expanded=Phytozome-447)  |
|                                  | Proteínas       | `Genomas/A.thaliana_Araport11/proteinas.fa.gz`       | `Athaliana_447_Araport11.protein_primaryTranscriptOnly.fa.gz`| *Arabidopsis thaliana Araport11*       | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Athaliana&phytozome_version=14&expanded=Phytozome-447)   |
|                                  | Transcritos     | `Genomas/A.thaliana_Araport11/transcritos_primarios.fa.gz` | `Athaliana_447_Araport11.transcript_primaryTranscriptOnly.fa.gz` | *Arabidopsis thaliana Araport11* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Athaliana&phytozome_version=14&expanded=Phytozome-447)   |
| **C.arietinum_v1.0**             | Anotación       | `Genomas/C.arietinum_v1.0/anotacion.gff3.gz`         | `Carietinum_492_v1.0.gene.gff3.gz`                           | *Cicer arietinum v1.0*      | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Carietinum&phytozome_version=14&expanded=Phytozome-492)  |
|                                  | Genoma          | `Genomas/C.arietinum_v1.0/genoma.fa.gz`              | `Carietinum_492_v1.0.softmasked.fa.gz`                       | *Cicer arietinum v1.0*      | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Carietinum&phytozome_version=14&expanded=Phytozome-492)  |
|                                  | Proteínas       | `Genomas/C.arietinum_v1.0/proteinas.fa.gz`           | `Carietinum_492_v1.0.protein_primaryTranscriptOnly.fa.gz`    | *Cicer arietinum v1.0*      | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Carietinum&phytozome_version=14&expanded=Phytozome-492)  |
|                                  | Transcritos     | `Genomas/C.arietinum_v1.0/transcritos_primarios.fa.gz` | `Carietinum_492_v1.0.transcript_primaryTranscriptOnly.fa.gz` | *Cicer arietinum v1.0*    | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Carietinum&phytozome_version=14&expanded=Phytozome-492)  |
| **C.canadensis_V3.1**            | Anotación       | `Genomas/C.canadensis_V3.1/anotacion.gff3.gz`        | `Ccanadensis_705_V3.1.gene.gff3.gz`                          | *Cercis canadensis V3.1*                 | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ccanadensis&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/C.canadensis_V3.1/genoma.fa.gz`             | `Ccanadensis_705_V3.0.softmasked.fa.gz`                      | *Cercis canadensis V3.1*                 | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ccanadensis&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/C.canadensis_V3.1/proteinas.fa.gz`          | `Ccanadensis_705_V3.1.protein_primaryTranscriptOnly.fa.gz`   | *Cercis canadensis V3.1*                   | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ccanadensis&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/C.canadensis_V3.1/transcritos_primarios.fa.gz` | `Ccanadensis_705_V3.1.transcript_primaryTranscriptOnly.fa.gz` | *Cercis canadensis V3.1*               | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ccanadensis&phytozome_version=14)  |
| **C.sativus_v1.0**               | Anotación       | `Genomas/C.sativus_v1.0/anotacion.gff3.gz`           | `Csativus_122_v1.0.gene.gff3.gz`                             | *Cucumis sativus v1.0*      | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Csativus&phytozome_version=14&expanded=Phytozome-122)  |
|                                  | Genoma          | `Genomas/C.sativus_v1.0/genoma.fa.gz`                | `Csativus_122_v1.softmasked.fa.gz`                           | *Cucumis sativus v1.0*      | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Csativus&phytozome_version=14&expanded=Phytozome-122)  |
|                                  | Proteínas       | `Genomas/C.sativus_v1.0/proteinas.fa.gz`             | `Csativus_122_v1.0.protein_primaryTranscriptOnly.fa.gz`      | *Cucumis sativus v1.0*      | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Csativus&phytozome_version=14&expanded=Phytozome-122)  |
|                                  | Transcritos     | `Genomas/C.sativus_v1.0/transcritos_primarios.fa.gz` | `Csativus_122_v1.0.transcript_primaryTranscriptOnly.fa.gz`   | *Cucumis sativus v1.0*      | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Csativus&phytozome_version=14&expanded=Phytozome-122)  |
| **F.vesca_v4.0.a2**              | Anotación       | `Genomas/F.vesca_v4.0.a2/anotacion.gff3.gz`          | `Fvesca_677_v4.0.a2.gene.gff3.gz`                            | *Fragaria vesca v4.0.a2*                  | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Fvesca&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/F.vesca_v4.0.a2/genoma.fa.gz`               | `Fvesca_677_v4.0.a1.softmasked.fa.gz`                        | *Fragaria vesca v4.0.a2*                  | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Fvesca&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/F.vesca_v4.0.a2/proteinas.fa.gz`            | `Fvesca_677_v4.0.a2.protein_primaryTranscriptOnly.fa.gz`     | *Fragaria vesca v4.0.a2*                  | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Fvesca&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/F.vesca_v4.0.a2/transcritos_primarios.fa.gz`| `Fvesca_677_v4.0.a2.transcript_primaryTranscriptOnly.fa.gz`  | *Fragaria vesca v4.0.a2*                  | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Fvesca&phytozome_version=14)  |
| **G.max_Wm82.a4.v1**             | Anotación       | `Genomas/G.max_Wm82.a4.v1/anotacion.gff3.gz`         | `Gmax_508_Wm82.a4.v1.gene.gff3.gz`                           | *Glycine max Wm82.a4.v1* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Gmax&expanded=508&phytozome_version=14) |
|                                  | Genoma          | `Genomas/G.max_Wm82.a4.v1/genoma.fa.gz`              | `Gmax_508_v4.0.softmasked.fa.gz`                             | *Glycine max Wm82.a4.v1* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Gmax&expanded=508&phytozome_version=14) |
|                                  | Proteínas       | `Genomas/G.max_Wm82.a4.v1/proteinas.fa.gz`           | `Gmax_508_Wm82.a4.v1.protein_primaryTranscriptOnly.fa.gz`    | *Glycine max Wm82.a4.v1* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Gmax&expanded=508&phytozome_version=14) |
|                                  | Transcritos     | `Genomas/G.max_Wm82.a4.v1/transcritos_primarios.fa.gz` | `Gmax_508_Wm82.a4.v1.transcript_primaryTranscriptOnly.fa.gz` | *Glycine max Wm82.a4.v1* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Gmax&expanded=508&phytozome_version=14) |
| **L.japonicus_Lj1.0v1**          | Anotación       | `Genomas/L.japonicus_Lj1.0v1/anotacion.gff3.gz`      | `Ljaponicus_571_Lj1.0v1.gene.gff3.gz`                        | *Lotus japonicus Lj1.0v1*                  | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ljaponicus&expanded=571&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/L.japonicus_Lj1.0v1/genoma.fa.gz`           | `Ljaponicus_571_Lj1.0.fa.gz`                                 | *Lotus japonicus Lj1.0v1*                  | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ljaponicus&expanded=571&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/L.japonicus_Lj1.0v1/proteinas.fa.gz`        | `Ljaponicus_571_Lj1.0v1.protein_primaryTranscriptOnly.fa.gz` | *Lotus japonicus Lj1.0v1*                  | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ljaponicus&expanded=571&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/L.japonicus_Lj1.0v1/transcritos_primarios.fa.gz` | `Ljaponicus_571_Lj1.0v1.transcript_primaryTranscriptOnly.fa.gz` | *Lotus japonicus Lj1.0v1*             | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ljaponicus&expanded=571&phytozome_version=14) |
| **M.truncatula_A17_v5.0**        | Anotación       | `Genomas/M.truncatula_A17_v5.0/anotacion.gff3.gz`    | `MtrunA17r5.0-ANR-EGN-r1.9.gff3`                             | *MtrunA17r5.0-ANR*                | [INRAE](https://medicago.toulouse.inra.fr/MtrunA17r5.0-ANR/)      |
|                                  | Genoma          | `Genomas/M.truncatula_A17_v5.0/genoma.fa.gz`         | `MtrunA17r5.0-20161119-ANR.genome.fasta`                     | *MtrunA17r5.0-ANR*                | [INRAE](https://medicago.toulouse.inra.fr/MtrunA17r5.0-ANR/)      |
|                                  | Proteínas       | `Genomas/M.truncatula_A17_v5.0/proteinas.fa.gz`      | `MtrunA17r5.0-ANR-EGN-r1.9.prot.fasta`                       | *MtrunA17r5.0-ANR*                | [INRAE](https://medicago.toulouse.inra.fr/MtrunA17r5.0-ANR/)      |
|                                  | Transcritos     | `Genomas/M.truncatula_A17_v5.0/transcritos_primarios.fa.gz` | `MtrunA17r5.0-ANR-EGN-r1.9.mrna.fasta`                | *MtrunA17r5.0-ANR*                | [INRAE](https://medicago.toulouse.inra.fr/MtrunA17r5.0-ANR/)      |
| **M.truncatula_Mt4.0v1**         | Anotación       | `Genomas/M.truncatula_Mt4.0v1/anotacion.gff3.gz`     | `Mtruncatula_285_Mt4.0v1.gene.gff3.gz`                       | *Medicago truncatula Mt4.0v1* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Mtruncatula&phytozome_version=14) |
|                                  | Genoma          | `Genomas/M.truncatula_Mt4.0v1/genoma.fa.gz`          | `Mtruncatula_285_Mt4.0.softmasked.fa.gz`                     | *Medicago truncatula Mt4.0v1* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Mtruncatula&phytozome_version=14) |
|                                  | Proteínas       | `Genomas/M.truncatula_Mt4.0v1/proteinas.fa.gz`       | `Mtruncatula_285_Mt4.0v1.protein_primaryTranscriptOnly.fa.gz`| *Medicago truncatula Mt4.0v1* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Mtruncatula&phytozome_version=14) |
|                                  | Transcritos     | `Genomas/M.truncatula_Mt4.0v1/transcritos_primarios.fa.gz` | `Mtruncatula_285_Mt4.0v1.transcript_primaryTranscriptOnly.fa.gz` | *Medicago truncatula Mt4.0v1* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Mtruncatula&phytozome_version=14) |
| **O.sativa_v7.0**                | Anotación       | `Genomas/O.sativa_v7.0/anotacion.gff3.gz`            | `Osativa_323_v7.0.gene.gff3.gz`                              | *Oryza sativa v7.0* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Osativa&phytozome_version=14) |
|                                  | Genoma          | `Genomas/O.sativa_v7.0/genoma.fa.gz`                 | `Osativa_323_v7.0.softmasked.fa.gz`                          | *Oryza sativa v7.0* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Osativa&phytozome_version=14) |
|                                  | Proteínas       | `Genomas/O.sativa_v7.0/proteinas.fa.gz`              | `Osativa_323_v7.0.protein_primaryTranscriptOnly.fa.gz`       | *Oryza sativa v7.0* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Osativa&phytozome_version=14) |
|                                  | Transcritos     | `Genomas/O.sativa_v7.0/transcritos_primarios.fa.gz`  | `Osativa_323_v7.0.transcript_primaryTranscriptOnly.fa.gz`    | *Oryza sativa v7.0* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Osativa&phytozome_version=14) |
| **P.lunatus_V1**                 | Anotación       | `Genomas/P.lunatus_V1/anotacion.gff3.gz`             | `Plunatus_563_V1.gene.gff3.gz`                               | *Phaseolus lunatus V1*                       | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Plunatus&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/P.lunatus_V1/genoma.fa.gz`                  | `Plunatus_563_V1.fa.gz`                                      | *Phaseolus lunatus V1*                       | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Plunatus&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/P.lunatus_V1/proteinas.fa.gz`               | `Plunatus_563_V1.protein_primaryTranscriptOnly.fa.gz`        | *Phaseolus lunatus V1*                       | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Plunatus&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/P.lunatus_V1/transcritos_primarios.fa.gz`   | `Plunatus_563_V1.transcript_primaryTranscriptOnly.fa.gz`     | *Phaseolus lunatus V1*                       | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Plunatus&phytozome_version=14)  |
| **P.persica_v2.1**               | Anotación       | `Genomas/P.persica_v2.1/anotacion.gff3.gz`           | `Ppersica_298_v2.1.gene.gff3.gz`                             | *Prunus persica v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ppersica&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/P.persica_v2.1/genoma.fa.gz`                | `Ppersica_298_v2.0.softmasked.fa.gz`                         | *Prunus persica v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ppersica&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/P.persica_v2.1/proteinas.fa.gz`             | `Ppersica_298_v2.1.protein_primaryTranscriptOnly.fa.gz`      | *Prunus persica v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ppersica&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/P.persica_v2.1/transcritos_primarios.fa.gz` | `Ppersica_298_v2.1.transcript_primaryTranscriptOnly.fa.gz`   | *Prunus persica v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Ppersica&phytozome_version=14)  |
| **P.vulgaris_v2.1**              | Anotación       | `Genomas/P.vulgaris_v2.1/anotacion.gff3.gz`          | `Pvulgaris_442_v2.1.gene.gff3.gz`                            | *Phaseolus vulgaris v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Pvulgaris&phytozome_version=14&expanded=Phytozome-442)  |
|                                  | Genoma          | `Genomas/P.vulgaris_v2.1/genoma.fa.gz`               | `Pvulgaris_442_v2.0.softmasked.fa.gz`                        | *Phaseolus vulgaris v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Pvulgaris&phytozome_version=14&expanded=Phytozome-442)  |
|                                  | Proteínas       | `Genomas/P.vulgaris_v2.1/proteinas.fa.gz`            | `Pvulgaris_442_v2.1.protein_primaryTranscriptOnly.fa.gz`     | *Phaseolus vulgaris v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Pvulgaris&phytozome_version=14&expanded=Phytozome-442)  |
|                                  | Transcritos     | `Genomas/P.vulgaris_v2.1/transcritos_primarios.fa.gz`| `Pvulgaris_442_v2.1.transcript_primaryTranscriptOnly.fa.gz`  | *Phaseolus vulgaris v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Pvulgaris&phytozome_version=14&expanded=Phytozome-442)  |
| **Q.rubra_v2.1**                 | Anotación       | `Genomas/Q.rubra_v2.1/anotacion.gff3.gz`             | `Qrubra_687_v2.1.gene.gff3.gz`                               | *Quercus rubra v2.1*                    | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Qrubra&phytozome_version=14&expanded=Phytozome-687)  |
|                                  | Genoma          | `Genomas/Q.rubra_v2.1/genoma.fa.gz`                  | `Qrubra_687_v2.0.softmasked.fa.gz`                           | *Quercus rubra v2.1*                    | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Qrubra&phytozome_version=14&expanded=Phytozome-687)  |
|                                  | Proteínas       | `Genomas/Q.rubra_v2.1/proteinas.fa.gz`               | `Qrubra_687_v2.1.protein_primaryTranscriptOnly.fa.gz`        | *Quercus rubra v2.1*                    | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Qrubra&phytozome_version=14&expanded=Phytozome-687)  |
|                                  | Transcritos     | `Genomas/Q.rubra_v2.1/transcritos_primarios.fa.gz`   | `Qrubra_687_v2.1.transcript_primaryTranscriptOnly.fa.gz`     | *Quercus rubra v2.1*                    | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Qrubra&phytozome_version=14&expanded=Phytozome-687)  |
| **R.argutus_v1.2**               | Anotación       | `Genomas/R.argutus_v1.2/anotacion.gff3.gz`           | `Rargutus_840_v1.2.gene.gff3.gz`                             | *Rubus argutus v1.2*           | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Rargutus&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/R.argutus_v1.2/genoma.fa.gz`                | `Rargutus_840_v1.2.softmasked.fa.gz`                         | *Rubus argutus v1.2*           | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Rargutus&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/R.argutus_v1.2/proteinas.fa.gz`             | `Rargutus_840_v1.2.protein_primaryTranscriptOnly.fa.gz`      | *Rubus argutus v1.2*           | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Rargutus&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/R.argutus_v1.2/transcritos_primarios.fa.gz` | `Rargutus_840_v1.2.transcript_primaryTranscriptOnly.fa.gz`   | *Rubus argutus v1.2*           | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Rargutus&phytozome_version=14)  |
| **T.repens_1.0**                 | Anotación       | `Genomas/T.repens_1.0/anotacion.gff3.gz`             | `Trepens_865_1.0.gene.gff3.gz`                               | *Trifolium repens 1.0*           | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Trepens&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/T.repens_1.0/genoma.fa.gz`                  | `Trepens_865_1.0.softmasked.fa.gz`                           | *Trifolium repens 1.0*           | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Trepens&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/T.repens_1.0/proteinas.fa.gz`               | `Trepens_865_1.0.protein_primaryTranscriptOnly.fa.gz`        | *Trifolium repens 1.0*           | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Trepens&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/T.repens_1.0/transcritos_primarios.fa.gz`   | `Trepens_865_1.0.transcript_primaryTranscriptOnly.fa.gz`     | *Trifolium repens 1.0*           | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Trepens&phytozome_version=14)  |
| **V.unguiculata_v1.2**           | Anotación       | `Genomas/V.unguiculata_v1.2/anotacion.gff3.gz`       | `Vunguiculata_540_v1.2.gene.gff3.gz`                         | *Vigna unguiculata v1.2*                     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Vunguiculata&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/V.unguiculata_v1.2/genoma.fa.gz`            | `Vunguiculata_540_v1.0.softmasked.fa.gz`                     | *Vigna unguiculata v1.2*                     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Vunguiculata&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/V.unguiculata_v1.2/proteinas.fa.gz`         | `Vunguiculata_540_v1.2.protein_primaryTranscriptOnly.fa.gz`  | *Vigna unguiculata v1.2*                     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Vunguiculata&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/V.unguiculata_v1.2/transcritos_primarios.fa.gz` | `Vunguiculata_540_v1.2.transcript_primaryTranscriptOnly.fa.gz` | *Vigna unguiculata v1.2*               | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Vunguiculata&phytozome_version=14)  |
| **V.vinifera_v2.1**              | Anotación       | `Genomas/V.vinifera_v2.1/anotacion.gff3.gz`          | `Vvinifera_457_v2.1.gene.gff3.gz`                            | *Vitis vinifera v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Vvinifera&phytozome_version=14&expanded=Phytozome-457)  |
|                                  | Genoma          | `Genomas/V.vinifera_v2.1/genoma.fa.gz`               | `Vvinifera_457_Genoscope.12X.fa.gz`                          | *Vitis vinifera v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Vvinifera&phytozome_version=14&expanded=Phytozome-457)  |
|                                  | Proteínas       | `Genomas/V.vinifera_v2.1/proteinas.fa.gz`            | `Vvinifera_457_v2.1.protein_primaryTranscriptOnly.fa.gz`     | *Vitis vinifera v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Vvinifera&phytozome_version=14&expanded=Phytozome-457)  |
|                                  | Transcritos     | `Genomas/V.vinifera_v2.1/transcritos_primarios.fa.gz`| `Vvinifera_457_v2.1.transcript_primaryTranscriptOnly.fa.gz`  | *Vitis vinifera v2.1*     | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Vvinifera&phytozome_version=14&expanded=Phytozome-457)  |
| **Z.mays_v5.0.55**               | Anotación       | `Genomas/Z.mays_v5.0.55/anotacion.gff3.gz`           | `Zmays_833_Zm-B73-REFERENCE-NAM-5.0.55.gene.gff3.gz`         | *Zea mays Zm-B73-REFERENCE-NAM-5.0.55*                  | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Zmays&phytozome_version=14)  |
|                                  | Genoma          | `Genomas/Z.mays_v5.0.55/genoma.fa.gz`                | `Zmays_833_Zm-B73-REFERENCE-NAM-5.0.softmasked.fa.gz`        | *Zea mays Zm-B73-REFERENCE-NAM-5.0.55*                  | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Zmays&phytozome_version=14)  |
|                                  | Proteínas       | `Genomas/Z.mays_v5.0.55/proteinas.fa.gz`             | `Zmays_833_Zm-B73-REFERENCE-NAM-5.0.55.protein_primaryTranscriptOnly.fa.gz` | *Zea mays Zm-B73-REFERENCE-NAM-5.0.55*    | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Zmays&phytozome_version=14)  |
|                                  | Transcritos     | `Genomas/Z.mays_v5.0.55/transcritos_primarios.fa.gz` | `Zmays_833_Zm-B73-REFERENCE-NAM-5.0.55.transcript_primaryTranscriptOnly.fa.gz` | *Zea mays Zm-B73-REFERENCE-NAM-5.0.55* | [Phytozome](https://data.jgi.doe.gov/refine-download/phytozome?organism=Zmays&phytozome_version=14)  |

---

## &nbsp; 3. Ejecución del script para la estandarización 
##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Busca el script llamado `00_Organizador_Genomas.R` en la dirección `data/` y ejecutalo **Verifica el tener los archivos crudos de los genomas con los nombres correspondientes para evitar errores**
### Estructura de Directorios esperada  
##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; Si el script `data/00_Organizador_Genomas.R` funciono generá en `data/Genomas/` lo la siguiente estructura para cada especie-genoma:

/data/Genomas/{Especie por ejemplo A.hypogaea_v1.0}/  
├── anotacion.gff3.gz      
├── genoma.fa.gz           
├── proteinas.fa.gz       
├── transcritos_primarios.fa.gz  

**Nota:** En la columna "Ruta y Nombre Estandarizado", se lista la versión comprimida`.gz`

---

## &nbsp; 4. Validación
##### &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; El script `data/00_Organizador_Genomas.R` hace la verificación de la integridad de los archivos copiados y renombrados



