# Cómo contribuir

¡Gracias por considerar contribuir! Esta skill está construida sobre bugs reales
encontrados en producción, así que cualquier nuevo bug que descubras y documentes
es valioso para todos.

## Tipos de contribuciones bienvenidas

### 1. Nuevo gotcha de la API de Resolve

Si chocas con un comportamiento inesperado de la API de Resolve y lo resuelves,
abre un PR contra `tutor-ai/references/resolve-api-gotchas.md`
con esta estructura:

```markdown
## N. <título corto del bug>

### Síntoma observado en producción

<qué se rompió y cómo se manifestó visualmente o numéricamente>

### Causa raíz

<por qué pasa, qué método/parámetro de la API se comporta de forma inesperada>

### Regla

<cómo evitarlo en una frase>

### Código

```python
# MAL
<código que falla>

# BIEN
<código que funciona>
```

### Test de no-regresión

<cómo verificar que no se rompa de nuevo>
```

### 2. Bug en un snippet de Python

Abre un issue con:

- El comando exacto que se ejecutó
- El error completo (traceback)
- Versión de Resolve, plataforma, fps del timeline y del clip
- Si puedes reproducirlo de forma mínima, mejor

### 3. Mejora en SKILL.md o referencias

PR directo si la mejora es clara (ej. ortografía, claridad de redacción).
Para cambios estructurales, primero abre un issue para discutir.

### 4. Nuevo patrón de Dynamic Zoom

Los patrones actuales están en `fusion-dynamic-zoom.md` y `fusion_dynamic_zoom.py`.
Si descubres uno que se ve bien en producción:

1. Súbelo con `size_start`, `size_end`, `cx_offset`, `cy_offset`
2. Justifica cuándo usarlo (ej. "para hooks de < 5s con énfasis fuerte")
3. Confirma que no rompe la rotación (no se solapa con uno existente)

## Flujo de PR

1. Fork del repo
2. Branch nueva: `git checkout -b fix/api-gotcha-N` o `feature/nombre`
3. Cambios + tests si aplica
4. Update `CHANGELOG.md` bajo `## [Unreleased]`
5. Push y abre PR contra `main`

## Estilo

- **Markdown**: 80 cols suaves, sin trailing whitespace
- **Python**: PEP 8, docstrings tipo Google
- **Idioma**: español para los textos visibles al usuario, inglés OK para
  identificadores de código y nombres de variables
- **Commits**: mensaje claro en imperativo, primer línea < 72 chars

Ejemplos de buenos commits:

```
fix(api-gotchas): clarify endFrame exclusivity for mixed-fps clips
docs(README): add troubleshooting section for transcribe_audio on Linux
feat(snippets): add LATERAL_DOWN pattern to fusion_dynamic_zoom
```

## Cómo probar tus cambios localmente

1. Clona el repo
2. Crea un symlink al folder de skills de Claude Code:
   ```bash
   ln -sf "$(pwd)/tutor-ai" \
          ~/.claude/skills/tutor-ai
   ```
3. Reinicia Claude Code
4. En un proyecto de Resolve real, dispara la skill con un prompt típico
5. Verifica que el comportamiento es el esperado

Si quieres regenerar el `.skill` para distribución:

```bash
python -m scripts.package_skill ./tutor-ai
```

## Código de conducta

Sé respetuoso y constructivo. No se aceptan PRs ni issues con tono hostil
hacia personas. Crítica al código, sí; a la persona, no.

## Licencia

Al contribuir aceptas que tu código se distribuya bajo la misma licencia MIT
del proyecto.
