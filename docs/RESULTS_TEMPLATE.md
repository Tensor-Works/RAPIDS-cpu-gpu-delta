## Benchmark Results

Date: {{DATE}}

### Summary

- Dataset: {{DATASET}}
- Input size: {{BYTES_INPUT_HUMAN}} ({{BYTES_INPUT}} bytes)
- Local environment: {{ENV_LOCAL}}
- Cloud environment (optional): {{ENV_CLOUD}}

| Variant | Elapsed (sec, median of 3) | Rows | Minutes/TB | Notes |
|---|---:|---:|---:|---|
| CPU Spark | {{CPU_SEC}} | {{CPU_ROWS}} | {{CPU_MIN_TB}} | {{CPU_NOTES}} |
| GPU Spark (RAPIDS) | {{GPU_SEC}} | {{GPU_ROWS}} | {{GPU_MIN_TB}} | {{GPU_NOTES}} |

**Speedup (CPU/GPU)**: {{SPEEDUP_X}}×

![CPU vs GPU (lower is better)]({{CHART_PATH}})

---

### Methodology
- Warm-up once (ignored), 3 timed runs per variant; report median.
- Identical PySpark transforms; only Spark configs differ.
- Delta outputs stored separately per variant.

Run details (local):
- CPU run times (sec): {{CPU_RUN_SECS}}
- GPU run times (sec): {{GPU_RUN_SECS}}

### Versions
- Spark: {{VER_SPARK}}
- CUDA: {{VER_CUDA}}
- RAPIDS Accelerator: {{VER_RAPIDS}}

### Logs & Artifacts
- CPU log: `{{CPU_LOG_PATH}}`
- GPU log: `{{GPU_LOG_PATH}}`
- Chart: `{{CHART_PATH}}`
- Explain plans (optional):
  - CPU plan: `{{CPU_EXPLAIN_PATH}}`
  - GPU plan: `{{GPU_EXPLAIN_PATH}}`

### RAPIDS Operator Mapping
Set `spark.rapids.sql.explain=ALL` and capture the explain output to understand which operators ran on GPU vs CPU.

### Spark UI Screenshots (optional)
- CPU Jobs/Stages: add links or embed images here
- GPU Jobs/Stages: add links or embed images here

### Cost Translation (Databricks)
Record runtimes, cluster sizes, and DBU rates to compute $/job and $/TB. Include a side-by-side table if available.


