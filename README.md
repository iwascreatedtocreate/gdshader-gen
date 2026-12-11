# gdshader

Ready-to-use shaders for Godot 4. Every effect and recipe from [gdshader.iwascreatedtocreate.com](https://gdshader.iwascreatedtocreate.com), as plain `.gdshader` files you can drop into a project.

<p align="center"><img src="docs/hero.gif" alt="Holo card, CRT TV, toon shading, burn away, terminal and energy shield recipes" width="908"></p>

The site is where you stack effects and tweak them with a live preview. This repo is what comes out of it: 84 effects on their own, 43 recipes that combine them, and a small Godot project to look at all of it.

Nothing here needs a plugin. They're normal shaders with normal uniforms, so you can open any of them and change whatever you like.

## Contents

```
shaders/
  2d/        canvas_item shaders for Sprite2D, AnimatedSprite2D, TextureRect and other UI
  screen/    full screen post processing, canvas_item on a ColorRect
  3d/        spatial materials for MeshInstance3D
    effects/   one effect per file, default settings
    recipes/   combinations, each with a .tres ShaderMaterial that has every value set
demo/        gallery scene (F5)
```

## Using a shader

**2D:** select the node, then in the inspector go to *CanvasItem > Material > New ShaderMaterial*, click the material and load the `.gdshader` into *Shader*. For a recipe you can drag its `.tres` straight onto *Material* instead.

**Screen:** add a `CanvasLayer` above your game with a `ColorRect` in it. Set the rect's anchors to *Full Rect* and *Mouse > Filter* to *Ignore*, then give it the shader. Everything drawn below that layer gets the effect.

**3D:** drag the `.tres` onto *Surface Material Override* (or *Material Override*) of a `MeshInstance3D`. The toon recipe ships with a second `_outline.gdshader`; its `.tres` already puts that into *Next Pass*. If you only copy the main shader, the outline is gone.

Every value shows up under *Shader Parameters*, grouped per effect. Some of them are meant to be animated from code, like `flash_amount`, `dissolve_amount`, `transition_progress` or `shockwave_progress`:

```gdscript
# hit flash: full white, fading out over 0.15 s
var tween := create_tween()
tween.tween_property($Sprite2D.material, "shader_parameter/flash_amount", 0.0, 0.15).from(1.0)
```

## Demo

Open the repo folder with the Godot project manager (*Import*) and press F5.

- <kbd>←</kbd> <kbd>→</kbd> previous / next recipe
- <kbd>Tab</kbd> switch between 2D, screen and 3D
- <kbd>Space</kbd> pause the values that animate on their own

The gallery builds its scene in code from `demo/recipes.json`, so it's also a decent example of applying these materials from a script.

## Recipes

Click one to open its `.tres`.

### 2D sprites and UI

<table>
<tr><td align="center" valign="top"><a href="shaders/2d/recipes/shiny_pickup.tres"><img src="docs/gifs/2d_shiny_pickup.gif" width="200" alt="Shiny pickup"></a><br><b>Shiny pickup</b><br><sub>Float / bob, Outline, Shine sweep</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/hit_flash.tres"><img src="docs/gifs/2d_hit_flash.gif" width="200" alt="Hit flash"></a><br><b>Hit flash</b><br><sub>Hit flash</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/pixel_outline.tres"><img src="docs/gifs/2d_pixel_outline.gif" width="200" alt="Pixel outline"></a><br><b>Pixel outline</b><br><sub>Outline</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/selected.tres"><img src="docs/gifs/2d_selected.gif" width="200" alt="Selected"></a><br><b>Selected</b><br><sub>Outline, Soft glow (aura)</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/2d/recipes/burn_away.tres"><img src="docs/gifs/2d_burn_away.gif" width="200" alt="Burn away"></a><br><b>Burn away</b><br><sub>Dissolve</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/ghost.tres"><img src="docs/gifs/2d_ghost.gif" width="200" alt="Ghost"></a><br><b>Ghost</b><br><sub>Float / bob, Wave, Tint, Blink / i-frames</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/frozen.tres"><img src="docs/gifs/2d_frozen.gif" width="200" alt="Frozen"></a><br><b>Frozen</b><br><sub>Tint, Brightness / contrast / saturation, Outline, Shine sweep</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/poisoned.tres"><img src="docs/gifs/2d_poisoned.gif" width="200" alt="Poisoned"></a><br><b>Poisoned</b><br><sub>Tint, Soft glow (aura), Squash & stretch</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/2d/recipes/invincible.tres"><img src="docs/gifs/2d_invincible.gif" width="200" alt="Invincible"></a><br><b>Invincible</b><br><sub>Blink / i-frames</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/palette_swap.tres"><img src="docs/gifs/2d_palette_swap.gif" width="200" alt="Palette swap"></a><br><b>Palette swap</b><br><sub>Color swap</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/wind_grass.tres"><img src="docs/gifs/2d_wind_grass.gif" width="200" alt="Wind grass"></a><br><b>Wind grass</b><br><sub>Wind sway</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/holo_card.tres"><img src="docs/gifs/2d_holo_card.gif" width="200" alt="Holo card"></a><br><b>Holo card</b><br><sub>3D card tilt, Rainbow / holo foil, Shine sweep</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/2d/recipes/cooldown_icon.tres"><img src="docs/gifs/2d_cooldown_icon.gif" width="200" alt="Cooldown icon"></a><br><b>Cooldown icon</b><br><sub>Progress fill</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/round_avatar.tres"><img src="docs/gifs/2d_round_avatar.gif" width="200" alt="Round avatar"></a><br><b>Round avatar</b><br><sub>Shape mask, Drop shadow</sub></td><td align="center" valign="top"><a href="shaders/2d/recipes/handheld_green.tres"><img src="docs/gifs/2d_handheld_green.gif" width="200" alt="Handheld green"></a><br><b>Handheld green</b><br><sub>Retro palette</sub></td></tr>
</table>

### Screen effects

<table>
<tr><td align="center" valign="top"><a href="shaders/screen/recipes/crt_tv.tres"><img src="docs/gifs/screen_crt_tv.gif" width="270" alt="CRT TV"></a><br><b>CRT TV</b><br><sub>CRT curve, Chromatic aberration, Glow / bloom, Scanlines, LCD / pixel grid, Vignette</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/vhs.tres"><img src="docs/gifs/screen_vhs.gif" width="270" alt="VHS"></a><br><b>VHS</b><br><sub>VHS tape, Brightness / contrast / saturation, Film grain, Vignette</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/handheld_4_color.tres"><img src="docs/gifs/screen_handheld_4_color.gif" width="270" alt="Handheld 4 color"></a><br><b>Handheld 4 color</b><br><sub>Pixelate, Retro palette</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/screen/recipes/16_color_dither.tres"><img src="docs/gifs/screen_16_color_dither.gif" width="270" alt="16 color dither"></a><br><b>16 color dither</b><br><sub>Pixelate, Retro palette</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/night_vision.tres"><img src="docs/gifs/screen_night_vision.gif" width="270" alt="Night vision"></a><br><b>Night vision</b><br><sub>Brightness / contrast / saturation, Gradient map, Film grain, Scanlines, Vignette</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/underwater.tres"><img src="docs/gifs/screen_underwater.gif" width="270" alt="Underwater"></a><br><b>Underwater</b><br><sub>Wave, Heat haze, Tint, Vignette</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/screen/recipes/flashback.tres"><img src="docs/gifs/screen_flashback.gif" width="270" alt="Flashback"></a><br><b>Flashback</b><br><sub>Sepia, Old film damage, Film grain, Vignette</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/low_health.tres"><img src="docs/gifs/screen_low_health.gif" width="270" alt="Low health"></a><br><b>Low health</b><br><sub>Grayscale, Chromatic aberration, Vignette</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/comic_print.tres"><img src="docs/gifs/screen_comic_print.gif" width="270" alt="Comic print"></a><br><b>Comic print</b><br><sub>Edge detect / ink, Posterize, Halftone</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/screen/recipes/terminal.tres"><img src="docs/gifs/screen_terminal.gif" width="270" alt="Terminal"></a><br><b>Terminal</b><br><sub>ASCII, Scanlines, Glow / bloom</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/speed_boost.tres"><img src="docs/gifs/screen_speed_boost.gif" width="270" alt="Speed boost"></a><br><b>Speed boost</b><br><sub>Zoom blur, Chromatic aberration, Speed lines</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/glitch.tres"><img src="docs/gifs/screen_glitch.gif" width="270" alt="Glitch"></a><br><b>Glitch</b><br><sub>Glitch slices, Chromatic aberration, Scanlines</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/screen/recipes/cinematic.tres"><img src="docs/gifs/screen_cinematic.gif" width="270" alt="Cinematic"></a><br><b>Cinematic</b><br><sub>Split toning, Brightness / contrast / saturation, Film grain, Vignette, Letterbox</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/miniature.tres"><img src="docs/gifs/screen_miniature.gif" width="270" alt="Miniature"></a><br><b>Miniature</b><br><sub>Tilt shift, Brightness / contrast / saturation</sub></td><td align="center" valign="top"><a href="shaders/screen/recipes/iris_transition.tres"><img src="docs/gifs/screen_iris_transition.gif" width="270" alt="Iris transition"></a><br><b>Iris transition</b><br><sub>Transition</sub></td></tr>
</table>

### 3D materials

<table>
<tr><td align="center" valign="top"><a href="shaders/3d/recipes/toon.tres"><img src="docs/gifs/3d_toon.gif" width="200" alt="Toon"></a><br><b>Toon</b><br><sub>Toon shading, Outline pass</sub></td><td align="center" valign="top"><a href="shaders/3d/recipes/hologram.tres"><img src="docs/gifs/3d_hologram.gif" width="200" alt="Hologram"></a><br><b>Hologram</b><br><sub>Hologram</sub></td><td align="center" valign="top"><a href="shaders/3d/recipes/energy_shield.tres"><img src="docs/gifs/3d_energy_shield.gif" width="200" alt="Energy shield"></a><br><b>Energy shield</b><br><sub>Energy shield</sub></td><td align="center" valign="top"><a href="shaders/3d/recipes/lava.tres"><img src="docs/gifs/3d_lava.gif" width="200" alt="Lava"></a><br><b>Lava</b><br><sub>Procedural noise, Noise wobble</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/3d/recipes/burn_away.tres"><img src="docs/gifs/3d_burn_away.gif" width="200" alt="Burn away"></a><br><b>Burn away</b><br><sub>Dissolve</sub></td><td align="center" valign="top"><a href="shaders/3d/recipes/snowy_rock.tres"><img src="docs/gifs/3d_snowy_rock.gif" width="200" alt="Snowy rock"></a><br><b>Snowy rock</b><br><sub>Noise wobble, Top coverage</sub></td><td align="center" valign="top"><a href="shaders/3d/recipes/prototype_grid.tres"><img src="docs/gifs/3d_prototype_grid.gif" width="200" alt="Prototype grid"></a><br><b>Prototype grid</b><br><sub>Prototype grid</sub></td><td align="center" valign="top"><a href="shaders/3d/recipes/ps1.tres"><img src="docs/gifs/3d_ps1.gif" width="200" alt="PS1"></a><br><b>PS1</b><br><sub>UV pixelate, PS1 vertex snap, Posterize, Dither</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/3d/recipes/slime.tres"><img src="docs/gifs/3d_slime.gif" width="200" alt="Slime"></a><br><b>Slime</b><br><sub>Noise wobble, Rim glow (fresnel)</sub></td><td align="center" valign="top"><a href="shaders/3d/recipes/heartbeat.tres"><img src="docs/gifs/3d_heartbeat.gif" width="200" alt="Heartbeat"></a><br><b>Heartbeat</b><br><sub>Pulse / heartbeat, Rim glow (fresnel)</sub></td><td align="center" valign="top"><a href="shaders/3d/recipes/stylized_water.tres"><img src="docs/gifs/3d_stylized_water.gif" width="200" alt="Stylized water"></a><br><b>Stylized water</b><br><sub>Vertex wave, Height gradient, Rim glow (fresnel)</sub></td><td align="center" valign="top"><a href="shaders/3d/recipes/foliage.tres"><img src="docs/gifs/3d_foliage.gif" width="200" alt="Foliage"></a><br><b>Foliage</b><br><sub>Foliage wind, Height gradient, Soft wrap lighting</sub></td></tr>
<tr><td align="center" valign="top"><a href="shaders/3d/recipes/gold.tres"><img src="docs/gifs/3d_gold.gif" width="200" alt="Gold"></a><br><b>Gold</b><br><sub></sub></td></tr>
</table>

## Effects

Each one on its own, with default settings. A lot of the color and retro effects exist for all three targets.

<details>
<summary><b>2D sprites and UI</b> (55)</summary>

| Effect | Group | What it does |
|---|---|---|
| [Blur](shaders/2d/effects/blur.gdshader) | Blur & glow | Soft gaussian blur. Pause menus, depth, out of focus backgrounds. |
| [Directional blur](shaders/2d/effects/directional_blur.gdshader) | Blur & glow | Smears the image along one direction. Dashes, speed, motion. |
| [Glow / bloom](shaders/2d/effects/glow_bloom.gdshader) | Blur & glow | Bright parts bleed light around them. Cheap bloom that needs no WorldEnvironment. |
| [Zoom blur](shaders/2d/effects/zoom_blur.gdshader) | Blur & glow | Radial streaks out of a point. Boosts, hyperspace, getting hit hard. |
| [Brightness / contrast / saturation](shaders/2d/effects/brightness_contrast_saturation.gdshader) | Color | The basic image adjustments in one place. |
| [Chromatic aberration](shaders/2d/effects/chromatic_aberration.gdshader) | Color | Splits red and blue apart like a cheap lens. Impacts, glitches, old tv. |
| [Color swap](shaders/2d/effects/color_swap.gdshader) | Color | Replaces exact colors with new ones. Palette swaps, team colors, enemy variants from one sprite. |
| [Gradient map](shaders/2d/effects/gradient_map.gdshader) | Color | Maps brightness onto your own gradient. Night vision, thermal, duotone, stylized palettes. |
| [Gradient overlay](shaders/2d/effects/gradient_overlay.gdshader) | Color | Lays a two-color gradient over the image. Sky tints, fog, fades, shiny UI text. |
| [Grayscale](shaders/2d/effects/grayscale.gdshader) | Color | Removes the color. Stunned, petrified, flashbacks, disabled buttons. |
| [Hue shift](shaders/2d/effects/hue_shift.gdshader) | Color | Rotates all colors around the color wheel, or cycles them like a rainbow. |
| [Invert](shaders/2d/effects/invert.gdshader) | Color | Negative colors. |
| [Rainbow / holo foil](shaders/2d/effects/rainbow_holo_foil.gdshader) | Color | Moving rainbow bands, like a holographic trading card. |
| [Sepia](shaders/2d/effects/sepia.gdshader) | Color | Old photo brown tones. |
| [Sharpen](shaders/2d/effects/sharpen.gdshader) | Color | Crisper edges. Helps upscaled or blurry art. |
| [Split toning](shaders/2d/effects/split_toning.gdshader) | Color | One color in the shadows, another in the highlights. Quick cinematic grading. |
| [Tint](shaders/2d/effects/tint.gdshader) | Color | Colors the image with a blend mode. Poison, frozen, night, team colors. |
| [3D card tilt](shaders/2d/effects/3d_card_tilt.gdshader) | Distort | Fakes a flat card rotating in 3D with perspective. Hover cards, item pickups, coins. |
| [Fisheye / barrel](shaders/2d/effects/fisheye_barrel.gdshader) | Distort | Bulges (positive) or pinches (negative) the image from the center. |
| [Heat haze](shaders/2d/effects/heat_haze.gdshader) | Distort | Rising noisy shimmer. Fire, deserts, engines, magic. |
| [Mirror / kaleidoscope](shaders/2d/effects/mirror_kaleidoscope.gdshader) | Distort | Flips, mirrors halves or folds the image into a kaleidoscope. |
| [Pixelate](shaders/2d/effects/pixelate.gdshader) | Distort | Chunky pixels. Snaps the image to a coarser grid. |
| [Ripple](shaders/2d/effects/ripple.gdshader) | Distort | Rings spreading from a point, like a stone dropped in water. |
| [Scroll](shaders/2d/effects/scroll.gdshader) | Distort | Moves the texture over time. Conveyor belts, waterfalls, parallax layers, energy beams. |
| [Shockwave](shaders/2d/effects/shockwave.gdshader) | Distort | One ring of refraction pushing outwards. Explosions, landings, impacts. |
| [Swirl](shaders/2d/effects/swirl.gdshader) | Distort | Twists the image around a point. Portals, teleport and drain effects. |
| [Tile / repeat](shaders/2d/effects/tile_repeat.gdshader) | Distort | Repeats the image in a grid. |
| [Wave](shaders/2d/effects/wave.gdshader) | Distort | Sine wobble. Underwater, heat, dream sequences, flags. |
| [Zoom / rotate / offset](shaders/2d/effects/zoom_rotate_offset.gdshader) | Distort | Moves the image inside its rect: zoom, rotation, constant spin and offset. |
| [Float / bob](shaders/2d/effects/float_bob.gdshader) | Motion | Idle floating up and down with an optional gentle tilt. Pickups, ghosts, menus. |
| [Squash & stretch](shaders/2d/effects/squash_and_stretch.gdshader) | Motion | Squishy breathing loop that keeps the volume. Slimes, jelly, idle characters. |
| [Wind sway](shaders/2d/effects/wind_sway.gdshader) | Motion | Bends the top of the sprite back and forth, for grass, trees, flags and hanging stuff. |
| [1-bit threshold](shaders/2d/effects/1_bit_threshold.gdshader) | Retro | Two colors only, split by brightness. |
| [Dither](shaders/2d/effects/dither.gdshader) | Retro | Ordered (bayer) dithering down to a few levels per channel. |
| [Glitch slices](shaders/2d/effects/glitch_slices.gdshader) | Retro | Random horizontal bands jump sideways. Damage, corrupted signals, hacking. |
| [LCD / pixel grid](shaders/2d/effects/lcd_pixel_grid.gdshader) | Retro | RGB subpixel stripes or a dark grid between pixels, like a monitor up close. |
| [Posterize](shaders/2d/effects/posterize.gdshader) | Retro | Cuts every channel down to a few levels. Flat, banded, retro. |
| [Retro palette](shaders/2d/effects/retro_palette.gdshader) | Retro | Snaps every pixel to the closest color of a fixed palette, with optional ordered dithering. |
| [Scanlines](shaders/2d/effects/scanlines.gdshader) | Retro | Dark horizontal lines like an old monitor, optionally rolling. |
| [Film grain](shaders/2d/effects/film_grain.gdshader) | Screen | Animated noise over the image. Film, horror, found footage, dust. |
| [Transition](shaders/2d/effects/transition.gdshader) | Screen | Scene transitions driven by one progress value: fade, iris, wipes, diamonds, blinds, noise. |
| [Vignette](shaders/2d/effects/vignette.gdshader) | Screen | Darkens (or colors) the edges. Focus, mood, low health warnings with pulse. |
| [Blink / i-frames](shaders/2d/effects/blink_i_frames.gdshader) | Sprite | Fades the sprite in and out. Invincibility frames, respawn, low battery. |
| [Dissolve](shaders/2d/effects/dissolve.gdshader) | Sprite | Burns or crumbles the sprite away with a glowing edge. Deaths, spawns, teleports. |
| [Drop shadow](shaders/2d/effects/drop_shadow.gdshader) | Sprite | Offset soft shadow behind the sprite. UI icons, floating objects. |
| [Edge fade](shaders/2d/effects/edge_fade.gdshader) | Sprite | Fades the sprite to transparent towards a side. Ground shadows, light beams, soft UI edges. |
| [Hit flash](shaders/2d/effects/hit_flash.gdshader) | Sprite | Fills the shape with a solid color. The classic "got hit" blink. |
| [Hologram](shaders/2d/effects/hologram.gdshader) | Sprite | See-through sci-fi projection: tinted, lined, flickering and glitching. |
| [Outline](shaders/2d/effects/outline.gdshader) | Sprite | Line around the sprite, outside, inside or both. Selection, highlight, readability. |
| [Shine sweep](shaders/2d/effects/shine_sweep.gdshader) | Sprite | A light band that sweeps across every few seconds. Coins, gems, buttons, rare items. |
| [Soft glow (aura)](shaders/2d/effects/soft_glow_aura.gdshader) | Sprite | Soft colored halo around (or inside) the sprite. Power ups, selection, magic items. |
| [Edge detect / ink](shaders/2d/effects/edge_detect_ink.gdshader) | Stylize | Finds edges (sobel). Draw ink lines over the image or keep only the lines for a sketch look. |
| [Halftone](shaders/2d/effects/halftone.gdshader) | Stylize | Comic book print dots, bigger where the image is darker. |
| [Progress fill](shaders/2d/effects/progress_fill.gdshader) | UI | Shows only part of the image: cooldowns, health and loading bars, radial timers. |
| [Shape mask](shaders/2d/effects/shape_mask.gdshader) | UI | Rounded corners, circle or diamond crop with an optional border. Avatars, cards, buttons. |

</details>

<details>
<summary><b>Screen effects</b> (47)</summary>

| Effect | Group | What it does |
|---|---|---|
| [Blur](shaders/screen/effects/blur.gdshader) | Blur & glow | Soft gaussian blur. Pause menus, depth, out of focus backgrounds. |
| [Directional blur](shaders/screen/effects/directional_blur.gdshader) | Blur & glow | Smears the image along one direction. Dashes, speed, motion. |
| [Glow / bloom](shaders/screen/effects/glow_bloom.gdshader) | Blur & glow | Bright parts bleed light around them. Cheap bloom that needs no WorldEnvironment. |
| [Tilt shift](shaders/screen/effects/tilt_shift.gdshader) | Blur & glow | Sharp band in the middle, blurry top and bottom. Makes a scene look like a miniature. |
| [Zoom blur](shaders/screen/effects/zoom_blur.gdshader) | Blur & glow | Radial streaks out of a point. Boosts, hyperspace, getting hit hard. |
| [Brightness / contrast / saturation](shaders/screen/effects/brightness_contrast_saturation.gdshader) | Color | The basic image adjustments in one place. |
| [Chromatic aberration](shaders/screen/effects/chromatic_aberration.gdshader) | Color | Splits red and blue apart like a cheap lens. Impacts, glitches, old tv. |
| [Color swap](shaders/screen/effects/color_swap.gdshader) | Color | Replaces exact colors with new ones. Palette swaps, team colors, enemy variants from one sprite. |
| [Gradient map](shaders/screen/effects/gradient_map.gdshader) | Color | Maps brightness onto your own gradient. Night vision, thermal, duotone, stylized palettes. |
| [Gradient overlay](shaders/screen/effects/gradient_overlay.gdshader) | Color | Lays a two-color gradient over the image. Sky tints, fog, fades, shiny UI text. |
| [Grayscale](shaders/screen/effects/grayscale.gdshader) | Color | Removes the color. Stunned, petrified, flashbacks, disabled buttons. |
| [Hue shift](shaders/screen/effects/hue_shift.gdshader) | Color | Rotates all colors around the color wheel, or cycles them like a rainbow. |
| [Invert](shaders/screen/effects/invert.gdshader) | Color | Negative colors. |
| [Rainbow / holo foil](shaders/screen/effects/rainbow_holo_foil.gdshader) | Color | Moving rainbow bands, like a holographic trading card. |
| [Sepia](shaders/screen/effects/sepia.gdshader) | Color | Old photo brown tones. |
| [Sharpen](shaders/screen/effects/sharpen.gdshader) | Color | Crisper edges. Helps upscaled or blurry art. |
| [Split toning](shaders/screen/effects/split_toning.gdshader) | Color | One color in the shadows, another in the highlights. Quick cinematic grading. |
| [Tint](shaders/screen/effects/tint.gdshader) | Color | Colors the image with a blend mode. Poison, frozen, night, team colors. |
| [Fisheye / barrel](shaders/screen/effects/fisheye_barrel.gdshader) | Distort | Bulges (positive) or pinches (negative) the image from the center. |
| [Heat haze](shaders/screen/effects/heat_haze.gdshader) | Distort | Rising noisy shimmer. Fire, deserts, engines, magic. |
| [Mirror / kaleidoscope](shaders/screen/effects/mirror_kaleidoscope.gdshader) | Distort | Flips, mirrors halves or folds the image into a kaleidoscope. |
| [Pixelate](shaders/screen/effects/pixelate.gdshader) | Distort | Chunky pixels. Snaps the image to a coarser grid. |
| [Ripple](shaders/screen/effects/ripple.gdshader) | Distort | Rings spreading from a point, like a stone dropped in water. |
| [Scroll](shaders/screen/effects/scroll.gdshader) | Distort | Moves the texture over time. Conveyor belts, waterfalls, parallax layers, energy beams. |
| [Shockwave](shaders/screen/effects/shockwave.gdshader) | Distort | One ring of refraction pushing outwards. Explosions, landings, impacts. |
| [Swirl](shaders/screen/effects/swirl.gdshader) | Distort | Twists the image around a point. Portals, teleport and drain effects. |
| [Tile / repeat](shaders/screen/effects/tile_repeat.gdshader) | Distort | Repeats the image in a grid. |
| [Wave](shaders/screen/effects/wave.gdshader) | Distort | Sine wobble. Underwater, heat, dream sequences, flags. |
| [Zoom / rotate / offset](shaders/screen/effects/zoom_rotate_offset.gdshader) | Distort | Moves the image inside its rect: zoom, rotation, constant spin and offset. |
| [1-bit threshold](shaders/screen/effects/1_bit_threshold.gdshader) | Retro | Two colors only, split by brightness. |
| [CRT curve](shaders/screen/effects/crt_curve.gdshader) | Retro | Curved glass with rounded corners, like an old tube TV. Pair it with scanlines. |
| [Dither](shaders/screen/effects/dither.gdshader) | Retro | Ordered (bayer) dithering down to a few levels per channel. |
| [Glitch slices](shaders/screen/effects/glitch_slices.gdshader) | Retro | Random horizontal bands jump sideways. Damage, corrupted signals, hacking. |
| [LCD / pixel grid](shaders/screen/effects/lcd_pixel_grid.gdshader) | Retro | RGB subpixel stripes or a dark grid between pixels, like a monitor up close. |
| [Posterize](shaders/screen/effects/posterize.gdshader) | Retro | Cuts every channel down to a few levels. Flat, banded, retro. |
| [Retro palette](shaders/screen/effects/retro_palette.gdshader) | Retro | Snaps every pixel to the closest color of a fixed palette, with optional ordered dithering. |
| [Scanlines](shaders/screen/effects/scanlines.gdshader) | Retro | Dark horizontal lines like an old monitor, optionally rolling. |
| [VHS tape](shaders/screen/effects/vhs_tape.gdshader) | Retro | Wobbly lines, color bleed, a rolling tracking band and tape noise. |
| [Film grain](shaders/screen/effects/film_grain.gdshader) | Screen | Animated noise over the image. Film, horror, found footage, dust. |
| [Letterbox](shaders/screen/effects/letterbox.gdshader) | Screen | Black cinematic bars top and bottom. |
| [Old film damage](shaders/screen/effects/old_film_damage.gdshader) | Screen | Flickering exposure, vertical scratches and dust specks. Pair with sepia and grain. |
| [Speed lines](shaders/screen/effects/speed_lines.gdshader) | Screen | Anime style radial lines around the edges. Dashes, boosts, dramatic moments. |
| [Transition](shaders/screen/effects/transition.gdshader) | Screen | Scene transitions driven by one progress value: fade, iris, wipes, diamonds, blinds, noise. |
| [Vignette](shaders/screen/effects/vignette.gdshader) | Screen | Darkens (or colors) the edges. Focus, mood, low health warnings with pulse. |
| [ASCII](shaders/screen/effects/ascii.gdshader) | Stylize | Redraws the screen as text characters, darker areas get lighter glyphs. Terminals, hacker scenes. |
| [Edge detect / ink](shaders/screen/effects/edge_detect_ink.gdshader) | Stylize | Finds edges (sobel). Draw ink lines over the image or keep only the lines for a sketch look. |
| [Halftone](shaders/screen/effects/halftone.gdshader) | Stylize | Comic book print dots, bigger where the image is darker. |

</details>

<details>
<summary><b>3D materials</b> (37)</summary>

| Effect | Group | What it does |
|---|---|---|
| [Surface](shaders/3d/effects/surface.gdshader) | Base | The base material: color, optional texture, roughness, metallic and emission. Always on. |
| [Brightness / contrast / saturation](shaders/3d/effects/brightness_contrast_saturation.gdshader) | Color | The basic image adjustments in one place. |
| [Gradient map](shaders/3d/effects/gradient_map.gdshader) | Color | Maps brightness onto your own gradient. Night vision, thermal, duotone, stylized palettes. |
| [Grayscale](shaders/3d/effects/grayscale.gdshader) | Color | Removes the color. Stunned, petrified, flashbacks, disabled buttons. |
| [Hue shift](shaders/3d/effects/hue_shift.gdshader) | Color | Rotates all colors around the color wheel, or cycles them like a rainbow. |
| [Invert](shaders/3d/effects/invert.gdshader) | Color | Negative colors. |
| [Sepia](shaders/3d/effects/sepia.gdshader) | Color | Old photo brown tones. |
| [Split toning](shaders/3d/effects/split_toning.gdshader) | Color | One color in the shadows, another in the highlights. Quick cinematic grading. |
| [Tint](shaders/3d/effects/tint.gdshader) | Color | Colors the image with a blend mode. Poison, frozen, night, team colors. |
| [UV ripple](shaders/3d/effects/uv_ripple.gdshader) | Distort | Wobbles the texture lookup. Water surfaces, heat, magic. |
| [UV scroll](shaders/3d/effects/uv_scroll.gdshader) | Distort | Slides the texture over time. Conveyor belts, rivers, lava, energy. |
| [Dissolve](shaders/3d/effects/dissolve.gdshader) | Glow | Burns the mesh away with glowing edges. Deaths, spawns, teleports, burning paper. |
| [Energy shield](shaders/3d/effects/energy_shield.gdshader) | Glow | Hexagon force field bubble with a moving energy wave and glowing rim. |
| [Hologram](shaders/3d/effects/hologram.gdshader) | Glow | Transparent sci-fi projection with moving scanlines, rim glow, flicker and vertex glitches. |
| [Rim glow (fresnel)](shaders/3d/effects/rim_glow_fresnel.gdshader) | Glow | Glowing edges where the surface turns away from the camera. Ghosts, magic, selection, sci-fi. |
| [Outline pass](shaders/3d/effects/outline_pass.gdshader) | Lighting | Inverted hull outline as a second material (next_pass). The .tres download wires it up for you. |
| [Soft wrap lighting](shaders/3d/effects/soft_wrap_lighting.gdshader) | Lighting | Light wraps around the shadow side (half lambert). Soft, painterly, good for skin and foliage. |
| [Toon shading](shaders/3d/effects/toon_shading.gdshader) | Lighting | Cel shading with hard light bands, a cartoon highlight and a rim light. Pair with the outline pass. |
| [Unshaded](shaders/3d/effects/unshaded.gdshader) | Lighting | Ignores all lights, shows the color as is. UI in 3D, skyboxes, flat stylized looks. |
| [Height gradient](shaders/3d/effects/height_gradient.gdshader) | Material | Colors by height. Stylized terrain, crystals, dark roots and bright tips on grass. |
| [Procedural noise](shaders/3d/effects/procedural_noise.gdshader) | Material | Flowing warped noise between two colors, the bright one glows. Lava, magma, slime, marble, clouds. |
| [Prototype grid](shaders/3d/effects/prototype_grid.gdshader) | Material | World aligned grid for blocking out levels. Stays the same size however you scale the mesh. |
| [Top coverage](shaders/3d/effects/top_coverage.gdshader) | Material | Covers upward facing surfaces with snow, moss, sand or dust. Rotate the mesh and it stays on top. |
| [Triplanar texture](shaders/3d/effects/triplanar_texture.gdshader) | Material | Projects a texture from three sides, no UVs needed and no stretching. Rocks, terrain, cliffs. |
| [Foliage wind](shaders/3d/effects/foliage_wind.gdshader) | Motion | Sways the top of the mesh while the base stays put. Grass, bushes, trees, plants. |
| [Noise wobble](shaders/3d/effects/noise_wobble.gdshader) | Motion | Moves vertices with flowing 3D noise. Slimes, blobs, magic orbs, organic stuff. |
| [Pulse / heartbeat](shaders/3d/effects/pulse_heartbeat.gdshader) | Motion | Inflates the mesh along its normals in a loop. Breathing, beating hearts, charging up. |
| [Twist](shaders/3d/effects/twist.gdshader) | Motion | Twists the mesh around its up axis, more the higher it goes. |
| [Vertex wave](shaders/3d/effects/vertex_wave.gdshader) | Motion | Rolling sine waves up and down. Water planes, flags, cloth, jelly floors. |
| [1-bit threshold](shaders/3d/effects/1_bit_threshold.gdshader) | Retro | Two colors only, split by brightness. |
| [Dither](shaders/3d/effects/dither.gdshader) | Retro | Ordered (bayer) dithering down to a few levels per channel. |
| [PS1 vertex snap](shaders/3d/effects/ps1_vertex_snap.gdshader) | Retro | Snaps vertices to a coarse screen grid, the wobbly look of 90s consoles. |
| [Posterize](shaders/3d/effects/posterize.gdshader) | Retro | Cuts every channel down to a few levels. Flat, banded, retro. |
| [Retro palette](shaders/3d/effects/retro_palette.gdshader) | Retro | Snaps every pixel to the closest color of a fixed palette, with optional ordered dithering. |
| [UV pixelate](shaders/3d/effects/uv_pixelate.gdshader) | Retro | Lowers the texture resolution for a crunchy low-poly look. |
| [Film grain](shaders/3d/effects/film_grain.gdshader) | Screen | Animated noise over the image. Film, horror, found footage, dust. |
| [Hit flash](shaders/3d/effects/hit_flash.gdshader) | Sprite | Fills the shape with a solid color. The classic "got hit" blink. |

</details>

## Good to know

- **Room around sprites.** Effects that draw past the edge of a sprite (outline, glow, drop shadow, wave and so on) grow the quad in `vertex()` to make space. That relies on the UVs going from 0 to 1, so it doesn't work on atlas regions or sprite sheet frames. For those, add transparent padding to the texture itself, or make the shader on the site with padding set to 0.
- **Modulate keeps working.** The 2D shaders pass the node's `modulate` / `self_modulate` through, so tinting from code or an `AnimationPlayer` still does what you expect.
- **Pixel sizes depend on resolution.** Screen effects measure things like pixelate size or scanline spacing in screen pixels. If your project uses a low base resolution with the *viewport* stretch mode, the numbers mean game pixels.
- **Heavy stacks.** Blur, glow and outline sample the texture many times, and stacking them multiplies that. Fine for a few sprites, worth keeping an eye on for a full screen effect on mobile.
- **Tested on** Godot 4.8 with both the Forward+ and Compatibility renderers. Every effect and every option of it was compiled there. Older 4.x versions should work too but weren't tested.

## Issues

If a shader fails to compile or looks different from the site's preview, [open an issue](../../issues/new/choose) with your Godot version, the renderer and the error from the *Output* panel. Effect ideas are welcome there as well.

## License

The shaders and the demo are MIT, so use them in anything, commercial games included. The photos in `demo/assets` come from elsewhere, see [CREDITS.md](CREDITS.md).

The site itself isn't open source. This repo is what it produces.
