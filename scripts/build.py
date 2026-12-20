"""Build and package Garbage Hero using the official Godot desktop exporter."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
import tarfile
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / "game"
ENGINE = "4.7.2.stable.official.ed1daf0bf"
TARGETS = {
    "windows": ("Windows x86_64", "GarbageHero.exe", ".zip"),
    "linux": ("Linux x86_64", "GarbageHero.x86_64", ".tar.gz"),
}
QA = ["game/tests/session_test.gd", "game/tests/progression_test.gd", "game/tests/potions_test.gd",
      "game/tests/equipment_test.gd", "game/tests/quest_book_test.gd", "game/tests/appraisal_test.gd", "tests/title_flow.gd",
      "game/tests/expansion_session_test.gd", "game/tests/arsenal_test.gd", "game/tests/world_test.gd", "game/tests/fog_of_war_test.gd",
      "game/tests/expansion_030_test.gd", "game/tests/item_expansion_test.gd",
      "game/tests/content_030_test.gd", "game/tests/ecology_test.gd",
      "game/tests/combat_expansion_test.gd", "game/tests/combat_boundary_test.gd", "game/tests/world_traversal_test.gd",
      "game/tests/terrain_query_test.gd",
      "game/tests/mark_geometry_test.gd",
      "game/tests/player_test.gd", "game/tests/enemy_test.gd",
      "game/tests/save_guard_test.gd", "game/tests/audit_regression_test.gd",
      "tests/retry_cleave.gd", "tests/mixed_groups.gd", "tests/forest_paths.gd", "tests/progression_input.gd",
      "tests/area_map.gd", "tests/audio_shutdown.gd", "tests/ui_030.gd",
      "tests/ui_workshop.gd", "tests/ui_workshop_wide.gd", "tests/ui_hint_stability.gd", "tests/ui_workshop_review.gd",
      "tests/field_services_input.gd", "tests/jobs_combat.gd", "tests/potion_input.gd", "tests/expedition_layout.gd", "tests/minimap_fow.gd",
      "tests/village_interiors.gd", "game/tests/phase4_combat_test.gd", "tests/phase4_ui_input.gd",
      "game/tests/phase5_encounters_test.gd", "tests/phase5_combat_ui.gd"]


def version():
    setting = re.search(r'^config/version="(\d+\.\d+\.\d+)"$', (GAME / "project.godot").read_text("utf-8"), re.M)
    if not setting:
        raise ValueError("Missing numeric config/version in game/project.godot")
    return setting.group(1)


def run(args, *, cwd=ROOT, env=None, timeout=600, log=None):
    process = subprocess.run(args, cwd=cwd, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                             encoding="utf-8", errors="replace", timeout=timeout)
    print(process.stdout, end="", flush=True)
    output = process.stdout
    if log is not None and log.is_file():
        output += "\n" + log.read_text("utf-8", errors="replace")
    errors = re.findall(r'^\s*(?:SCRIPT ERROR|ERROR):.*$', output, re.M)
    if process.returncode or errors:
        raise RuntimeError(f"{args[0]} failed ({process.returncode}): " + "\n".join(errors[:5]))
    return process.stdout.strip()


def package(target, godot, dist, release):
    preset, executable, extension = TARGETS[target]
    stem = f"GarbageHero-v{release}-{target}-x86_64"
    with tempfile.TemporaryDirectory(dir=dist, prefix=".build-") as temporary:
        work = Path(temporary)
        app = work / stem
        app.mkdir()
        run([godot, "--headless", "--path", GAME, "--export-release", preset, app / executable])
        for name in [executable, "GarbageHero.pck"]:
            if not (app / name).is_file() or not (app / name).stat().st_size:
                raise RuntimeError(f"Missing exported {name}")
        for name in ["LICENSE", "NOTICE"]:
            shutil.copy2(ROOT / name, app / name)
        shutil.copytree(ROOT / "licenses", app / "licenses")
        shutil.copy2(GAME / "assets/fonts/OFL.txt", app / "licenses/NotoSansKR-OFL.txt")
        archive = work / (stem + extension)
        if target == "windows":
            with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED, compresslevel=5) as bundle:
                for path in sorted(app.rglob("*")):
                    if path.is_file():
                        bundle.write(path, path.relative_to(work))
        else:
            with tarfile.open(archive, "w:gz", compresslevel=5) as bundle:
                for path in sorted(app.rglob("*")):
                    if path.is_file():
                        info = bundle.gettarinfo(str(path), str(path.relative_to(work)).replace(os.sep, "/"))
                        info.mode = 0o755 if path.name == executable else 0o644
                        info.uid = info.gid = 0
                        info.uname = info.gname = ""
                        with path.open("rb") as source:
                            bundle.addfile(info, source)
        result = dist / archive.name
        os.replace(archive, result)
        print(result, flush=True)
        return result


def native_target():
    return {"win32": "windows", "linux": "linux"}.get(sys.platform)


def test_benchmark_cancel(godot):
    with tempfile.TemporaryDirectory(prefix="garbagehero-benchmark-cancel-") as folder:
        result = Path(folder) / "result.json"
        process = subprocess.run(
            [godot, "--headless", "--fixed-fps", "60", "--path", str(GAME),
             "--script", str(ROOT / "tests/benchmark_cancel.gd"), "--", "--benchmark",
             "--benchmark-warmup=1", "--benchmark-seconds=10", f"--benchmark-output={result}"],
            cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            encoding="utf-8", errors="replace", timeout=90)
        print(process.stdout, end="", flush=True)
        data = json.loads(result.read_text("utf-8")) if result.is_file() else {}
        if process.returncode != 6 or "error" not in data or "p95_ms" in data:
            raise RuntimeError("A paused benchmark must reject its result.")
        if re.search(r'^\s*(?:SCRIPT ERROR|ERROR):', process.stdout, re.M):
            raise RuntimeError("Benchmark cancellation produced an engine error.")
        print("Paused benchmark rejected after collecting active samples.", flush=True)


def verify_pck_entries(pck_path: Path, target: str) -> None:
    """Parse the full GDPC directory table and reject forbidden dev/source entries."""
    with pck_path.open("rb") as f:
        magic = f.read(4)
        if magic != b"GDPC":
            raise RuntimeError(f"Invalid PCK magic in {pck_path}: {magic!r}")
        fmt_ver, _maj, _min, _patch, flags = struct.unpack("<IIIII", f.read(20))
        if flags & 1:
            raise RuntimeError(f"Encrypted PCK directory unsupported for audit: {pck_path}")
        _file_base = struct.unpack("<Q", f.read(8))[0]
        if fmt_ver >= 3:
            dir_offset = struct.unpack("<Q", f.read(8))[0]
            f.seek(dir_offset)
        else:
            f.seek(16 * 4, os.SEEK_CUR)
        file_count = struct.unpack("<I", f.read(4))[0]
        if file_count <= 0:
            raise RuntimeError(f"PCK contains no entries: {pck_path}")
        forbidden = []
        for _ in range(file_count):
            plen = struct.unpack("<I", f.read(4))[0]
            raw = f.read(plen)
            f.seek(36, os.SEEK_CUR)
            entry = raw.rstrip(b"\x00").decode("utf-8", errors="replace").replace("\\", "/")
            if entry.startswith("res://"):
                entry = entry[6:]
            low = entry.lstrip("/").lower()
            if (
                low == ".mcp"
                or low.startswith(".mcp/")
                or "/.mcp/" in low
                or low == "tests"
                or low.startswith("tests/")
                or "/tests/" in low
                or re.search(r"(?:^|/)[^/]*\.blend", low) is not None
            ):
                forbidden.append(entry)
    if forbidden:
        raise RuntimeError(
            f"Forbidden entries found in {target} PCK ({len(forbidden)}): " + ", ".join(forbidden[:10])
        )
    print(f"GDPC_AUDIT {target} fmt={fmt_ver} entries={file_count} forbidden=0", flush=True)


def smoke(archive, target, release, godot=None):
    if native_target() != target:
        raise RuntimeError("Run the package smoke test on its target operating system.")
    _, executable, _ = TARGETS[target]
    with tempfile.TemporaryDirectory(prefix="garbagehero-smoke-") as temporary:
        work = Path(temporary)
        # 이 단계는 방금 만든 패키지를 별도 디렉터리에 풀어 그 안의 실행 파일로 검증한다.
        if target == "windows":
            with zipfile.ZipFile(archive) as bundle:
                bundle.extractall(work)
        else:
            with tarfile.open(archive) as bundle:
                bundle.extractall(work, filter="data")
        app = work / f"GarbageHero-v{release}-{target}-x86_64"
        save = work / "save"
        log = work / "startup.log"
        env = {**os.environ, "GARBAGEHERO_SAVE_DIR": str(save),
               "GARBAGEHERO_SETTINGS_PATH": str(work / "settings.cfg")}
        run([app / executable, "--headless", "--fixed-fps", "60", "--quit-after", "120",
             "--log-file", log], cwd=app, env=env, timeout=120, log=log)
        if list(save.rglob("*.sav")):
            raise RuntimeError("Title screen wrote to a save before selection.")
        driver = work / "title_driver.gd"
        shutil.copyfile(ROOT / "tests/packaged_title_driver.gd", driver)
        (app / "override.cfg").write_text('[autoload]\nTitleProbe="*' + driver.as_posix() + '"\n', encoding="utf-8")
        for action in ("new", "continue"):
            result = work / f"title-{action}.txt"
            probe_log = work / f"title-{action}.log"
            run([app / executable, "--headless", "--fixed-fps", "60", "--quit-after", "600",
                 "--log-file", probe_log], cwd=app, env={**env, "GH_TITLE_PROBE": action,
                 "GH_TITLE_RESULT": str(result)}, timeout=120, log=probe_log)
            if not result.exists() or result.read_text("utf-8") != action:
                raise RuntimeError(f"Packaged title input did not reach town via {action}.")
        valid_save = False
        for slot in save.glob("slot-*.sav"):
            content = slot.read_bytes()
            if content[:4] == b"GH01" and hashlib.sha256(content[36:]).digest() == content[4:36]:
                valid_save = True
                break
        if not valid_save:
            raise RuntimeError("The packaged main scene did not create a valid save.")
        verify_pck_entries(app / "GarbageHero.pck", target)
        if godot:
            iso = work / "isolated"
            iso.mkdir()
            (iso / "project.godot").write_text('config_version=5\n[application]\nconfig/name="PackCheck"\n', encoding="utf-8")
            glyphs = sorted(p.name for p in (GAME / "assets/ui/glyphs").glob("*.svg"))
            manifest = work / "manifest.json"
            manifest.write_text(json.dumps({
                "pack": str(app / "GarbageHero.pck"),
                "target": target,
                "glyphs": glyphs,
                "hud_shell_source": str(GAME / "scripts/hud_shell.gd"),
            }), encoding="utf-8")
            out = run([godot, "--headless", "--path", str(iso), "--script", str(ROOT / "tests/packaged_glyphs.gd"),
                       "--", f"--manifest={manifest}"], cwd=ROOT, timeout=120)
            if f"PACKED_SHELL {target} " not in out:
                raise RuntimeError(f"Packaged hud_shell source check missing for {target}.")
            if f"PACKED_GLYPHS {target} {len(glyphs)} loaded, 0 failures" not in out:
                raise RuntimeError(f"Packaged glyph verification failed for {target}.")
            if f"PACKED_ASSETS {target} maps=15 blend_leaks=0 tests_leaks=0" not in out:
                raise RuntimeError(f"Packaged asset verification failed for {target}.")
        print(f"Packaged {target} game started, created a mage via the title and continued it.", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--target", choices=[*TARGETS, "all"], default=native_target() or "all")
    parser.add_argument("--godot", default=os.environ.get("GODOT_PATH", "godot"))
    parser.add_argument("--output", type=Path, default=ROOT / "dist")
    parser.add_argument("--test", action="store_true", help="run the source regression suite before export")
    parser.add_argument("--smoke", action="store_true", help="run the native package after extracting it")
    args = parser.parse_args()
    if args.smoke and args.target != native_target():
        parser.error("--smoke requires the single native --target")
    godot = shutil.which(args.godot)
    if not godot:
        parser.error("Godot was not found. Set GODOT_PATH or pass --godot.")
    godot = str(Path(godot).resolve())
    if run([godot, "--version"]) != ENGINE:
        parser.error(f"Expected Godot {ENGINE}")
    release = version()
    if os.environ.get("GITHUB_REF_TYPE") == "tag" and os.environ.get("GITHUB_REF_NAME") != "v" + release:
        parser.error("Release tag must match game/project.godot config/version")
    dist = args.output.resolve()
    dist.mkdir(parents=True, exist_ok=True)
    run([godot, "--headless", "--path", GAME, "--import"])
    if args.test:
        for test in QA:
            run([godot, "--headless", "--fixed-fps", "60", "--path", GAME, "--script", ROOT / test])
        test_benchmark_cancel(godot)
    for target in TARGETS if args.target == "all" else [args.target]:
        artifact = package(target, godot, dist, release)
        if args.smoke:
            smoke(artifact, target, release, godot)


if __name__ == "__main__":
    main()
