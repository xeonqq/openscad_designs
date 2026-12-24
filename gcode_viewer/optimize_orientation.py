import argparse
import re
import subprocess
import tempfile
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

ORIENTATIONS = [
    ("0", []),
    ("rx90", ["--rotate-x", "90"]),
    ("rx-90", ["--rotate-x", "-90"]),
    ("rx180", ["--rotate-x", "180"]),
    ("ry90", ["--rotate-y", "90"]),
    ("ry-90", ["--rotate-y", "-90"]),
    ("ry180", ["--rotate-y", "180"]),
]


def slice_once(slicer, inis, stl, out, rotation, supports):
    loads = [item for ini in inis for item in ("--load", str(ini))]
    cmd = [slicer, *loads, *rotation,
           f"--support-material={1 if supports else 0}",
           "--export-gcode", "-o", str(out), str(stl)]
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(proc.stdout + proc.stderr)
    text = out.read_text(errors="replace")
    m = re.search(r"; filament used \[mm\] = ([0-9.]+)", text)
    fil = float(m.group(1)) if m else None
    m = re.search(r"; estimated printing time \(normal mode\) = (.+)", text)
    time = m.group(1).strip() if m else None
    warning = "Consider enabling supports" in proc.stdout
    return {"filament": fil, "time": time, "warning": warning}


def material_of(inis):
    material = None
    for ini in inis:
        for line in ini.read_text(errors="replace").splitlines():
            m = re.match(r"\s*filament_type\s*=\s*(\S+)", line)
            if m:
                material = m.group(1)
    return material.upper() if material else inis[-1].stem.replace("printer_", "").upper()


def render_stl(scad, out):
    proc = subprocess.run(["openscad", "-o", str(out), str(scad)], capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(proc.stdout + proc.stderr)


def seconds(text):
    if not text:
        return 0
    h = re.search(r"(\d+)h", text)
    m = re.search(r"(\d+)m", text)
    s = re.search(r"(\d+)s", text)
    return (int(h.group(1)) if h else 0) * 3600 + (int(m.group(1)) if m else 0) * 60 + (int(s.group(1)) if s else 0)


def main():
    parser = argparse.ArgumentParser(description="Find the orientation needing the least support and slice it")
    parser.add_argument("model", nargs="?", default=str(ROOT / "model.stl"))
    parser.add_argument("--ini", nargs="+", default=[str(ROOT / "printer_pla.ini")])
    parser.add_argument("-o", "--output")
    parser.add_argument("--slicer", default="prusa-slicer")
    args = parser.parse_args()

    model = Path(args.model)
    inis = [Path(i) for i in args.ini]
    material = material_of(inis)
    default_name = f"{model.stem}_{material}_{date.today().isoformat()}.gcode"
    output = Path(args.output) if args.output else ROOT / "gcode" / default_name
    output.parent.mkdir(parents=True, exist_ok=True)
    results = []
    with tempfile.TemporaryDirectory() as tmp:
        if model.suffix.lower() == ".scad":
            stl = Path(tmp) / f"{model.stem}.stl"
            render_stl(model, stl)
        else:
            stl = model
        for label, rot in ORIENTATIONS:
            base = slice_once(args.slicer, inis, stl, Path(tmp) / f"{label}_nosup.gcode", rot, False)
            entry = {"label": label, "rotation": rot, "warning": base["warning"], "support": 0.0, "time": base["time"]}
            if base["warning"]:
                sup = slice_once(args.slicer, inis, stl, Path(tmp) / f"{label}_sup.gcode", rot, True)
                entry["support"] = max(0.0, (sup["filament"] or 0) - (base["filament"] or 0))
                entry["time"] = sup["time"]
            results.append(entry)
            print(f"{label:8} support={entry['support']:7.1f} mm  time={entry['time']:>10}  needs_support={entry['warning']}")

        best = min(results, key=lambda r: (r["support"], seconds(r["time"])))
        final = slice_once(args.slicer, inis, stl, output, best["rotation"], best["warning"])
        print(f"\nSelected: {best['label']} {' '.join(best['rotation'])} | "
              f"supports={'on' if best['warning'] else 'off'} ({best['support']:.1f} mm) | "
              f"time={final['time']} | filament={final['filament']:.1f} mm")
        print(f"G-code written to {output}")


if __name__ == "__main__":
    main()
