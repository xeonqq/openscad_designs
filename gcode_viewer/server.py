import argparse
import json
import math
import re
import struct
import subprocess
import zlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_GCODE = ROOT / "output.gcode"

TYPE_CODE = {
    "Skirt/Brim": 4,
    "Skirt": 4,
    "Brim": 4,
    "External": 1,
    "External perimeters": 1,
    "Perimeter": 0,
    "Internal": 0,
    "Solid": 2,
    "Infill": 2,
    "Top": 2,
    "Bottom": 2,
    "Bridge": 3,
    "Overhang": 3,
    "Support": 3,
    "Support material": 3,
}

CATEGORY_NAMES = ["Perimeter", "External", "Infill/Solid", "Bridge/Overhang", "Skirt", "Travel"]
COLORS = np.array([
    [56, 189, 248],
    [34, 197, 94],
    [245, 158, 11],
    [239, 68, 68],
    [168, 85, 247],
    [70, 85, 105],
], dtype=np.uint8)


def parse_gcode(path):
    moves = []
    layers = []
    meta = {}
    params = {}
    in_config = False
    x = y = z = e = 0.0
    cur_type = "Custom"
    cur_z = 0.0
    bed_size = 235.0

    with open(path, "r", errors="replace") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            if line.startswith(";"):
                if line.startswith("; prusaslicer_config = begin"):
                    in_config = True
                elif line.startswith("; prusaslicer_config = end"):
                    in_config = False
                elif in_config and line.startswith("; ") and "=" in line:
                    k, v = line[2:].split("=", 1)
                    params[k.strip()] = v.strip()
                elif line.startswith(";TYPE:"):
                    cur_type = line[6:].strip()
                elif line.startswith(";Z:"):
                    try:
                        cur_z = float(line[3:].strip())
                    except ValueError:
                        pass
                elif line.startswith(";LAYER_CHANGE"):
                    layers.append({"z": cur_z, "start": len(moves)})
                elif "estimated printing time" in line and "=" in line:
                    meta["time"] = line.split("=", 1)[1].strip()
                elif "filament used [mm]" in line and "=" in line:
                    meta["filament_mm"] = line.split("=", 1)[1].strip()
                elif "filament used [cm3]" in line and "=" in line:
                    meta["filament_cm3"] = line.split("=", 1)[1].strip()
                elif line.startswith("; bed_shape = ") or line.startswith(";bed_shape = "):
                    try:
                        pts = line.split("=", 1)[1].strip().split(",")
                        bed_size = max(float(p.split("x")[0]) for p in pts)
                    except (ValueError, IndexError):
                        pass
                continue

            code = line.split(";", 1)[0].strip()
            parts = code.split()
            if not parts or parts[0] not in ("G0", "G1"):
                continue
            nx, ny, nz, ne = x, y, z, e
            for part in parts[1:]:
                axis = part[0]
                try:
                    val = float(part[1:])
                except (ValueError, IndexError):
                    continue
                if axis == "X":
                    nx = val
                elif axis == "Y":
                    ny = val
                elif axis == "Z":
                    nz = val
                elif axis == "E":
                    ne = val
            de = ne - e
            moved = math.hypot(nx - x, ny - y) > 1e-4
            if de > 1e-5 and moved:
                moves.append([round(x, 3), round(y, 3), round(nx, 3), round(ny, 3), round(cur_z, 3), TYPE_CODE.get(cur_type, 2)])
            elif moved and de <= 1e-5:
                moves.append([round(x, 3), round(y, 3), round(nx, 3), round(ny, 3), round(cur_z, 3), 5])
            x, y, z, e = nx, ny, nz, ne

    if not layers:
        layers.append({"z": 0.0, "start": 0})
    for i, layer in enumerate(layers):
        layer["end"] = layers[i + 1]["start"] if i + 1 < len(layers) else len(moves)

    xs = [m[0] for m in moves] + [m[2] for m in moves]
    ys = [m[1] for m in moves] + [m[3] for m in moves]
    zs = [m[4] for m in moves]
    if xs:
        bbox = [min(xs), min(ys), max(xs), max(ys), min(zs), max(zs)]
    else:
        bbox = [0.0, 0.0, 1.0, 1.0, 0.0, 0.0]

    meta.update({
        "file": path.name,
        "moves": len(moves),
        "layers": len(layers),
        "bbox": [round(v, 3) for v in bbox],
        "bed_size": bed_size,
    })
    return {"meta": meta, "layers": layers, "moves": moves, "params": params}


def render_png(data, layer=None, size=800):
    bed = float(data["meta"]["bed_size"])
    moves = data["moves"]
    if layer is not None and 0 <= layer < len(data["layers"]):
        lv = data["layers"][layer]
        moves = moves[lv["start"]:lv["end"]]

    img = np.zeros((size, size, 3), dtype=np.uint8)
    img[:, :] = (11, 16, 32)

    pad = 24
    scale = (size - 2 * pad) / bed

    def to_px(x, y):
        return int(round(pad + x * scale)), int(round(size - pad - y * scale))

    for g in range(0, int(bed) + 1, 25):
        p0 = to_px(g, 0)
        p1 = to_px(g, bed)
        img[max(0, p1[1]):min(size, p0[1]), p0[0], :] = (32, 42, 64)
        p0 = to_px(0, g)
        p1 = to_px(bed, g)
        img[p0[1], max(0, p0[0]):min(size, p1[0]), :] = (32, 42, 64)

    bx0, by0 = to_px(0, 0)
    bx1, by1 = to_px(bed, bed)
    img[max(0, by1):min(size, by0 + 1), max(0, bx0):min(size, bx1 + 1), :] = (48, 62, 90)
    img[by1 + 1:by0, bx0 + 1:bx1, :] = (11, 16, 32)

    for x0, y0, x1, y1, _, cat in moves:
        if cat == 5:
            continue
        ax, ay = to_px(x0, y0)
        bx, by = to_px(x1, y1)
        steps = max(1, int(math.hypot(bx - ax, by - ay) * 2))
        color = COLORS[cat] if cat < len(COLORS) else COLORS[2]
        for i in range(steps + 1):
            px = int(round(ax + (bx - ax) * i / steps))
            py = int(round(ay + (by - ay) * i / steps))
            if pad <= px < size - pad and pad <= py < size - pad:
                img[py, px] = color

    raw = b"".join(b"\x00" + img[y].tobytes() for y in range(size))

    def chunk(tag, payload):
        return struct.pack(">I", len(payload)) + tag + payload + struct.pack(">I", zlib.crc32(tag + payload) & 0xFFFFFFFF)

    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 6))
            + chunk(b"IEND", b""))


OCTOPRINT_HOSTS = ["octopi.local", "192.168.178.124"]
OCTOPRINT_USER = "qq"
OCTOPRINT_DEST = "~/.octoprint/uploads/"


def scp_upload(gcode_path, hosts):
    attempts = []
    for host in hosts:
        if not re.fullmatch(r"[A-Za-z0-9._-]+", host):
            attempts.append({"host": host, "ok": False, "error": "invalid host"})
            continue
        target = f"{OCTOPRINT_USER}@{host}:{OCTOPRINT_DEST}"
        proc = subprocess.run(
            ["scp", "-o", "BatchMode=yes", "-o", "ConnectTimeout=5", str(gcode_path), target],
            capture_output=True, text=True,
        )
        ok = proc.returncode == 0
        attempts.append({"host": host, "ok": ok, "target": target,
                         "error": (proc.stderr or proc.stdout).strip()})
        if ok:
            return {"ok": True, "host": host, "target": target, "attempts": attempts}
    return {"ok": False, "attempts": attempts}


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def send_bytes(self, payload, content_type, status=200):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def do_GET(self):
        parsed = urlparse(self.path)
        params = parse_qs(parsed.query)
        if parsed.path in ("/", "/index.html"):
            self.send_bytes((ROOT / "gcode_viewer" / "index.html").read_bytes(), "text/html; charset=utf-8")
        elif parsed.path == "/api/gcode":
            self.send_bytes(json.dumps(DATA, separators=(",", ":")).encode(), "application/json")
        elif parsed.path == "/api/preview.png":
            layer = None
            if "layer" in params:
                try:
                    layer = int(params["layer"][0])
                except ValueError:
                    pass
            size = 800
            if "size" in params:
                size = max(100, min(2000, int(params["size"][0])))
            self.send_bytes(render_png(DATA, layer, size), "image/png")
        else:
            self.send_bytes(b"Not found", "text/plain", 404)

    def do_POST(self):
        if urlparse(self.path).path != "/api/upload":
            self.send_bytes(b"Not found", "text/plain", 404)
            return
        length = int(self.headers.get("Content-Length", "0"))
        body = json.loads(self.rfile.read(length) or b"{}")
        hosts = body.get("hosts") or OCTOPRINT_HOSTS
        if isinstance(hosts, str):
            hosts = [hosts]
        result = scp_upload(GCODE_PATH, hosts[:4])
        self.send_bytes(json.dumps(result).encode(), "application/json", 200 if result["ok"] else 502)


def main():
    parser = argparse.ArgumentParser(description="Serve an interactive G-code preview")
    parser.add_argument("gcode", nargs="?", default=str(DEFAULT_GCODE))
    parser.add_argument("--host", default="0.0.0.0")
    parser.add_argument("--port", type=int, default=8000)
    args = parser.parse_args()

    global DATA, GCODE_PATH
    GCODE_PATH = Path(args.gcode)
    DATA = parse_gcode(GCODE_PATH)
    server = ThreadingHTTPServer((args.host, args.port), Handler)
    print(f"G-code viewer: http://{args.host}:{args.port}/ ({DATA['meta']['file']}, {DATA['meta']['layers']} layers)", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
