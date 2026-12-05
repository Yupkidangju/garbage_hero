"""Measure the shipped rank-3 scenario. Diagnostics reuse the audit-3 clocks."""
import argparse
import csv
import gzip
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import tempfile
import time
import zipfile

HERE = Path(__file__).resolve().parent
CLOCKS = HERE.parents[1] / "evidence_3_fix" / "perf"
spec = importlib.util.spec_from_file_location("audit_frame_clock", CLOCKS / "capture.py")
clock = importlib.util.module_from_spec(spec)
spec.loader.exec_module(clock)


def dump(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")


def run(archive, sha, label, variant, warmup, seconds):
    out = HERE / label
    out.mkdir(exist_ok=False)
    if clock.checksum(archive) != sha:
        raise ValueError("Unexpected ZIP SHA-256")
    # Independent APPDATA and a clean package location for each process, matching audit 4.
    with tempfile.TemporaryDirectory(prefix="gh-audit4-frame-") as tmp:
        base = Path(tmp)
        profile = base/"profile"
        app = base/"package"
        profile.mkdir()
        app.mkdir()
        with zipfile.ZipFile(archive) as zip_file:
            for member in zip_file.infolist():
                if not (app/member.filename).resolve().is_relative_to(app):
                    raise ValueError("Invalid archive path")
            zip_file.extractall(app)
            exe, = app.glob("*/GarbageHero.exe")
            pck = exe.with_suffix(".pck")
            for entry in (exe, pck):
                with zip_file.open(entry.relative_to(app).as_posix()) as stream:
                    if hashlib.file_digest(stream, "sha256").hexdigest() != clock.checksum(entry):
                        raise ValueError("Package extraction differs")
        cmd = [str(exe), "--position","-2400,0","--resolution","1920x1080",
               "--rendering-method","forward_plus","--disable-vsync","--log-file",str(out/"engine.log")]
        trace = variant in ("cpu","gpu")
        if variant == "gpu":
            cmd.append("--gpu-profile")
        cmd.extend(["--","--benchmark",f"--benchmark-warmup={warmup}",f"--benchmark-seconds={seconds}",
                    f"--benchmark-output={(out/'result.json').as_posix()}"])
        if trace:
            (exe.parent/"override.cfg").write_text('[autoload]\nFrameTrace="*'+(CLOCKS/"trace.gd").as_posix()+'"\n',encoding="utf-8")
            cmd.append(f"--trace={(out/'frames.csv').as_posix()}")
        if variant == "cpu":
            cmd.extend(["--trace-sites","--frame-clock-only"])
        env = {**os.environ, "APPDATA":str(profile),"GARBAGEHERO_SETTINGS_PATH":str(profile/"interface.cfg"),
               "GARBAGEHERO_SAVE_DIR":str(profile/"save")}
        power = subprocess.check_output(["powercfg","/getactivescheme"])
        scheme = re.search(rb"[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}", power)
        meta = {"variant":variant,"zip":archive.name,"zip_sha256":sha,"exe_sha256":clock.checksum(exe),
                "pck_sha256":clock.checksum(pck),"argv":cmd[1:],"windows":platform.platform(),
                "power_scheme_guid":scheme.group().decode("ascii") if scheme else None,
                "started_unix":time.time()}
        if trace:
            meta["probes_sha256"] = {f:clock.checksum(CLOCKS/f) for f in
                                     (["trace.gd","enemy_probe.gd","world_probe.gd"] if variant=="cpu" else ["trace.gd"])}
        dump(out/"run.json",meta)
        executed = subprocess.run(cmd, cwd=exe.parent, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                  timeout=110+warmup+seconds)
        meta["exit_code"] = executed.returncode
        meta["wall_s"] = round(time.time()-meta["started_unix"],3)
        dump(out/"run.json",meta)
        stdout = executed.stdout.decode("utf-8","replace")
        if not (out/"engine.log").is_file() or (out/"engine.log").stat().st_size < 100:
            (out/"engine.log").write_text(stdout,encoding="utf-8")
        if executed.returncode or "SCRIPT ERROR" in stdout or "ERROR:" in stdout:
            raise RuntimeError(stdout[-1800:])
        result = json.loads((out/"result.json").read_text(encoding="utf-8"))
        expected = dict(difficulty_rank=3, renderer="forward_plus", size="(1920, 1080)", min_actors=41,
                        max_actors=41, warmup_s=warmup, sample_s=seconds, assets_valid=True,
                        debug_build=False,editor_binary=False)
        if (any(result.get(k)!=v for k,v in expected.items()) or "780M" not in result["gpu"]
                or not result["action_signals"].get("hit") or not result["action_signals"].get("hurt")):
            raise ValueError(f"Wrong workload: {result}")
        if variant=="official" and not all(result["action_signals"].get(k) for k in ("hook","spin","slam")):
            raise ValueError(f"Missing signature skills: {result}")
        if trace:
            csv_path = out/"frames.csv"
            summary = clock.summarize(csv_path)
            with csv_path.open(encoding="utf-8") as source:
                rows = [{k:float(v) for k,v in row.items()} for row in csv.DictReader(source)]
            cut = summary["all"]["interval_ms"]["p95"]
            slow = [r for r in rows if r["interval_ms"]>=cut]
            summary["slow_tick_counts"] = {str(int(n)):sum(r["physics_ticks"]==n for r in slow)
                                           for n in sorted(set(r["physics_ticks"] for r in slow))}
            if variant=="cpu" and not all(r["actor_calls"]==41*r["physics_ticks"] for r in rows):
                raise ValueError("Incomplete enemy timing coverage")
            dump(out/"summary.json",summary)
            with gzip.open(out/"frames.csv.gz","wb") as compressed:
                compressed.write(csv_path.read_bytes())
            csv_path.unlink()
        print(label, result, flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("archive", type=Path)
    parser.add_argument("sha256")
    parser.add_argument("mode",choices=["suite","official"])
    args = parser.parse_args()
    variants = ("plain","cpu","gpu") if args.mode=="suite" else ("official",)
    for variant in variants:
        run(args.archive.resolve(strict=True),args.sha256,variant,variant,
            30 if variant=="official" else 8,120 if variant=="official" else 24)
