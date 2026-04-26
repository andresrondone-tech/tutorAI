# Changelog

Todos los cambios notables a esta skill se documentan en este archivo.

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/),
y el versionado sigue [SemVer](https://semver.org/lang/es/).

## [1.0.0] — 2026-04-26

### Añadido — versión inicial

- **SKILL.md** — workflow completo en 6 fases (Phase 0 preflight → Phase 6 QA).
- **Reglas absolutas** documentadas: no romper sync, locutor siempre visible,
  no destruir timeline original, no exportar render sin pedir.

### Referencias incluidas

- `resolve-api-gotchas.md` — 10 bugs reales de la API de Resolve y sus fixes:
  - `GetLeftOffset` vs `GetSourceStartFrame` (drift de 96s)
  - `endFrame` exclusivo (1 frame de gap)
  - Tilt invertido en transforms (PiP arriba en lugar de abajo)
  - Sin keyframes en TimelineItem (step-zoom feo)
  - mlx-whisper Apple-only (alternativa: `create_subtitles_from_audio`)
  - Caché de Fusion en frame 0
  - Timeline nuevo nace solo con 1V + 1A
  - `add_marker` con frames relativos al inicio del TL
  - `IsRendering()` no es síncrono
  - Verificación de Studio vs Free
- `sync-rules.md` — invariantes de sync y tests de drift
- `fusion-dynamic-zoom.md` — implementación correcta de keyframes vía
  `Transform` + `BezierSpline` con 6 patrones rotando
- `pip-values.md` — valores PiP por resolución + fórmula general
- `phase-workflow.md` — detalle paso a paso de cada fase
- `qa-checklist.md` — suite de QA obligatoria

### Snippets de Python listos para usar

- `append_with_sync.py` — append a múltiples tracks sin gaps ni drift
- `fusion_dynamic_zoom.py` — keyframes Bezier en Modo A
- `extract_subtitles_native.py` — extraer subs sin mlx-whisper
- `sync_verification.py` — validar gaps, drift, integridad

### Assets

- `proyecto.md.template` — template del log vivo del proyecto

[1.0.0]: https://github.com/<tu-usuario>/tutorAI/releases/tag/v1.0.0
