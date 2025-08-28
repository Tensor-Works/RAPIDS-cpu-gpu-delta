#!/usr/bin/env bash
set -euo pipefail

SPARK_BIN="${SPARK:-$HOME/spark/bin/spark-submit}"
DELTA_PKG="${DELTA_PKG:-io.delta:delta-spark_2.12:3.2.0}"

# Find JARs in ./jars (edit patterns if needed)
JARS_GLOB=$(ls jars/rapids-4-spark_2.12*-cuda12*.jar jars/cudf*-cuda12*.jar 2>/dev/null | tr '\n' ',')
if [[ -z "${JARS_GLOB}" ]]; then
  echo "ERROR: RAPIDS JARs not found in ./jars. Place rapids-4-spark and cudf CUDA12 JARs there."
  exit 1
fi

"$SPARK_BIN" \
  --packages "$DELTA_PKG" \
  --jars "${JARS_GLOB%,}" \
  --conf spark.driver.memory=8g \
  --conf spark.executor.memory=16g \
  --properties-file conf/spark-gpu.conf \
  src/pyspark_job.py --input data/ --output data_out/gpu/