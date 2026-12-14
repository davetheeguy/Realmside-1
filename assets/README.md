# RealmSide art asset map

## Reference artwork located

The original reference files are preserved in the user's ChatGPT Library:

- `38.webp` — Goldshire village concept scene.
- `39.webp` — three-panel biome concept sheet: Duskwood (left), Tanaris (center), Northrend (right).

These are concept/reference illustrations, not ready-made game sprite sheets or seamless tile sets. They must not be stretched across a level as if they were finished production assets.

## Intended world order

1. Goldshire — starting hub and safe haven.
2. Duskwood — levels 1–10.
3. Tanaris — levels 11–20.
4. Northrend — levels 21–30.

## Planned project layout

```
assets/
  reference/
    goldshire_reference.webp
    biome_reference_sheet.webp
  worlds/
    goldshire/
      background/
      props/
      tiles/
    duskwood/
      background/
      props/
      tiles/
    tanaris/
      background/
      props/
      tiles/
    northrend/
      background/
      props/
      tiles/
  characters/
    player/
      idle/
      run/
      jump/
      attack/
      cast/
      hurt/
      death/
    enemies/
  ui/
  effects/
  audio/
```

## Asset integration requirements

- Keep the original reference images unchanged in `assets/reference/`.
- Crop the three biome panels from the reference sheet for visual guidance only; remove decorative frames and labels before any crop is used as an in-game texture.
- Build each region from separate foreground, playable-ground, midground, and distant-background layers for parallax.
- Use transparent character/enemy sprite sheets with consistent frame dimensions and documented animation frame order.
- Keep collision geometry separate from artwork.
- Do not use the reference sheet as a substitute for animated character, enemy, prop, or tile assets.

## Current status

The references have been located and inspected, but their binary image files have not yet been committed into this Git repository. The current playable scene still uses temporary procedural placeholder drawings. Do not describe the art integration as complete until the actual files are present under this folder and the Godot scenes load them.
