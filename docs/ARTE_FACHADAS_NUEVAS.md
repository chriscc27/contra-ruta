# Fachadas originales de las ampliaciones

Generadas con la herramienta integrada ImageGen. Los PNG finales conservan transparencia, miden 320 px de ancho y se muestran a tamaño nativo con filtrado nearest. No son duplicados ni recoloreados de los edificios originales.

| Lugar | Asset final | Escena |
| --- | --- | --- |
| San Pedro | `assets/sprites/props/base/botica_san_pedro.png` | `scenes/props/BoticaSanPedro.tscn` |
| Obelisco | `assets/sprites/props/base/cine_obelisco.png` | `scenes/props/CineObelisco.tscn` |
| Pérez Velasco | `assets/sprites/props/base/galeria_artesanal.png` | `scenes/props/GaleriaArtesanal.tscn` |

## Prompts de diseño

Estilo compartido: standalone pixel art environment sprite for a polished 1990s top-down RPG set in La Paz, Bolivia. Frontal 3/4 RPG projection, slight roof top visible, straight verticals, no isometric rotation. Complete isolated building silhouette, actual transparent background, no ground, people or neighboring buildings. Crisp pixel clusters, dark outlines, muted colors, upper-left lighting, large readable shapes suitable for downsampling to a 320 px wide sprite. No blur, gradients, photorealism or mockup.

- **Botica:** wide single-story ochre adobe pharmacy for San Pedro, aged green wooden shutters, tiled red roof, small green cross, medicinal herb bundles near a narrow side door. Hand painted sign BOTICA. Warm cream, terracotta and desaturated green palette. Original facade, no duplicated colonial two-story shop.
- **Cine:** small old Art Deco neighborhood cinema facade for Obelisco, cream stucco, burgundy vertical ornamental fins, oxidized green metal marquee, recessed double door, two faded film poster cases and ticket booth. Sign CINE. Warm gold highlights and petrol blue details.
- **Galería:** low asymmetric cobalt-blue adobe artisan gallery for Pérez Velasco / Sagárnaga, rustic wooden beams, rust-red corrugated roof, broad striped burgundy and ochre fabric canopy. Folded Andean textiles, two hanging aguayos, baskets and carved wooden masks. Small sign ARTESANIAS. Distinct open wooden gallery instead of colonial two-story house or generic kiosk.

`tools/prepare_district_facades.py <directorio_de_originales>` prepara los sprites conservando el canal alfa. `tools/preview_districts.gd` renderiza panorámicas reales en `export/districts/` para revisar la integración.
