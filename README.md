# GPU-Accelerated Delta Benchmark (RAPIDS on Spark)

This repo provides a minimal, reproducible benchmark that compares a **CPU Spark** baseline vs **GPU-accelerated Spark** (via RAPIDS Accelerator) on the **same ETL/feature pipeline**, writing **Delta/Parquet** outputs.

- **Local**: WSL2 + NVIDIA RTX (3090) + Apache Spark + RAPIDS plugin
- **Databricks**: Tiny GPU cluster with RAPIDS Accelerator
- **Outputs**: Wall-clock timing, Spark UI screenshots, Delta tables, and a perf chart

> ⚠️ Version notes: You must use **matching** versions of CUDA / Spark / RAPIDS.
> - Spark: 3.5.x suggested
> - CUDA: 12.x on your machine
> - RAPIDS Accelerator JARs: use the **CUDA 12** build that matches Spark
> 
> Download JARs to `jars/` and update the `JARS_GLOB` in `run_gpu.sh` if needed.

## Quick start (Local, WSL2 on Ubuntu 24.04)

1. Create and activate a Python virtual environment (recommended)
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   # or activate your existing venv; the setup script will respect $VIRTUAL_ENV
   ```

2. Install prerequisites automatically (Ubuntu 24.04)
   ```bash
   make setup
   make verify
   ```
   What `setup` does:
   - Installs Java 17, Python 3, build tools, curl/wget
   - Downloads Apache Spark 3.5.x (Hadoop 3) to `~/spark` (if missing)
   - Installs Python dependencies into the currently active venv (or creates `.venv` if none is active)
   - Note: ensure Windows NVIDIA driver is installed; `nvidia-smi` works in WSL2

3. (Optional) Fetch sample data (NYC taxi parquet) to `data/`:
   ```bash
   bash scripts/get_data.sh
   ```

4. Run CPU baseline and GPU run:
   ```bash
   make cpu
   make gpu
   ```

5. Produce a quick chart:
   ```bash
   make chart
   ```

6. Generate report (Markdown) and compare results:
   ```bash
   make report
   ```
   See `docs/RESULTS.md`. Attach Spark UI screenshots as needed.

### System and Python dependencies
- OS: Ubuntu 24.04 (WSL2 recommended)
- System packages: Java 17 (OpenJDK), Python 3.10+, build-essential, curl, wget, unzip
- Spark: 3.5.x (Hadoop 3) installed under `~/spark`
- Python packages: see `requirements.txt` (matplotlib, requests, pyyaml, jinja2)
- RAPIDS JARs (CUDA 12): place in `jars/`:
  - `rapids-4-spark_2.12-<VER>-cuda12.jar`
  - `cudf-<VER>-cuda12.jar`

## Databricks (GPU)

Provision with Terraform and run the same job on a tiny GPU cluster.

1. Set env for Terraform & Databricks:
   ```bash
   export DATABRICKS_HOST="https://<your-workspace-url>"
   export DATABRICKS_TOKEN="<pat>"
   ```

2. Apply infra and trigger the job:
   ```bash
   make tf-init
   make tf-apply
   make dbx-gpu
   ```

> See `infra/databricks.tf` and `infra/variables.tf` for cluster settings. Adjust node types / spark_version for your cloud and workspace.

## Benchmark method (recommended)
- Warm-up 1 run (ignore timing)
- 3 timed runs (median)
- Record **rows/bytes processed**, **elapsed_sec**, and **explain** for RAPIDS
- For Databricks: capture **Spark UI** jobs/stages screens
- Translate to **minutes/TB** and (optionally) **$ per TB** using your EC2 + DBU rates

### Automatic metrics capture
Local and Databricks runs emit a final JSON line with:
- `rows`, `bytes_input`, `run_secs` (list of 3), `elapsed_sec` (median), `minutes_per_TB`, and `variant`.
- Local explain plans are written to `results/explain_{cpu|gpu}.txt`.
- Databricks explain plans are written to `/dbfs/FileStore/rapids_bench/explain_{cpu|gpu}.txt`.

For Spark UI screenshots on Databricks:
- Open the job run in the Jobs UI → View Spark UI → capture Jobs and Stages tabs for both CPU and GPU runs.

## Repo Structure
```
gpu-delta-benchmark/
  src/                 # pyspark job(s)
  conf/                # spark configs (cpu/gpu)
  scripts/             # data fetch, charts, helpers
  infra/               # terraform for databricks
  jars/                # put RAPIDS JARs here
  results/             # timings, charts
  data/, data_out/     # local inputs/outputs
```

## Talking points (for posts/whitepaper)
- **Same code, different configs.** CPU vs GPU differs only by Spark conf / plugin.
- **Delta stays Delta.** Same storage/governance story for Databricks.
- **Cost-angle.** Faster wall-clock = fewer DBU hours and smaller clusters.
- **NVIDIA tie-in.** The GPU-accelerated prep feeds faster training/serving on DGX Cloud.

### Databricks CPU baseline
After `make tf-apply`, you can trigger a CPU baseline run too:
```bash
make dbx-cpu
```
This uses a small CPU-only cluster (`rapids-cpu-baseline`) with no RAPIDS plugin for an apples-to-apples comparison in the same workspace.
