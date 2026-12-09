# Hove Beach — Neighborhood Vertical Slice

A Godot 4 prototype folder inside the engine repository. The district is an original, playable blockout inspired by the urban composition of GTA IV's Hove Beach / Broker and Brighton Beach, Brooklyn. It does not copy Rockstar's proprietary map, models, textures, signage, or branding.

## Status
- Small walkable street grid, sidewalks, quay/water edge, warehouse strip, elevated road silhouette, street lamps and trees.
- Two imported Kenney GLB building models used as temporary blockout art.
- Third-person capsule controller with mouse look and WASD.
- Renderer: Compatibility (OpenGL) to keep the first test broadly portable.

## Controls
- WASD: move
- Left mouse: capture mouse / look
- Esc: release mouse

## Asset provenance
- Building GLBs and the accompanying license are from Kenney City Kit Suburban, mirrored in https://github.com/petroulacl/fps-buildings-env-kit.
- Kenney City Kit Suburban is CC0 (see assets/licenses/Kenney-City-Kit-Suburban-License.txt).
- These two models are stylized/low-poly and are NOT the photoreal final asset set. They are included to establish scale, layout and scene assembly while realistic CC0 scanned props/materials are sourced.
- For photoreal materials and scanned props, use https://polyhaven.com/ and https://ambientcg.com/, both CC0. Check each asset's own page and download format before adding it.

## Next art pass
Replace blockout buildings with realistic brick apartments, concrete storefronts, industrial sheds and detailed street props; add PBR brick/asphalt/concrete maps, weathering decals, period-appropriate vehicles, signs, pedestrians and shoreline details. Target mobile texture sizes (1K–2K) and use LODs/occlusion for the Moto G7 Power target.

## Run
Open this folder as a project in Godot 4.8 RC and run main.tscn.
