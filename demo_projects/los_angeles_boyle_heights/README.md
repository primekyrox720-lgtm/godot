# Los Angeles — Boyle Heights vertical slice

Godot 4 project in an isolated demo folder inside the Godot engine fork.

Boyle Heights is a strong open-world reference: the City of Los Angeles describes it as a mix of residential, commercial, industrial, open-space and public-facility land. It is generally flat, with an east-west street grid. Major arterials include Cesar Chavez Avenue, First Street, Fourth Street, Whittier Boulevard, Olympic Boulevard and Washington Boulevard. The historic commercial corridor on Cesar E. Chavez Boulevard, between Mott Street and Cummings Street, is known for frequent small storefronts and a strong local identity.

## Implemented blockout
- Three east-west arterial roads and three cross streets, sidewalks and lane markings.
- Low-rise residential block masses and two imported Kenney GLB building placeholders.
- Five small storefronts and a taco stand.
- Rail corridor, warehouse silhouettes and elevated freeway deck.
- Palm silhouettes, street lamps and mural panels.
- Asphalt, brick and concrete image textures applied to the Godot scene.
- Third-person capsule and WASD/mouse-look controls.

## Included assets and licences
- Kenney City Kit Suburban building A/B GLB: CC0, stylized/low-poly temporary geometry.
- ambientCG Asphalt021, Bricks066 and Concrete012 preview color maps: CC0 surface imagery. These are preview-sized source images, not the full 2K PBR map sets.
- This first import is a functioning blockout, not the photoreal final art pass. The included building models are not photorealistic.

## Next photoreal asset pass
Use realistic urban GLBs such as Brick Apartment Building, Brick Bakery Shop, Small Apartment Building and Small Retail Shop Building from Mint's CC0 realistic building library. Add full 1K/2K ambientCG/Poly Haven PBR maps (color, normal, roughness) and realistic vehicles, street furniture and pedestrians. Reduce LOD and texture sizes for mobile.

## Controls
WASD move, left mouse capture/look, Esc release. Open this folder in Godot 4.8 RC and run main.tscn.
