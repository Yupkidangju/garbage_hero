"""Capture the packaged game's actual benchmark. Run from a local interactive Windows desktop."""
import argparse
import csv
import gzip
import hashlib
import json
import math
from pathlib import Path
import platform
import shutil
import subprocess
import tempfile
import time


def checksum(path):
    with path.open("rb") as src:
        return hashlib.file_digest(src, "sha256").hexdigest()


def percentiles(values):
    if not values:
        return {}
    values = sorted(values)
    return {name: round(values[math.ceil(len(values) * fraction) - 1], 3)
            for name, fraction in [("p50", .50), ("p95", .95), ("p99", .99)]}


def summarize(trace):
    with trace.open(encoding="utf-8") as f:
        rows = [{k:float(v) for k,v in row.items()} for row in csv.DictReader(f)]
    if not rows:
        raise RuntimeError("No measured frames")
    tail_cut = percentiles([r["interval_ms"] for r in rows])["p95"]
    def metrics(section):
        return {"n":len(section), **{k:percentiles([r[k] for r in section]) for k in rows[0] if k!="elapsed_s"}}
    summary = {"all":metrics(rows), "tail":metrics([r for r in rows if r["interval_ms"] >= tail_cut]),
               "by_physics_tick_count":{str(t):metrics([r for r in rows if r["physics_ticks"]==t])
                                        for t in sorted(set(r["physics_ticks"] for r in rows))}}
    return summary


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("exe", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--warmup", type=int, default=30)
    parser.add_argument("--seconds", type=int, default=120)
    parser.add_argument("--trace", action="store_true")
    parser.add_argument("--gpu-profile", action="store_true")
    parser.add_argument("--sites", action="store_true")
    parser.add_argument("--shader-ab", type=Path)
    parser.add_argument("--headless", action="store_true")
    args = parser.parse_args()
    exe = args.exe.resolve(strict=True)
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=False)
    cmd = [str(exe), "--resolution","1920x1080","--disable-vsync","--log-file",str(out/"engine.log")]
    if args.headless:
        cmd.append("--headless")
    if args.gpu_profile:
        cmd.append("--gpu-profile")
    cmd.extend(["--","--benchmark",f"--benchmark-warmup={args.warmup}",f"--benchmark-seconds={args.seconds}",
                f"--benchmark-output={out/'result.json'}"])
    if args.trace:
        cmd.append(f"--trace={out/'frames.csv'}")
    if args.sites:
        cmd.extend(["--trace-sites","--frame-clock-only"])
    if args.shader_ab:
        cmd.append("--shader-candidate="+str(args.shader_ab.resolve(strict=True)))
    meta = {"exe_sha256":checksum(exe),"pck_sha256":checksum(exe.with_suffix(".pck")),
            "windows":platform.platform(), "arguments":cmd[1:],
            "power":subprocess.check_output(["powercfg","/getactivescheme"]).decode("mbcs","replace").strip(),
            "started_unix":time.time()}
    with tempfile.TemporaryDirectory(prefix="garbagehero-frame-profile-") as copy_dir, (out/"stdout.log").open("wb") as log:
        if args.trace or args.shader_ab:
            app = Path(copy_dir)
            shutil.copyfile(exe, app/exe.name)
            shutil.copyfile(exe.with_suffix(".pck"), app/exe.with_suffix(".pck").name)
            probe = Path(__file__).with_name("shader_ab.gd" if args.shader_ab else "trace.gd").resolve()
            (app/"override.cfg").write_text('[autoload]\nFrameTrace="*' + probe.as_posix() + '"\n',encoding="utf-8")
            cmd[0] = str(app/exe.name)
        process = subprocess.run(cmd, cwd=Path(cmd[0]).parent, stdout=log, stderr=subprocess.STDOUT,
                                 timeout=args.warmup+args.seconds+100)
    meta["exit_code"] = process.returncode
    meta["wall_s"] = round(time.time()-meta["started_unix"],3)
    (out/"run.json").write_text(json.dumps(meta,ensure_ascii=False,indent=2),encoding="utf-8")
    if process.returncode or not (out/"result.json").is_file():
        raise RuntimeError((out/"stdout.log").read_text("utf-8",errors="replace")[-1500:])
    result = json.loads((out/"result.json").read_text(encoding="utf-8"))
    print(result, flush=True)
    if args.trace:
        trace = out/"frames.csv"
        summary = summarize(trace)
        (out/"summary.json").write_text(json.dumps(summary,indent=2),encoding="utf-8")
        with gzip.open(out/"frames.csv.gz","wb") as dst:
            dst.write(trace.read_bytes())
        trace.unlink()
        print(summary["all"], flush=True)


if __name__ == "__main__":
    main()
