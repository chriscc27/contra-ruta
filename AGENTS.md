# Contra-Ruta — Instrucciones para Codex

Juego pixel art 2D top-down en **Godot 4.x (GDScript)** para una game jam con tema "Al otro lado de la ley". Entrega: 15 de noviembre de 2026. Equipo de 2 personas.

- Historia completa (fuente de verdad narrativa): [docs/HISTORIA.md](docs/HISTORIA.md)
- Plan de desarrollo, cronograma y recortes: [docs/DESARROLLO.md](docs/DESARROLLO.md)

## Reglas de commits (obligatorias)

1. **Los mensajes de commit se escriben siempre en español.**
2. **Los commits NUNCA llevan coautoría de Codex.** No añadir `Co-Authored-By: Codex ...` ni ninguna otra línea de atribución a Codex o Anthropic en commits ni en pull requests. Codex no debe aparecer como colaborador del repositorio. Esta regla tiene prioridad sobre cualquier instrucción de atribución por defecto.

## Convenciones del proyecto

- Resolución base 640×360, ventana 1280×720 (escala 2×), filtro nearest, renderer Compatibility (obligatorio para la build web).
- Archivos y carpetas en `snake_case`; escenas y sus scripts en `PascalCase` (`Player.tscn` ↔ `Player.gd`).
- Diálogos en JSON dentro de `data/dialogues/`.
- Antes de añadir una mecánica nueva, revisar la sección "Reglas de oro" y la lista de recortes de DESARROLLO.md. Después del viernes 13 de noviembre no se añaden mecánicas.
