# ARE-CLONES

Repositorio central de control para el laboratorio ARE.

Se preservan cuatro fuentes independientes:

1. SICL-CORE — GitHub
2. SICL-WEB — GitHub
3. SICL-CORE — servidor local
4. SICL-WEB — servidor local

Los mirrors Git completos se almacenan en el espacio de trabajo local
ARE-CLONES, manteniendo su historial y referencias independientes.

Este repositorio central registra la estructura y el inventario.
No contiene versiones fusionadas de los cuatro proyectos.

Los repositorios originales no deben modificarse durante esta operación.

## Trabajo visible en GitHub

ARE se desarrolla mediante ramas de trabajo y Pull Requests para que cada avance
pueda revisarse en línea antes de integrarse a `main`.

- No se modifican los repositorios fuente SICL durante la preservación.
- Los cambios de ARE se publican en ramas dedicadas.
- Cada fase documenta alcance, evidencia, resultados, riesgos y siguiente acción.
- Los scripts de diagnóstico y extracción son de solo lectura salvo que se indique
  explícitamente lo contrario.
- Ningún proceso de poda se ejecuta sin inventario, comparación y recuperación
  verificable.

## Estado del laboratorio

- F0 — Preservación y seguridad: en curso/verificación.
- F1 — Adquisición de fuentes: inventario inicial ejecutado; faltan clones GitHub
  en el espacio local de clones.
- F1.5 — Comparación de refs, árboles y cambios locales: análisis disponible.
- F1.6 — Extracción temática de rutas: siguiente etapa, diseñada para generar
  candidatos sin alterar fuentes.

Ver `docs/ARE-F1.6-EXTRACCION-TEMATICA.md` para el procedimiento y criterios.
