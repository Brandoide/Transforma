# 🦋 Transforma

**Transforma** es una poderosa herramienta nativa para macOS diseñada para facilitar la conversión universal de tus archivos multimedia, imágenes y documentos. Nacida con el fin de priorizar al 100% el entorno local, no tiene dependencias en la nube y procesa cada byte exclusivamente con la potencia de tu Mac.

Presentando una estética visual moderna **"Liquid Glass"** inspirada en el lenguaje de diseño de Apple Music, la aplicación logra mezclar elegancia nativa (efectos translúcidos de SwiftUI) con el poder en bruto de un motor multimedia embebido, listo para triturar los flujos de formatos más caprichosos.

---

## ✨ Características Estelares

*   **Motor FFmpeg Inyectado:** Conversión nativa libre de errores para los contenedores web más complejos como `MKV` y `WEBM`, procesados en segundo plano sin dependencias inseguras de AVFoundation, protegiendo totalmente la RAM de tu computadora.
*   **Fragmentación PDF Dinámica:** Soporte de inyección para diseccionar un PDF de múltiples páginas convirtiéndolo en un arreglo (`[URL]`) de imágenes independientes a toda resolución, ideal para presentaciones rápidas.
*   **Experiencia Táctil "Liquid Glass":** Diseño modular curado milimétricamente con `SwiftUI`, ventanas sin bordes duros y uso extensivo de `ultraThinMaterials` y esquematización sin anillos de foco molestos.
*   **Gestión Inteligente de Duplicidad:** Mecanismos de recarga rápida y soporte *Drag-and-Drop* con validación estructural.
*   **Manejo Interno Optimizado:** Adiós a las rupturas de memoria (`EXC_BAD_ACCESS`). Transforma elimina los cuellos de botella generados por bucles de estado obsoletos y el *Hardened Runtime*.

## 🗃️ Formatos Universales

*   **Vídeo**: MP4, MOV, AVI, MKV, WEBM
*   **Audio**: MP3, AAC, WAV, FLAC, M4A
*   **Imagen**: PNG, JPG, WEBP, HEIC, TIFF, BMP
*   **Documento**: PDF, DOCX, TXT, RTF, MD

---

## 🛠️ Entorno de Construcción

*Proyecto compatible con **macOS Sequoia (15.0)+***.

1. Obtén o compila estáticamente un ejecutable binario nativo de `ffmpeg` para macOS.
2. Únelo a `Transforma.xcodeproj` asegurándote de agregarlo a la fase de **Copy Bundle Resources** del Build.
3. Con el Sandbox deliberadamente desactivado (para conversiones *in-place* sin prompts abusivos), compila directamente y transforma sin límites.
