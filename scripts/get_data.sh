#!/usr/bin/env bash
set -euo pipefail

# Placeholder: download or prepare parquet inputs under ./data/
# You can populate with NYC Taxi parquet partitions or your own data.
# Example (needs internet): fetch 2019 green taxi parquet from NYC TLC
# mkdir -p data && cd data
# wget -nc https://d37ci6vzurychx.cloudfront.net/trip-data/green_tripdata_2019-01.parquet
# wget -nc https://d37ci6vzurychx.cloudfront.net/trip-data/green_tripdata_2019-02.parquet
# ... (repeat or script months)

echo "Place your parquet files under ./data/ before running make cpu/gpu."