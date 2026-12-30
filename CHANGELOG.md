# Changelog

## 2.1.0
- `looks.ps1` with 10 card styles (`classic`, `paper`, `manuscript`, `andalus`, `kufic`, `night`, `desert`, `marble`, `ink`, `mihrab`), frames, ornaments, dividers, Sixel encoder, and menus
- `arafetch styles` checklist with cycling modes (`off`, `order`, `random`, `time`, `era`)
- `arafetch settings` with live preview, custom style JSON files, and `arafetch fonts`
- New animations: `wipe`, `unroll`, `fade`, and `shimmer`
- Faster Sixel encoder (~261 ms per card); `wipe` and `unroll` now send only the new strip
- Updated `build-module.ps1` to include `looks.ps1` and bump version to 2.1.0
- **Note:** Themes currently recolor only `classic`, `kufic`, and `ink`

## 2.0.0
- Arrow-key settings menu, one-word theme and era shortcuts, `af` short command
- Commands: copy, save, fav, favs, daily, add, mine, remove, explain, config, help
- Settings for theme, color, frame, bold, alignment, padding, width, animation and translation
- Explanation and English translation drawn on the card (some verses)
- Your own collections, plain-text output, English era names, Mamluk era