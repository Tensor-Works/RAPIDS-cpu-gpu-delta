import argparse, time, os, json
from pyspark.sql import SparkSession, functions as F

p = argparse.ArgumentParser()
p.add_argument("--input", required=True, help="Path with input parquet files")
p.add_argument("--output", required=True, help="Delta output path")
args = p.parse_args()

spark = (
    SparkSession.builder
    .appName("gpu-delta-benchmark")
    .config("spark.sql.parquet.compression.codec", "snappy")
    .getOrCreate()
)

# Simple timer + stats
t0 = time.time()

# Read all parquet under input dir (place nyc taxi parquet in data/)
df = spark.read.parquet(args.input)

# Minimal realistic transforms
df = (
    df
    .filter("fare_amount > 0 AND trip_distance > 0")
    .withColumn("pickup_ts", F.to_timestamp("tpep_pickup_datetime"))
    .withColumn("ym", F.date_format(F.col("pickup_ts"), "yyyy-MM"))
    .groupBy("ym", "PULocationID")
    .agg(
        F.count("*").alias("trips"),
        F.sum("trip_distance").alias("miles"),
        F.avg("fare_amount").alias("avg_fare")
    )
)

# Write to Delta
(df.write
    .format("delta")
    .mode("overwrite")
    .save(args.output))

# Optional: do a quick VACUUM (not required on Databricks). Enable via VACUUM=1
if os.environ.get("VACUUM", "0") == "1":
    try:
        # Allow zero-hour retention when explicitly requested
        spark.conf.set("spark.databricks.delta.retentionDurationCheck.enabled", "false")
        spark.sql(f"VACUUM delta.`{args.output}` RETAIN 0 HOURS")
    except Exception:
        pass

elapsed = round(time.time() - t0, 2)
rows = df.count()

print(json.dumps({"rows": int(rows), "elapsed_sec": float(elapsed)}))