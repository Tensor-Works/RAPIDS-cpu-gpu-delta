terraform {
  required_providers {
    databricks = {
      source  = "databricks/databricks"
      version = ">= 1.44.0"
    }
  }
}

provider "databricks" {
  host  = var.databricks_host
  token = var.databricks_token
}

resource "databricks_cluster" "gpu_small" {
  cluster_name            = "rapids-gpu-benchmark"
  spark_version           = var.spark_version
  node_type_id            = var.node_type_id
  autotermination_minutes = 20
  num_workers             = var.num_workers

  spark_conf = {
    "spark.plugins"                        = "com.nvidia.spark.SQLPlugin"
    "spark.rapids.sql.enabled"             = "true"
    "spark.executor.resource.gpu.amount"   = "1"
    "spark.task.resource.gpu.amount"       = "0.125"
    "spark.rapids.sql.concurrentGpuTasks"  = "2"
    "spark.sql.adaptive.enabled"           = "true"
  }

  library {
    maven {
      coordinates = "ai.rapids:rapids-4-spark_2.12:25.02.0"   # <-- adjust as needed
    }
  }
  library {
    maven {
      coordinates = "ai.rapids:cudf:25.02.0"                  # <-- adjust as needed
    }
  }
}

resource "databricks_repo" "code" {
  url = var.github_repo_url
}

resource "databricks_job" "gpu_run" {
  name = "RAPIDS GPU Benchmark"
  task {
    task_key = "gpu"
    existing_cluster_id = databricks_cluster.gpu_small.id
    spark_python_task {
      python_file = "${databricks_repo.code.path}/src/pyspark_job.py"
      parameters  = [
        "--input","/mnt/bench_in",
        "--output","/mnt/bench_out/gpu",
        "--warmup","1",
        "--runs","3",
        "--variant","gpu",
        "--explain_out","/dbfs/FileStore/rapids_bench/explain_gpu.txt"
      ]
    }
  }
}


# CPU baseline cluster (no GPUs, standard runtime)
resource "databricks_cluster" "cpu_small" {
  cluster_name            = "rapids-cpu-baseline"
  spark_version           = "14.3.x-scala2.12"     # non-GPU ML runtime (adjust as needed)
  node_type_id            = "m5.xlarge"           # example CPU node type (adjust per cloud)
  autotermination_minutes = 20
  num_workers             = 1

  spark_conf = {
    "spark.sql.adaptive.enabled" = "true"
  }
}

resource "databricks_job" "cpu_run" {
  name = "CPU Baseline Benchmark"
  task {
    task_key = "cpu"
    existing_cluster_id = databricks_cluster.cpu_small.id
    spark_python_task {
      python_file = "${databricks_repo.code.path}/src/pyspark_job.py"
      parameters  = [
        "--input","/mnt/bench_in",
        "--output","/mnt/bench_out/cpu",
        "--warmup","1",
        "--runs","3",
        "--variant","cpu",
        "--explain_out","/dbfs/FileStore/rapids_bench/explain_cpu.txt"
      ]
    }
  }
}