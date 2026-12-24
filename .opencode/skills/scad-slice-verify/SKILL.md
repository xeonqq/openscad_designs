---
name: scad-slice-verify
description: Render OpenSCAD .scad designs to STL, slice for Creality Ender 3 V2 with PrusaSlicer using printer.ini, and visually verify the G-code in the 3D viewer server. Use when asked to slice, export G-code, check print parameters, preview toolpaths, or set up the Ender 3 V2 workflow in this repo.
---

# SCAD → Ender 3 V2 slice and 3D verification

End-to-end workflow for this repository: OpenSCAD `.scad` → STL → PrusaSlicer G-code → interactive 3D toolpath viewer.

Required tools (Debian/Ubuntu arm64 or x86_64):

```bash
sudo apt-get update && sudo apt-get install -y prusa-slicer openscad
```

Verify with `openscad --version` and `prusa-slicer --help` (PrusaSlicer has no `--version`).

## 1. Render the SCAD file to STL

Run OpenSCAD from the repo root; `include <../roundedcube.scad>` paths resolve relative to the `.scad` file.

```bash
openscad -o model.stl Qbot/pi_camera_v2_mount.scad
```

OpenSCAD may report `Object may not be a valid 2-manifold` for some designs; PrusaSlicer repairs meshes on import, so continue unless the mesh is empty. `*.stl` is gitignored in this repo.

## 2. Printer profile: Ender 3 V2

`printer.ini` at the repo root is the Ender 3 V2 profile (flat `key = value` format understood by `prusa-slicer --load`). Key settings:

| Setting | Value |
| --- | --- |
| `printer_settings_id` | `Ender 3 V2` |
| `bed_shape` | `0x0,235x0,235x235,0x235` |
| `max_print_height` | `250` |
| `nozzle_diameter` / `filament_diameter` | `0.4` / `1.75` mm |
| `filament_type` | `PLA` |
| `gcode_flavor` | `reprap` |
| `layer_height` / `first_layer_height` | `0.2` / `0.2` mm |
| `perimeters` / `fill_density` | `3` / `20%` |
| `support_material` | `0` (off) |
| `temperature` / `first_layer_temperature` | `200` / `205` °C |
| `bed_temperature` / `first_layer_bed_temperature` | `60` / `60` °C |
| `first_layer_speed` / `perimeter_speed` / `infill_speed` / `solid_infill_speed` / `travel_speed` | `30` / `60` / `80` / `60` / `150` mm/s |
| `retract_length` / `retract_speed` / `deretract_speed` / `retract_lift` | `5` mm / `40` / `25` mm/s / `0.2` mm |
| `default_acceleration` | `500` mm/s² |

To change material, temperature, speed, or supports, edit `printer.ini` and re-slice.

## 3. Slice to G-code

```bash
prusa-slicer \
  --load printer.ini \
  --export-gcode \
  -o output.gcode \
  model.stl
```

PrusaSlicer embeds all effective settings and estimates in `output.gcode` comment headers (`; filament used [mm] = ...`, `; estimated printing time (normal mode) = ...`, `; prusaslicer_config = begin` ... `end`). Warnings such as `Floating bridge anchors` mean supports may be needed; consider `support_material = 1` or redesigning the overhang.

## 4. Render and verify with the 3D viewer server

`gcode_viewer/server.py` (stdlib + numpy) and `gcode_viewer/index.html` (WebGL, no external dependencies) are committed in the repo. Start it from the repo root:

```bash
python3 gcode_viewer/server.py output.gcode --host 0.0.0.0 --port 8000
```

Open `http://localhost:8000/` (or `http://<host-ip>:8000/` from another machine).

Viewer capabilities:
- 3D WebGL toolpath with color-coded move types (perimeter, external, infill/solid, bridge/overhang, skirt, travel), bed grid, orbit (drag), pan (Shift+drag), zoom (scroll), Iso/Top/Front/Reset presets.
- Layer slider (accumulative up to the chosen layer) and All layers toggle, plus Show travel moves / Show bed grid checkboxes.
- Print parameters panel populated from the G-code's embedded effective config, plus a collapsible full settings table.
- Endpoints: `/api/gcode` (JSON moves, layers, metadata, params) and `/api/preview.png?layer=N&size=800` (static top-down PNG render).

Stop the server with `kill $(pgrep -f '^python3 gcode_viewer/server.py$')`.

Quick programmatic verification without a browser:

```bash
curl -s http://127.0.0.1:8000/api/gcode | python3 -c \
  "import sys,json; d=json.load(sys.stdin); print(d['meta']); print({k:d['params'].get(k) for k in ['support_material','temperature','bed_temperature','perimeter_speed','infill_speed','travel_speed','filament_type','nozzle_diameter']})"
```

## 5. Report key print parameters

Always summarize from the effective config in `output.gcode`: support on/off, nozzle and bed temperatures, perimeter/infill/travel/first-layer speeds, material and filament diameter, nozzle size, layer height, retraction, infill density, bed size, model bounding box, layer count, filament usage, and estimated print time.
