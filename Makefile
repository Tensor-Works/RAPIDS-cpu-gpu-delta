SHELL := /bin/bash
SPARK ?= ~/spark/bin/spark-submit

RESULTS_DIR := results
CPU_OUT := data_out/cpu
GPU_OUT := data_out/gpu

CPU_LOG := $(RESULTS_DIR)/cpu.txt
GPU_LOG := $(RESULTS_DIR)/gpu.txt

.PHONY: setup verify cpu gpu chart tf-init tf-apply dbx-gpu dbx-cpu report

cpu:
	@mkdir -p $(RESULTS_DIR)
	@bash run_cpu.sh | tee $(CPU_LOG)

gpu:
	@mkdir -p $(RESULTS_DIR)
	@bash run_gpu.sh | tee $(GPU_LOG)

chart:
	@python3 scripts/plot.py $(CPU_LOG) $(GPU_LOG)

report:
	@mkdir -p docs
	@python3 scripts/render_results.py --cpu $(CPU_LOG) --gpu $(GPU_LOG) --chart results/benchmark_chart.png --out docs/RESULTS.md

setup:
	@bash scripts/setup_ubuntu_24_04.sh

verify:
	@bash scripts/verify_env.sh

tf-init:
	@(cd infra && terraform init)

tf-apply:
	@(cd infra && terraform apply -auto-approve)

dbx-gpu:
	@bash scripts/databricks_run_job.sh

dbx-cpu:
	@bash scripts/databricks_run_cpu_job.sh
