# tutorAI 🎬

> **Skill para Claude Code que edita automáticamente videos tutoriales tipo "talking head + screen capture" en DaVinci Resolve usando ResolveMCP.**
>
> Tú grabas el crudo, tutorAI lo deja listo para revisar.

[![Status](https://img.shields.io/badge/status-stable-green.svg)]()
[![Skill](https://img.shields.io/badge/format-Claude_Code_Skill-purple.svg)]()
[![Resolve](https://img.shields.io/badge/DaVinci_Resolve-Studio_19%2B-blue.svg)]()
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## Qué hace

Convierte crudos de tutorial (locutor en cámara + screen recording) en un video editado dentro de DaVinci Resolve, automatizando:

- **Sincronización** V1 (captura) + V2 (locutor) + A2 (audio del locutor)
- **Transcripción** del locutor (cross-platform: mlx-whisper en Mac, Whisper nativo de Resolve Studio en Windows/Linux)
- **Razor Cuts** automáticos eliminando silencios > 1s sin romper sync
- **Modos visuales**: Modo A (locutor pantalla completa) y Modo B (screen + PiP del locutor)
- **Dynamic Zoom** real con keyframes Bezier en Modo A (vía Fusion Comp)
- **PiP** correctamente posicionado en Modo B (esquina inferior derecha)
- **QA suite** con verificación de gaps, drift de sync, integridad del timeline original

## Por qué existe esta skill

Esta skill está construida sobre **bugs reales encontrados en producción** durante la edición de un tutorial completo en DaVinci Resolve vía ResolveMCP. Cada regla y fórmula que ves está corregida tras chocarse con el problema y resolverlo. Los bugs más caros que documenta:

| Bug | Síntoma | Causa real |
|---|---|---|
| Drift de sync de **96s** tras cortes | El cut v01 mostraba "Loading" cuando el original mostraba "Campañas" | Confundir `GetLeftOffset()` (frames de TL) con `GetSourceStartFrame()` (frames de source) |
| **1 frame de gap** entre cada clip | 35 gaps en V1, 67 en V2 tras 36 keep ranges | `endFrame` de `AppendToTimeline` es **EXCLUSIVO**, no inclusivo |
| **PiP arriba** en lugar de abajo | Locutor en esquina superior derecha en Modo B | Tilt invertido — necesita ser **negativo** |
| **Step-zoom feo** en Modo A | "Los zoom son una mierda" (cita textual del usuario) | `SetProperty()` no soporta keyframes; hay que ir a Fusion Comp |
| `transcribe_audio` falla en Windows | `mlx-whisper is not installed` | mlx-whisper es **Apple Silicon-only**; usar `create_subtitles_from_audio` |

Detalle completo de cada uno en [`tutor-ai/references/resolve-api-gotchas.md`](tutor-ai/references/resolve-api-gotchas.md).

## Requisitos

- **DaVinci Resolve Studio 19+** (gratis no sirve para transcripción nativa)
- **ResolveMCP** corriendo y conectado ([resolve-mcp](https://github.com/samuelgursky/davinci-resolve-mcp) o equivalente)
- **Claude Code** (esta skill está pensada para ese entorno)
- **Python 3.10+** en el entorno donde corre Resolve (para `execute_resolve_code`)

Plataforma soportada:

- ✅ macOS Apple Silicon — todo funciona, incluida `transcribe_audio` con mlx-whisper
- ✅ Windows — funciona vía `create_subtitles_from_audio` (Resolve Studio nativo)
- ✅ Linux — igual que Windows

## Instalación

> ℹ️ El nombre técnico de la skill es `tutor-ai` (kebab-case, requerido por el formato de skills). En GitHub y en branding usamos **tutorAI**, pero el folder y el archivo `.skill` van en kebab-case.

### Opción A: Instalar el `.skill` directamente (más rápido)

1. Descarga `tutor-ai.skill` de los releases (o de este repo).
2. En Claude Code, ejecuta:
   ```bash
   claude skill install ./tutor-ai.skill
   ```
   O bien copia el `.skill` (es un ZIP) descomprimido a `~/.claude/skills/`:
   ```bash
   unzip tutor-ai.skill -d ~/.claude/skills/
   ```

### Opción B: Clonar el repo (para editar/contribuir)

```bash
git clone https://github.com/<tu-usuario>/tutorAI.git
cd tutorAI
ln -s "$(pwd)/tutor-ai" ~/.claude/skills/tutor-ai
```

Luego reinicia Claude Code para que cargue la skill.

## Uso

Una vez instalada, la skill se activa automáticamente cuando le pides a Claude Code algo relacionado con edición de tutoriales en Resolve. Frases que la disparan:

- "Edita este tutorial en Resolve"
- "Corta los silencios del talking head"
- "Aplica PiP del locutor en Modo B"
- "Sincroniza la captura con el locutor"
- "Aplica dynamic zoom a Modo A"

Una vez activada, sigue un flujo de 6 fases. **Por defecto pide aprobación entre fases**; si quieres que vaya solo, dile algo como "tienes total autonomía" al iniciar.

### Ejemplo mínimo

```
Usuario: tengo un tutorial con dos crudos abiertos en Resolve, locutor + screen rec.
         córtame los silencios y dame Modo A/B con PiP. Total autonomía.

Claude:  [activa la skill]
         Phase 0 — Preflight... [inspecciona proyecto]
         Phase 3 — Transcripción... [extrae 1.644 subtítulos]
         Phase 4 — Razor Cuts... [crea Timeline X - cut v01 con 36 keep ranges]
         Phase 5 — Modos visuales... [PiP en Modo B + Fusion Dynamic Zoom en Modo A]
         Phase 6 — QA... [verifica gaps=0, drift constante, sync OK]
         Listo. Original intacto en Timeline 1, cut en Timeline 1 - cut v01.
```

## Estructura del paquete

```
tutor-ai/
├── SKILL.md                                # Workflow principal — siempre cargado
├── references/                             # Cargados según se necesiten
│   ├── resolve-api-gotchas.md             # 10 bugs de la API y sus fixes
│   ├── sync-rules.md                      # Reglas para no romper sync
│   ├── fusion-dynamic-zoom.md             # Implementación correcta de keyframes
│   ├── pip-values.md                      # Valores PiP por resolución
│   ├── phase-workflow.md                  # Detalle de cada fase
│   └── qa-checklist.md                    # Suite de QA obligatoria
└── assets/
    ├── proyecto.md.template               # Template del log del proyecto
    └── snippets/                          # Código Python listo para execute_resolve_code
        ├── append_with_sync.py            # Append a múltiples tracks sin gaps
        ├── fusion_dynamic_zoom.py         # Keyframes vía Fusion + BezierSpline
        ├── extract_subtitles_native.py    # Extraer subs sin mlx-whisper
        └── sync_verification.py           # Validar gaps + drift + integridad
```

## Lecciones aprendidas (TL;DR de los gotchas)

Para los que vienen a buscar las soluciones rápido sin abrir la skill, aquí está el resumen:

### 1. `GetSourceStartFrame()` vs `GetLeftOffset()`

```python
# MAL — drift de ~96s en clips con fps distinto al timeline
src_start = item.GetLeftOffset()

# BIEN
src_start = item.GetSourceStartFrame()
```

`GetLeftOffset()` devuelve frames en **fps del timeline**. `GetSourceStartFrame()` devuelve frames en **fps del source**. Para clips con `source_fps != timeline_fps` (ej. screen rec a 60fps en TL 29.97), los dos números difieren por el factor de conversión.

### 2. `endFrame` es EXCLUSIVO

```python
# MAL — deja 1 frame de gap entre clips
end_frame = src_start + duration - 1

# BIEN
end_frame = src_start + duration
```

### 3. Para clips a fps distinto, hay que `ceil()`

```python
import math

# Para screen rec 60fps en TL 29.97:
v1_dur_60 = math.ceil(target_tl_dur * (60.0 / 29.97))
v1_end    = v1_src_start + v1_dur_60   # exclusivo
```

### 4. Tilt invertido para PiP

```python
# Para PiP esquina inferior derecha en 4K:
clip.SetProperty("Pan",  +1397)   # positivo = derecha
clip.SetProperty("Tilt", -717)    # NEGATIVO = abajo
```

### 5. Sin keyframes en TimelineItem — usar Fusion

```python
# SetProperty no soporta keyframes. Para zoom animado:
item.AddFusionComp()
comp = item.GetFusionCompByIndex(item.GetFusionCompCount())
transform = comp.AddTool("Transform", -32768, -32768)
size_spline = comp.BezierSpline()
transform.Size.ConnectTo(size_spline)
size_spline.SetKeyFrames({
    0:                {1: 1.00},
    duration - 1:     {1: 1.10},
})
```

### 6. Transcripción cross-platform

```python
# Mac Apple Silicon
transcribe_audio(media_pool_item, model="turbo", language="es")

# Windows / Linux (requiere Resolve Studio 19+)
create_subtitles_from_audio(track_index=2, language="spanish",
                             preset="default", chars_per_line=42)

# Para extraer los subs SIN mlx-whisper (export_srt también lo requiere):
# iterar timeline.GetItemListInTrack("subtitle", 1) y leer GetName()
```

## Limitaciones conocidas

- **Errores/retakes del locutor**: la detección por palabras gatillo (`perdón`, `otra vez`, etc.) tiene **~92% de falsos positivos** en uso normal del idioma. La skill marca candidatos pero NO corta automáticamente — requiere revisión humana.
- **Whisper transcribe mal términos técnicos en inglés**: vistos en producción "Claude Code" → "CloudCode", "vibe coding" → "vaicodiar". El snippet `extract_subtitles_native.py` incluye un find/replace para los más comunes.
- **`create_subtitles_from_audio` no acepta `initial_prompt`**: hay que post-procesar.
- **Render final no se ejecuta nunca automáticamente** — por diseño. Hay que pedirlo explícitamente.

## Cómo contribuir

Si encuentras un nuevo gotcha de la API de Resolve, abre un PR contra `references/resolve-api-gotchas.md` con la estructura:

1. **Síntoma observado** (qué se rompió)
2. **Causa raíz** (por qué)
3. **Regla** (cómo evitarlo)
4. **Código de ejemplo** (correcto vs incorrecto)

Si encuentras un bug en uno de los snippets de Python, abre un issue con el comando exacto que falló y el output del error.

## Roadmap

Cosas pendientes que aún no cubre la skill:

- [ ] Color grading básico automatizado
- [ ] Generación de lower thirds desde transcript
- [ ] Auto-import de música de stock por mood detectado
- [ ] Detección facial para encuadres de Modo A más inteligentes
- [ ] Soporte para timelines verticales (TikTok/Reels) con re-encuadre automático

## Créditos

Construida iterativamente durante la edición real de un tutorial sobre conectar Claude Code a TikTok Ads. Cada bug documentado costó tiempo real de producción — esta skill existe para que no le cueste a nadie más.

## Licencia

MIT — ver [`LICENSE`](LICENSE).
