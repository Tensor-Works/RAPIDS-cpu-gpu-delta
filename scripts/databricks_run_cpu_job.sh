#!/usr/bin/env bash
set -euo pipefail

JOB_NAME="CPU Baseline Benchmark"
JOB_ID=$(databricks jobs list --output json | python - <<'PY'
import sys, json
d=json.load(sys.stdin)
print([j['job_id'] for j in d if j['settings']['name']=="CPU Baseline Benchmark"][0])
PY
)
databricks jobs run-now --job-id "${JOB_ID}"