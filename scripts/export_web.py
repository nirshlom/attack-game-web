"""Export the repository's Godot source and update only generated Web files."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as temporary:
    output = Path(temporary)
    subprocess.run([
        os.environ.get("GODOT_BIN", "godot"), "--headless",
        "--log-file", str(output / "build.log"), "--path", str(ROOT / "godot_alpha"),
        "--export-release", "Web", str(output / "index.html")
    ], check=True)
    pack = output / "index.pck"
    pack_name = f"campaign-{hashlib.sha256(pack.read_bytes()).hexdigest()[:16]}.pck"
    html = output / "index.html"
    lines = html.read_text().splitlines(keepends=True)
    prefix = "const GODOT_CONFIG = "
    index, = [i for i, line in enumerate(lines) if line.startswith(prefix)]
    config = json.loads(lines[index][len(prefix):].strip().removesuffix(";"))
    config["mainPack"] = pack_name
    config["fileSizes"][pack_name] = config["fileSizes"].pop("index.pck")
    lines[index] = prefix + json.dumps(config, separators=(",", ":")) + ";\n"
    html.write_text("".join(lines))
    shutil.copyfile(pack, ROOT / pack_name)
    for asset in output.glob("index.*"):
        if asset != html:
            shutil.copyfile(asset, ROOT / asset.name)
    shutil.copyfile(html, ROOT / html.name)
    print(f"Web export ready: {pack_name}")
