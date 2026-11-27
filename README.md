# DESI-DM — Colony 01 (500m × 500m)

A first procedural 3D colony prototype for Android, built with **Godot 4.7.2 stable**.

> Godot 5 has not been released. The project uses the latest stable Godot 4 line rather than an unofficial or imaginary Godot 5 build.

## What is in this first pass
- 500m × 500m procedural colony layout.
- Main cross roads, secondary roads, sidewalks, lane dashes and crosswalks.
- Hospital, police station, school and community market shells.
- 20 residential plots with simple interior layout and yard boundaries.
- Interactive swing doors, plot gates and windows (walk close, aim at them and press **E** on desktop or **USE** on touch).
- Basic collision on generated box geometry, street lamps, trees, rocks and a third-person player.
- Basic touch movement buttons and touch-drag camera look.

## Run
Open this folder in Godot 4.7.2 stable and run `scenes/main.tscn`.

Desktop: WASD to move, mouse to look, E to interact, Esc to release mouse.
Android: use the on-screen direction buttons, drag the screen to look, and tap USE to interact.

## Honest status / next work
This is a **playable greybox/procedural foundation**, not yet photorealistic. Buildings and props currently use generated primitive meshes and placeholder materials. The next asset pass must replace these with detailed modular Indian architecture, PBR textures, realistic doors/windows/frames, interior props, road decals, terrain/rock assets, vegetation, lighting, audio and LODs. The scene has not yet been run or exported on a real Android device; test and fix engine warnings before calling it playable on-device.
