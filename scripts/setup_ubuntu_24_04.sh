#!/usr/bin/env bash
set -euo pipefail

# Ubuntu 24.04 setup for local benchmarking in WSL2
# - Installs Java 17, Python 3.10+, build tools, curl, wget, unzip
# - Installs Apache Spark 3.5.x (Hadoop 3) to ~/spark if not present
# - Uses existing Python venv if active, otherwise creates .venv and installs requirements

SPARK_VERSION=${SPARK_VERSION:-3.5.1}
HADOOP_PROFILE=${HADOOP_PROFILE:-hadoop3}
SPARK_TGZ="spark-${SPARK_VERSION}-bin-${HADOOP_PROFILE}.tgz"
SPARK_URL="https://archive.apache.org/dist/spark/spark-${SPARK_VERSION}/${SPARK_TGZ}"
INSTALL_DIR="$HOME"

echo "[+] Updating apt and installing system dependencies..."
sudo apt-get update -y
sudo apt-get install -y \
  openjdk-17-jdk \
  python3 \
  python3-venv \
  python3-pip \
  build-essential \
  wget curl unzip \
  ca-certificates

java -version || true
python3 --version || true

echo "[+] Ensuring Spark installed under ~/spark ..."
if [[ ! -d "$HOME/spark" ]]; then
  pushd "$INSTALL_DIR" >/dev/null
  if [[ ! -f "$SPARK_TGZ" ]]; then
    echo "[+] Downloading $SPARK_TGZ ..."
    wget -q "$SPARK_URL"
  fi
  tar -xzf "$SPARK_TGZ"
  rm -f "$SPARK_TGZ"
  mv "spark-${SPARK_VERSION}-bin-${HADOOP_PROFILE}" "$HOME/spark"
  popd >/dev/null
else
  echo "[=] Spark already present at $HOME/spark"
fi

# Python environment handling
if [[ -n "${VIRTUAL_ENV:-}" ]]; then
  echo "[=] Using existing active venv: $VIRTUAL_ENV"
  PYBIN=python
else
  echo "[+] Creating Python virtual environment (.venv) and installing requirements..."
  python3 -m venv .venv
  # shellcheck disable=SC1091
  source .venv/bin/activate
  PYBIN=python
fi

$PYBIN -m pip install --upgrade pip
if [[ -f requirements.txt ]]; then
  pip install -r requirements.txt
else
  echo "[!] requirements.txt not found; skipping"
fi

echo "[+] Done. Next steps:"
echo "   - Place RAPIDS jars in ./jars (CUDA12 builds)"
echo "   - Put Parquet data under ./data"
echo "   - Run: make cpu && make gpu && make chart && make report"


