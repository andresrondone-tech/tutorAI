#!/usr/bin/env bash
# build.sh — Empaqueta el folder fuente de la skill en un archivo .skill (zip)
#
# Uso:
#   ./build.sh
#
# Output: tutor-ai.skill en la raíz del repo

set -euo pipefail

SKILL_DIR="tutor-ai"
SKILL_FILE="${SKILL_DIR}.skill"

if [[ ! -d "$SKILL_DIR" ]]; then
    echo "❌ Error: directorio '$SKILL_DIR' no existe en el cwd"
    echo "   Ejecuta este script desde la raíz del repo."
    exit 1
fi

if [[ ! -f "$SKILL_DIR/SKILL.md" ]]; then
    echo "❌ Error: no encuentro $SKILL_DIR/SKILL.md"
    exit 1
fi

# Validar que SKILL.md tiene frontmatter con 'name' y 'description'
if ! head -10 "$SKILL_DIR/SKILL.md" | grep -q "^name:"; then
    echo "❌ Error: SKILL.md no tiene 'name' en el frontmatter"
    exit 1
fi
if ! head -10 "$SKILL_DIR/SKILL.md" | grep -q "^description:"; then
    echo "❌ Error: SKILL.md no tiene 'description' en el frontmatter"
    exit 1
fi

# Limpia archivo previo si existe
rm -f "$SKILL_FILE"

# Crea el zip excluyendo basura
echo "📦 Empaquetando $SKILL_DIR → $SKILL_FILE ..."
zip -r "$SKILL_FILE" "$SKILL_DIR" \
    -x "*/__pycache__/*" \
    -x "*.pyc" \
    -x "*/.DS_Store" \
    -x "*/Thumbs.db" \
    > /dev/null

echo "✅ Listo: $SKILL_FILE"
echo ""
echo "Contenido:"
unzip -l "$SKILL_FILE" | tail -n +4 | head -n -2
