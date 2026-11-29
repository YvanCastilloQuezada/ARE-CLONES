# Ejecutar ARE F1.6 (extractor temático)

El macro de esta fase está en:

`scripts/ARE-F1.6-THEMATIC-EXTRACTOR.sh`

Es **solo lectura**: clasifica rutas por patrones temáticos, produce CSV y resumen.
No modifica archivos fuente, no cambia ramas ni hace pruning.

## Ejecución en Ubuntu

Desde la terminal del servidor:

```bash
cd ~/ARE-CLONES
mkdir -p ~/ARE-INGEST-REPORTS
```

Descarga el script desde la rama de trabajo o copia el archivo y ejecuta:

```bash
chmod +x scripts/ARE-F1.6-THEMATIC-EXTRACTOR.sh
bash scripts/ARE-F1.6-THEMATIC-EXTRACTOR.sh
```

Salida en `~/ARE-INGEST-REPORTS/ARE-F1.6-THEMATIC-<UTC>`:
- `summary.txt`: fuente y cantidad enumerada.
- `thematic-candidates.csv`: una fila por coincidencia categoría/ruta.

## Limitaciones explícitas

- Clasificación basada en rutas y nombres, no análisis semántico del contenido.
- Los candidatos pueden pertenecer a varias categorías.
- Rutas rastreadas y archivos no rastreados (excluyendo archivos ignorados por Git) se enumeran en repos Git. Las rutas no rastreadas se marcan como `untracked` y no reciben hash de blob HEAD. El modo fallback filesystem se usa solo si la ruta no es un repo Git.
- La categoría no implica calidad ni que un módulo esté vigente.
- Se preserva todo; este macro no elimina nada.
