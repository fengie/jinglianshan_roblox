from pathlib import Path
import subprocess
import sys
import tempfile

here = Path(__file__).resolve().parent
for source, case in [("Pilgrimage","server"),("Cultivation","valley")]:
    script = (here.parent / f"src/{source}.server.luau").read_text(encoding="utf8")
    fixture = (here / f"{case}.luau").read_text(encoding="utf8")
    assert fixture.count("-- SERVER_SOURCE") == 1
    with tempfile.NamedTemporaryFile("w", dir=here, suffix=".luau", encoding="utf8", delete=False) as f:
        f.write(fixture.replace("-- SERVER_SOURCE", script))
    try:
        subprocess.run([sys.argv[1] if len(sys.argv)>1 else "luau", f.name], check=True)
    finally:
        Path(f.name).unlink()
