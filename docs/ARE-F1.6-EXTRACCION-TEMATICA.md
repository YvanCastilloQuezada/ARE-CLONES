# F1.6 — Extracción temática de rutas

**Estado:** Diseño aprobado para ejecución  
**Modo:** Solo lectura  
**Objetivo:** Convertir el inventario multifuente en conjuntos de candidatos por tema, sin alterar originales, ramas, commits ni archivos.

## Principio de operación

ARE no es un repositorio de versiones fusionadas. Es un laboratorio de preservación,
comparación y consolidación. La extracción temática genera referencias a archivos
existentes (ruta, fuente, commit/blob cuando disponible); no copia, mueve, modifica
ni elimina contenido fuente.

La inspección de contenido real y la consolidación de módulos vendrán después.
Los resultados de F1.5 son un inventario de refs, árboles, rutas y hashes, no
una auditoría completa del contenido de cada archivo.

## Fuentes conocidas (F1.3)

Se consolidaron nueve rutas únicas:

| ID | Fuente |
|---|---|
| SRC-01 | `/home/arki/ARKI/HISTORICAL_PUBLICACION/sicl-web-0-Historical` |
| SRC-02 | `/home/arki/ARKI/0-Copia/MiLukita/sicl-core` |
| SRC-03 | `/home/arki/ARKI/0-Copia/Arki/sicl-web` |
| SRC-04 | `/home/arki/ARKI/respaldo-arki-20261108-181826/canonical/sicl-web` |
| SRC-05 | `/home/arki/ARKI/respaldo-arki-20261108-181826/canonical/sicl-core` |
| SRC-06 | `/home/arki/ARKI/_BASURA_2026-10-27/RESCATE_NODE_MODULES/MiLukita/sicl-core` |
| SRC-07 | `/home/arki/ARKI/_BASURA_2026-10-27/RESCATE_NODE_MODULES/Arki/sicl-web` |
| SRC-08 | `/home/arki/ARKI/canonical/sicl-web` |
| SRC-09 | `/home/arki/ARKI/canonical/sicl-core` |

Los clones GitHub esperados dentro de ARE-CLONES no estaban presentes en el
inventario inicial. Esta ausencia debe corregirse mediante adquisición controlada,
no confundirse con falta de repositorios remotos.

## F1.5 — Resultados confirmados del inventario de refs/trees

- CORE canonical: 283 refs, 156 commits únicos, 139 árboles únicos; HEAD con
  490 archivos rastreados.
- WEB canonical: 261 refs, 206 commits únicos, 196 árboles únicos; HEAD con
  2,449 archivos rastreados.
- CORE backup: 157 refs, 149 commits únicos, 132 árboles únicos; 452 archivos.
- WEB backup: 138 refs, 127 commits únicos, 120 árboles únicos; 1,619 archivos.
- CORE 0-Copia y CORE Rescate: firmas de refs coincidentes (134 refs); HEAD
  sin resolver en el manifiesto de F1.5.
- WEB 0-Copia y WEB Rescate: copias Git defectuosas (refs inexistentes y errores
  de objetos); mantener en cuarentena.
- WEB Historical: 3 refs, 2 commits, 2 árboles; 18,368 entradas de manifiesto.
  Fuente histórica independiente; no asumir que es reemplazo de canonical.

### Comparación canonical/backup

**CORE:** 452 rutas comunes, todos los blobs idénticos; canonical tiene 38 rutas
adicionales; ninguna ruta exclusiva del backup y ninguna divergencia de blob
en rutas compartidas.

**WEB:** 1,616 rutas comunes idénticas; canonical tiene 833 rutas exclusivas;
backup tiene 3 rutas exclusivas; no se detectaron blobs divergentes en rutas
compartidas.

**Cambios locales:** 66 entradas de estado reportadas: 28 no rastreadas, 27
eliminadas y 11 modificadas. Deben tratarse como evidencia separada y no
descartarse durante consolidación.

## Categorías temáticas para F1.6

Los filtros son candidatos basados en nombres/rutas, no conclusiones semánticas.
Un archivo puede pertenecer a varias categorías.

1. **GEOMETRÍA / KERNEL / TOPOLOGÍA** — geometry, geometric, kernel, AGK,
   topology, shape, solid, mesh, manifold, OCC, OpenCascade, OpenVDB.
2. **ARQUITECTURA / DISEÑO / PROYECTO** — architecture, architectural, design,
   building, project, typology, facade, space, room.
3. **COPILOTO / IA / GENERACIÓN** — copilot, assistant, ai, llm, agent, prompt,
   generative, funnel, proposal, intent.
4. **BIM / IFC / DIGITAL TWIN** — BIM, IFC, GLB, GLTF, digital-twin, model,
   coordination, 3D, 4D, 5D, 6D, 7D.
5. **URBANISMO / MULTIESCALA** — urban, city, planning, district, region,
   macroregion, watershed, interbasin, country, landscape, public-space.
6. **ENERGÍA / SOSTENIBILIDAD / SIMULACIÓN** — energy, energy-plus, simulation,
   climate, carbon, sustainability, thermal, daylight.
7. **MOTORES / LIBRERÍAS / INTEGRACIONES** — engine, motor, adapter, integration,
   plugin, external, OCCT, Manifold, OpenVDB, solver.
8. **WEBAR / GEO / VISUALIZACIÓN** — AR, WebAR, geospatial, location, leaflet,
   map, renderer, visualization, scene, viewer.
9. **NORMAS / ESTÁNDARES / EVIDENCIA** — standard, norm, regulation, SISNE,
   evidence, audit, test, validation, freeze.
10. **ARE / RECUPERACIÓN / GIT / INFRAESTRUCTURA** — ARE, clone, recovery,
    rescue, backup, git, branch, ref, manifest, ingest, inventory.

## Registro de cada candidato

Campos mínimos previstos para CSV:

- category
- source_id
- source_root
- repository (core/web/historical/unknown)
- path
- path_match_terms
- tracked/untracked/deleted/unknown
- blob_sha (cuando exista)
- commit/tree/ref (cuando esté disponible)
- source_health (healthy/degraded/unresolved/historical)
- review_status (candidate/not-reviewed/accepted/rejected)

No se elimina ni se sobrescribe ningún candidato por estar duplicado. La
comparación de contenido y la deduplicación se realizan en fases posteriores.

### Tratamiento de archivos no rastreados\n\nEl extractor incluye también archivos `untracked` de repos Git mediante `git ls-files --others --exclude-standard`. Estos registros no tienen SHA de blob HEAD; permanecen identificados como `untracked` y no se mezclan con evidencia rastreada. Los archivos ignorados por Git no se incorporan.\n\n## Siguiente secuencia

1. Ejecutar F1.6 de solo lectura sobre las fuentes locales confirmadas.
2. Separar candidatos por tema y detectar rutas multi-categoría.
3. Adquirir los dos clones GitHub faltantes en un destino de preservación nuevo,
   validando URL y commit; no tocar repositorios originales.
4. Incorporar sus refs/manifiestos al universo ARE.
5. Pasar a F1.7: extracción de contenido acotada para temas prioritarios.
6. Solo después iniciar cajas temáticas, comparación semántica, consolidación y
   poda controlada.

## Seguridad / no negociables

- Originales intactos.
- No se hace checkout ni se altera el working tree de fuentes.
- Los datos no verificados permanecen etiquetados.
- No se realiza poda automática.
- Toda decisión de consolidación debe conservar trazabilidad hacia fuente y hash.
- «No hay evidencia» no se convierte en «está completo».

