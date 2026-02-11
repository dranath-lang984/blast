# Guía de Instalación y Configuración de NCBI BLAST+

##### **Proyecto:** Instalación y Configuración de BLAST+  
##### **Objetivo:** Para los scripts de este proyecto de R funcionen, cada computadora necesita tener correctamente instalado BLAST+ (Basic Local Alignment Search Tool ). Sigue **exactamente** estos pasos para instalarlo y conectarlo con RStudio.
##### **Autor:** Laboratorio Genomica Funcional de Leguminosas  
##### **Fuente de Datos:** [NCBI](https://blast.ncbi.nlm.nih.gov/doc/blast-help/downloadblastdata.html)
##### **Última Actualización:** 06-02-2026 

---

## Paso 1: Descarga Oficial

###  Busca en el navegador "Index of blast executables" que es el sitio oficial de descargas del NCBI:
#### A) Para ir al sitio de descargas y documentación de BLAST+ puedes hacer **[click aquí](https://blast.ncbi.nlm.nih.gov/doc/blast-help/downloadblastdata.html)**. Si eliges este opcion tienes que hacer clic en el inlace `https://ftp.ncbi.nlm.nih.gov/blast/executables/blast+/LATEST/`
    
   ![Captura de pantalla de la pagina de documentación de BLAST+_NCBI. Has clic en el enlace remarcado](img/blast_download.png)

   
#### B) Para ir directamente al sitio de descargas BLAST+ (**Index of blast executables**) puedes hacer **[click aquí](https://ftp.ncbi.nlm.nih.gov/blast/executables/blast+/LATEST/)**. En el caso de Windows busca la version con terminacion **`-win64.exe`** actualmente para 6-02-2026 es: **`ncbi-blast-2.17.0+-win64.exe`** y descargala. 
**¡Nota!** Los los archivos con terminación `.tar.gz` o `.rpm` son para Linux/Mac
  
   ![Captura de pantalla de la pagina donde se descarga el ejecutable de BLAST+_NCBI. Has clic en el enlace remarcado](img/blast_executables.png)
   
---

## Paso 2: Instalación

1.  Ejecuta el archivo `.exe` que se descargo y acepta los términos y condiciones.

   ![Captura de pantalla de la ejecucion del programa](img/execeutable.png)

**¡IMPORTANTE!** Fíjate bien en la ruta de instalación (installation directory) no modifiques la ruta de istalacion, solo haz clic en **Install** y luego **Close**. ya que es clave para que el archivo se lea correctamente por R.

![Captura del instalador mostrando la ruta por defecto](img/Install.png)

---

## Paso 3: Configuración del PATH de R

Para que RStudio usar el programa BLAST, se debe indicar la ruta de ejecució.

1.  Presiona la tecla **Windows** y escribe: **`Editar las variables de entorno del sistema`**.
3.  Haz clic en el botón **`Variables de entorno...`**
4.  En el cuadro de abajo **`Variables del sistema`** busca la fila llamada **`Path`** y haz doble clic sobre ella para editar.
5.  Haz clic en el botón **`Nuevo`** que esta a la derecha y pega la ruta a la carpeta mas `bin` de tu instalación. Debería verse así:
    * `C:\Program Files\NCBI\blast-2.16.0+\bin`
6.  Haz clic en **`Aceptar`** en todas las ventanas para guardar.  

**Nota:** Asegúrate de que la ruta termine en `\bin`

![Captura de pantalla donde se edita Path en Windows](img/blast_env_var.png)

---

## Paso 4: Verificación Final

1.  **Reinicia RStudio** Para que cargue la nueva configuración ciérralo y ábrelo de nuevo.

2.  Para verificar que funciono todo perfectamente copia y pega este código en tu consola para verificar:

```r 
#Copia a partir de aquí 
if(nzchar(Sys.which("blastp"))) {
  message("✅ ¡INSTALACIÓN CORRECTA! RStudio ya puede usar BLAST.")
} else {
  message("❌ ERROR: RStudio no encuentra BLAST. Revisa el Paso 3.")
}
#Hasta aquí 
