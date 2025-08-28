#!/usr/bin/env bash
set -euo pipefail

# Requires: databricks CLI configured (DATABRICKS_HOST/TOKEN env vars)
# Also assumes you applied Terraform and have a job named "RAPIDS GPU Benchmark"

JOB_NAME="RAPIDS GPU Benchmark"
JOB_ID=$(databricks jobs list --output json | python -c "import sys, json; d=json.load(sys.stdin); 
print([j['job_id'] for j in d if j['settings']['name']=='%s'][0])" "$JOB_NAME")

databricks jobs run-now --job-id "${JOB_ID}"