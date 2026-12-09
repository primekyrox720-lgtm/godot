# Boyle Heights — asset inventory

| Zone | Required assets | Prototype status |
|---|---|---|
| Residential streets | Brick/stucco walk-ups, row houses, balconies, fire escapes, gates | 2 GLB placeholders + procedural block masses |
| Cesar Chavez-style commercial strip | Small storefronts, awnings, shutters, shop windows, signs, corner market, food stand | 5 shop masses + taco stand |
| Street network | Asphalt, lane paint, curbs, sidewalks, crosswalks, signals | 3 east-west arterials + 3 cross streets; asphalt/concrete textures |
| Rail/industrial edge | Track bed, sleepers, rails, warehouses, loading doors, chain-link fence | Rail corridor + warehouse silhouettes |
| Freeway edge | Concrete deck, piers, guard rails, underside grime | Elevated deck + support piers |
| Public realm | Palms, trees, bus stops, benches, bins, hydrants, utility poles, lamps | Palm silhouettes + lamps |
| Neighborhood identity | Murals, Spanish/English signage, street banners, food carts | Mural panels + food stand |
| Traffic | Sedans, pickups, delivery vans, buses, parked vehicles | Not yet added |
| Population | Pedestrians, vendors, shopkeepers, cyclists | Not yet added |
| Interiors | Corner store, apartment stairs, garage/workshop, restaurant | Not yet added |

## Art direction
Southern California late-afternoon light; warm brick, sun-faded stucco, weathered concrete, patched asphalt, painted shop signs, palm silhouettes, overhead wires, freeway shade and a dense low-rise street rhythm. All businesses/signage in-game should be fictional.

## Mobile performance targets
Use 1K–2K textures for the final pass, LOD for repeated buildings, baked/cheap lighting, sparse real-time shadows, MultiMeshInstance3D for repeated lamps/poles and district chunk streaming.
