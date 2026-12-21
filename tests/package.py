"""Guard the only playable output and verify recovery without touching dist."""
from pathlib import Path
from tempfile import TemporaryDirectory
from shutil import copyfile
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"bench"))
from package import check, single_target, source_policy, PLACE


def rejected(fn, root):
    try:
        fn(root)
    except ValueError:
        return
    raise AssertionError(f"{fn.__name__} accepted invalid output")


with TemporaryDirectory() as tmp:
    root=Path(tmp)
    for key in (PLACE,"SHA256SUMS.txt"):
        copyfile(Path("dist")/key,root/key)
    check(root)
    sub=root/"nested"
    sub.mkdir()
    for key in ("second.RBXL","preview.rbxlx","map.project.json"):
        with TemporaryDirectory(dir=sub) as d:
            (Path(d)/key).touch()
            rejected(single_target,root)
    with (root/PLACE).open("ab") as f:
        f.write(b" ")
    rejected(check,root)
    copyfile(Path("dist")/PLACE,root/PLACE)
    check(root)
    (root/"bench").mkdir()
    for key in ("build.py","bench/design.py"):
        copyfile(key,root/key)
    source_policy(root)
    (sub/"extra.py").write_text('run([rojo, "build", project])')
    rejected(source_policy,root)
print("Rejected nested places, extra projects, alternate producers and changed bytes. Recovery passed.")
