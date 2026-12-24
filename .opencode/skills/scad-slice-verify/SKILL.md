---
name: scad-slice-verify
description: Render OpenSCAD .scad designs to STL, slice for Creality Ender 3 V2 with PrusaSlicer using a material printer profile (`printer_pla.ini` / `printer_petg.ini`), and visually verify the G-code in the 3D viewer server. Always asks the user which material (PLA, PETG, ...) before slicing. Use when asked to slice, export G-code, check print parameters, preview toolpaths, or set up the Ender 3 V2 workflow in this repo.
---

# SCAD → Ender 3 V2 slice and 3D verification

End-to-end workflow for this repository: OpenSCAD `.scad` → STL → PrusaSlicer G-code → interactive 3D toolpath viewer.

## 0. Ask the material first (mandatory)

Before any rendering or slicing, ask the user which material this print will use — e.g. via a question with options PLA / PETG / other. Never assume the material from a previous run, and do not default to the ini's current value without confirming. The answer decides which profile to load in step 2:

- **PLA** → `printer_pla.ini`
- **PETG** → `printer_petg.ini`
- Another supported material → copy the closest profile to a new `printer_<material>.ini`, adjust temperatures/fan/speeds per that material, and note the new file in this skill.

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

Use the profile chosen in step 0: `printer_pla.ini` (PLA) or `printer_petg.ini` (PETG). Both are the Ender 3 V2 profile in flat `key = value` format understood by `prusa-slicer --load`; every later command takes it via `--load <profile>`. Key settings (PLA profile; PETG differs in temperatures, fan, and speeds):

| Setting | PLA | PETG |
| --- | --- | --- |
| `filament_type` | `PLA` | `PETG` |
| `temperature` / `first_layer_temperature` | `200` / `205` °C | `240` / `240` °C |
| `bed_temperature` / `first_layer_bed_temperature` | `60` / `60` °C | `80` / `80` °C |
| `fan_speed` | `100` | `50` |
| `first_layer_speed` / `perimeter_speed` / `infill_speed` / `solid_infill_speed` | `30` / `60` / `80` / `60` mm/s | `25` / `40` / `50` / `40` mm/s |
| `retract_length` | `5` mm | `4.5` mm |

| Setting | Value (shared) |
| --- | --- |
| `printer_settings_id` | `Ender 3 V2` (PETG: `Ender 3 V2 PETG`) |
| `bed_shape` | `0x0,235x0,235x235,0x235` |
| `max_print_height` | `250` |
| `nozzle_diameter` / `filament_diameter` | `0.4` / `1.75` mm |
| `gcode_flavor` | `reprap` |
| `layer_height` / `first_layer_height` | `0.2` / `0.2` mm |
| `perimeters` / `fill_density` | `3` / `20%` |
| `support_material` | `0` (off) |
| `travel_speed` | `150` mm/s |
| `retract_speed` / `deretract_speed` / `retract_lift` | `40` / `25` mm/s / `0.2` mm (PETG retraction speeds: `35` / `20`) |
| `default_acceleration` | `500` mm/s² |

The `start_gcode` and `end_gcode` are adapted from the Ender 3 custom Cura start/end: `G28`, `G29` auto bed leveling, two priming lines along Y, and a retract/wipe/present-print ending. PrusaSlicer placeholder syntax differs from Cura: `{machine_depth}` is not valid (use the literal bed depth `235`), and extruder temperatures are vectors (`{first_layer_temperature[0]}` rather than `{first_layer_temperature}`). `M109 S{first_layer_temperature[0]}` is placed at the start so the nozzle reaches printing temperature before `G29` and priming; `G29` requires firmware with a bed-leveling probe.

G-code output convention: save to `gcode/<scad_basename>_<MATERIAL>_<YYYY-MM-DD>.gcode` (e.g. `Qbot/pi_camera_v2_mount.scad` with `printer_petg.ini` → `gcode/pi_camera_v2_mount_PETG_2026-12-24.gcode`). MATERIAL comes from `filament_type` in the loaded profile(s), and the date is the current local date. The `gcode/` folder and `*.stl` are gitignored.

For easy-to-remove PETG supports, `printer_petg.ini` uses `support_material_style = organic`, `support_material_contact_distance = 0.3` (Z gap), and `support_material_interface_layers = 0`; avoid combining `tree` style with 0 interface layers on PrusaSlicer 2.9.2 (segfault).

To change material, temperature, speed, or supports, edit the chosen profile (`printer_pla.ini` or `printer_petg.ini`) and re-slice. All example commands below use `--load <profile>`; substitute the profile from step 0.

## 3. Choose the orientation that needs the least support, then slice

PrusaSlicer's CLI does **not** search orientations for minimal supports: `--load`/`--export-gcode` slices the model in the orientation it is given, and `support_material_auto = 1` only decides where to place supports for that fixed orientation. (The GUI has an interactive *Optimize orientation → Reduced overhang slopes* tool, but it is not available from the CLI.) When a plain slice warns `Floating bridge anchors` / `Consider enabling supports`, do not simply enable supports in the first orientation — compare the 7 right-angle orientations first and enable supports only for the winner if support is still unavoidable.

`gcode_viewer/optimize_orientation.py` does this automatically:

```bash
python3 gcode_viewer/optimize_orientation.py Qbot/pi_camera_v2_mount.scad --ini <profile.ini>
```

It accepts a `.scad` file (rendering the STL itself) or an `.stl`, and writes `gcode/<basename>_<MATERIAL>_<YYYY-MM-DD>.gcode` by default (`-o` overrides the path). `--ini` accepts one or more profiles. It slices each orientation (`0`, `rx90`, `rx-90`, `rx180`, `ry90`, `ry-90`, `ry180`) with supports off: if PrusaSlicer warns that supports are needed, it also slices with `--support-material=1` and measures the extra filament. It picks the orientation with the least support filament (tie-break: print time), then writes the final G-code with `--support-material=1` for that placement, or supports off if none were needed.

For `Qbot/pi_camera_v2_mount.scad` the winner is `--rotate-x -90`: 365.5 mm support filament vs 530.4 mm in the original orientation (and 1242–1626 mm for the others). Equivalent manual command:

```bash
prusa-slicer --load <profile.ini> --rotate-x -90 --support-material=1 \
  --export-gcode -o gcode/pi_camera_v2_mount_<MATERIAL>_<YYYY-MM-DD>.gcode model.stl
```

PrusaSlicer embeds all effective settings and estimates near the **end** of the G-code file (`; filament used [mm] = ...`, `; estimated printing time (normal mode) = ...`, `; prusaslicer_config = begin` ... `end`). Warnings such as `Floating bridge anchors` mean supports may be needed; a design with unavoidable overhangs can also be redesigned to remove them.

## 4. Render and verify with the 3D viewer server

`gcode_viewer/server.py` (stdlib + numpy) and `gcode_viewer/index.html` (WebGL, no external dependencies) are committed in the repo. Start it from the repo root:

```bash
python3 gcode_viewer/server.py gcode/pi_camera_v2_mount_<MATERIAL>_<YYYY-MM-DD>.gcode --host 0.0.0.0 --port 8000
```

Open `http://localhost:8000/` (or `http://<host-ip>:8000/` from another machine).

Viewer capabilities:
- 3D WebGL toolpath with color-coded move types (perimeter, external, infill/solid, bridge/overhang, skirt, travel), bed grid, orbit (drag), pan (Shift+drag), zoom (scroll), Iso/Top/Front/Reset presets.
- Layer slider (accumulative up to the chosen layer) and All layers toggle, plus Show travel moves / Show bed grid checkboxes.
- Print parameters panel populated from the G-code's embedded effective config, plus a collapsible full settings table.
- **SCP to OctoPrint** button: POST `/api/upload` copies the served G-code via `scp` to `qq@<host>:~/.octoprint/uploads/`. It tries `octopi.local` first and falls back to `192.168.178.124`; the host field overrides this. Note `octopi.local` does not resolve on this client because no mDNS/Avahi resolver is installed (`avahi-daemon` absent, `/etc/nsswitch.conf` has no `mdns4_minimal`, `systemd-resolved` MulticastDNS commented out), so SCP succeeds via the IP. SSH key auth is already configured; OctoPrint's upload folder on the Pi is `~/.octoprint/uploads/` (not `./octoprint/uploads/`).
- Endpoints: `/api/gcode` (JSON moves, layers, metadata, params) and `/api/preview.png?layer=N&size=800` (static top-down PNG render).

Stop the server with `kill $(pgrep -f '^python3 gcode_viewer/server.py$')`.

Quick programmatic verification without a browser:

```bash
curl -s http://127.0.0.1:8000/api/gcode | python3 -c \
  "import sys,json; d=json.load(sys.stdin); print(d['meta']); print({k:d['params'].get(k) for k in ['support_material','temperature','bed_temperature','perimeter_speed','infill_speed','travel_speed','filament_type','nozzle_diameter']})"
```

## 5. Report key print parameters

Always summarize from the effective config in the generated G-code: support on/off, nozzle and bed temperatures, perimeter/infill/travel/first-layer speeds, material and filament diameter, nozzle size, layer height, retraction, infill density, bed size, model bounding box, layer count, filament usage, and estimated print time.
