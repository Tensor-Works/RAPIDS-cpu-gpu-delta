#!/usr/bin/env python3
import argparse
import json
import re
import sys
from datetime import datetime
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Render results page from logs and template.")
    parser.add_argument("--cpu", required=True, help="Path to CPU results log (contains JSON line)")
    parser.add_argument("--gpu", required=True, help="Path to GPU results log (contains JSON line)")
    parser.add_argument("--template", default="docs/RESULTS_TEMPLATE.md", help="Path to template file")
    parser.add_argument("--out", default="docs/RESULTS.md", help="Output markdown path")
    parser.add_argument("--chart", default="results/benchmark_chart.png", help="Chart image path")
    parser.add_argument("--dataset", default="NYC Taxi Parquet", help="Dataset description")
    parser.add_argument("--env-local", dest="env_local", default="WSL2 + RTX 30xx + Spark 3.5.x", help="Local env summary")
    parser.add_argument("--env-cloud", dest="env_cloud", default="", help="Cloud env summary, optional")
    parser.add_argument("--ver-spark", dest="ver_spark", default="3.5.x", help="Spark version")
    parser.add_argument("--ver-cuda", dest="ver_cuda", default="12.x", help="CUDA version")
    parser.add_argument("--ver-rapids", dest="ver_rapids", default="25.02.x", help="RAPIDS version")
    parser.add_argument("--cpu-notes", dest="cpu_notes", default="", help="Optional CPU notes")
    parser.add_argument("--gpu-notes", dest="gpu_notes", default="", help="Optional GPU notes")
    return parser.parse_args()


def read_last_json(path: Path) -> dict:
    last_obj = {}
    with path.open("r", encoding="utf-8") as handle:
        for raw in handle:
            line = raw.strip()
            if line.startswith("{") and line.endswith("}"):
                try:
                    last_obj = json.loads(line)
                except Exception:
                    continue
    return last_obj


def safe_float(value, default: float = 0.0) -> float:
    try:
        return float(value)
    except Exception:
        return default


def safe_int(value, default: int = 0) -> int:
    try:
        return int(value)
    except Exception:
        return default


def human_bytes(n: int) -> str:
    units = ["B", "KB", "MB", "GB", "TB", "PB"]
    s = float(n)
    u = 0
    while s >= 1024 and u < len(units) - 1:
        s /= 1024.0
        u += 1
    return f"{s:.2f} {units[u]}"


def compute_speedup(cpu_sec: float, gpu_sec: float) -> float:
    if cpu_sec > 0 and gpu_sec > 0:
        return cpu_sec / gpu_sec
    return 0.0


def render_template(template_text: str, mapping: dict) -> str:
    result = template_text
    for key, value in mapping.items():
        token = "{{" + key + "}}"
        result = result.replace(token, str(value))
    return result


def main() -> None:
    args = parse_args()

    cpu_log = Path(args.cpu)
    gpu_log = Path(args.gpu)
    template_path = Path(args.template)
    out_path = Path(args.out)

    cpu = read_last_json(cpu_log)
    gpu = read_last_json(gpu_log)

    cpu_sec = safe_float(cpu.get("elapsed_sec"))
    gpu_sec = safe_float(gpu.get("elapsed_sec"))
    cpu_rows = safe_int(cpu.get("rows"))
    gpu_rows = safe_int(gpu.get("rows"))
    cpu_min_tb = cpu.get("minutes_per_TB")
    gpu_min_tb = gpu.get("minutes_per_TB")
    cpu_min_tb = f"{cpu_min_tb:.3f}" if cpu_min_tb else ""
    gpu_min_tb = f"{gpu_min_tb:.3f}" if gpu_min_tb else ""
    cpu_run_secs = cpu.get("run_secs") or []
    gpu_run_secs = gpu.get("run_secs") or []

    # Prefer the larger bytes_input to reflect full dataset size if both present
    bytes_input = max(safe_int(cpu.get("bytes_input")), safe_int(gpu.get("bytes_input")))
    bytes_input_human = human_bytes(bytes_input) if bytes_input else ""

    speedup = compute_speedup(cpu_sec, gpu_sec)

    mapping = {
        "DATE": datetime.utcnow().strftime("%Y-%m-%d %H:%M UTC"),
        "DATASET": args.dataset,
        "BYTES_INPUT": bytes_input,
        "BYTES_INPUT_HUMAN": bytes_input_human,
        "ENV_LOCAL": args.env_local,
        "ENV_CLOUD": args.env_cloud,
        "CPU_SEC": f"{cpu_sec:.2f}" if cpu_sec else "",
        "GPU_SEC": f"{gpu_sec:.2f}" if gpu_sec else "",
        "CPU_ROWS": cpu_rows if cpu_rows else "",
        "GPU_ROWS": gpu_rows if gpu_rows else "",
        "CPU_MIN_TB": cpu_min_tb,
        "GPU_MIN_TB": gpu_min_tb,
        "CPU_RUN_SECS": ", ".join(map(str, cpu_run_secs)) if cpu_run_secs else "",
        "GPU_RUN_SECS": ", ".join(map(str, gpu_run_secs)) if gpu_run_secs else "",
        "SPEEDUP_X": f"{speedup:.2f}" if speedup else "",
        "CHART_PATH": args.chart,
        "CPU_LOG_PATH": str(cpu_log),
        "GPU_LOG_PATH": str(gpu_log),
        "CPU_EXPLAIN_PATH": "results/explain_cpu.txt",
        "GPU_EXPLAIN_PATH": "results/explain_gpu.txt",
        "VER_SPARK": args.ver_spark,
        "VER_CUDA": args.ver_cuda,
        "VER_RAPIDS": args.ver_rapids,
        "CPU_NOTES": args.cpu_notes,
        "GPU_NOTES": args.gpu_notes,
    }

    template_text = template_path.read_text(encoding="utf-8")
    rendered = render_template(template_text, mapping)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(rendered, encoding="utf-8")
    print(f"Wrote {out_path}")


if __name__ == "__main__":
    main()


