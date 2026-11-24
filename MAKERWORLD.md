# Palm Rest for Charybdis Mini 3x6 (trackball) + TBK-Mini — fused to the bottom plate

A palm rest that is printed **in one piece with the bottom plate**. It replaces the flush bottom plate of each half,
so the rest can't slide away from the keyboard and there is nothing to glue or screw.

- **Right half:** Charybdis Mini 3x6 with trackball. The rest wraps around the trackball housing with clearance.
- **Left half:** TBK-Mini (no trackball), mirrored so the thumb side is on the inside.

## Features
- Ergonomic ramp from the keyboard (17 mm) up to the full palm height (42 mm)
- **4° sideways tilt:** the thumb side is higher than the pinky side, for a slightly tented hand position
- Long flat zone under the pinky side, shorter toward the thumb
- Rounded top edges, rounded front corners
- Two Ø10.5 × 1 mm recesses for rubber feet (same size as the ones in the plate)
- Rest length 110 mm, front width 110 mm

## Printing
- Print as it lies in the file: **plate side down, no supports needed**
- PLA or PETG, 0.2 mm layers
- 3 walls, 10–15 % infill (gyroid works well). The rest is solid in the model; the infill keeps it light
- Brim optional (large flat footprint)

## Assembly
1. Move the electronics and case from your original flush bottom plate to the printed part. The screw holes are the
   same as on the original plate
2. Stick rubber feet into the plate recesses and the two recesses under the rest

## Customize (OpenSCAD)
The `.scad` file is included.The most useful settings:

| Setting | Default | What it does |
|---|---|---|
| `half` | `"right"` | `"right"` (trackball) or `"left"` (TBK-Mini) |
| `rest_height` | 42 | height at the front, pinky side (mm, from the underside) |
| `body_height` | 17 | height where the ramp starts at the keyboard |
| `tilt_angle` | 4 | sideways tilt in degrees (0 = level) |
| `rest_depth` | 110 | length of the rest |
| `rest_width` | 110 | width at the front edge |
| `gap` | 2 | distance between keyboard and rest |

Command line: `openscad -D 'half="left"' -o left.stl palm_rest_3x6_mini.scad`
Download the base models from Bastard Keyboards and put them in two folders next to the `.scad` file; the plate files are read from there:
- `3x6 mini/` ← files from https://github.com/Bastardkb/Charybdis/tree/main/files/3x6%20mini
- `TBK-Mini left/` ← files from https://github.com/Bastardkb/TBK-Mini/tree/master/files

## Compatibility
Made for the flush bottom plates of the Charybdis Mini 3x6 (trackball half) and the TBK-Mini (left half), with the
trackball adapter `adapter_v4_bottom` + `sensor_cover`. The fit of others is not tested

## Credits & license
The keyboards and all base models are by **Bastard Keyboards** – https://bastardkb.com · docs: https://docs.bastardkb.com
This palm rest is a remix built on these files:

- **Charybdis Mini 3x6** – case `CMini_v1_v11.step`, plate `plate_flush_v1_v1.stl`:
  https://github.com/Bastardkb/Charybdis/tree/main/files/3x6%20mini
- **Trackball adapter & sensor cover** – `adapter_v4_bottom_v17.stl`, `sensor_cover_v51.stl`:
  https://github.com/Bastardkb/Charybdis/tree/main/files
- **TBK-Mini** – case `mini_v3 v29.step`, plate `plate_flush_v1_v2.stl`:
  https://github.com/Bastardkb/TBK-Mini/tree/master/files

The original models are licensed under **CC BY-NC-SA 4.0** (Attribution-NonCommercial-ShareAlike), so this remix is
published under the same license: credit Bastard Keyboards, no commercial use, share alike.
