#!/usr/bin/env bash
set -euo pipefail

SPARK_BIN="${SPARK:-$HOME/spark/bin/spark-submit}"
DELTA_PKG="${DELTA_PKG:-io.delta:delta-spark_2.12:3.2.0}"

"$SPARK_BIN" \
  --packages "$DELTA_PKG" \
  --conf spark.driver.memory=8g \
  --conf spark.executor.memory=16g \
  --properties-file conf/spark-cpu.conf \
  src/pyspark_job.py --input data/ --output data_out/cpu/