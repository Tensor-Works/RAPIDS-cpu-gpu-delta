import sys, json, re
import matplotlib.pyplot as plt

def parse_elapsed(path):
    # Expect last line to contain a JSON dict with elapsed_sec
    elapsed = None
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line.startswith("{") and line.endswith("}"):
                try:
                    d = json.loads(line)
                    if "elapsed_sec" in d:
                        elapsed = float(d["elapsed_sec"])
                except:
                    pass
    return elapsed

cpu_path, gpu_path = sys.argv[1], sys.argv[2]
cpu_sec = parse_elapsed(cpu_path)
gpu_sec = parse_elapsed(gpu_path)

labels = ["CPU Spark", "GPU Spark (RAPIDS)"]
values = [cpu_sec or 0, gpu_sec or 0]

plt.figure()
plt.bar(labels, values)
plt.ylabel("Elapsed (sec)")
plt.title("CPU vs GPU Spark (lower is better)")
plt.tight_layout()
out = "results/benchmark_chart.png"
plt.savefig(out, dpi=150)
print(f"Saved {out}")