#!/usr/bin/env bash
set -euo pipefail

echo "[+] OS info:"
uname -a || true
lsb_release -a 2>/dev/null || true

echo "[+] NVIDIA / CUDA visibility (if present):"
if command -v nvidia-smi >/dev/null 2>&1; then
  nvidia-smi || true
else
  echo "nvidia-smi not found (GPU may be unavailable in this environment)."
fi

echo "[+] Java version:"
java -version || true

echo "[+] Python version and venv:"
python3 --version || true
if [[ -n "${VIRTUAL_ENV:-}" ]]; then
  echo "[=] Active venv: $VIRTUAL_ENV"
  python -c "import sys; print('Python:', sys.version)"
  pip freeze | sed -n '1,50p'
elif [[ -d .venv ]]; then
  # shellcheck disable=SC1091
  source .venv/bin/activate
  echo "[=] Using project venv: .venv"
  python -c "import sys; print('Python:', sys.version)"
  pip freeze | sed -n '1,50p'
else
  echo "No active venv and .venv not found"
fi

echo "[+] Spark availability:"
SPARK_BIN="${SPARK:-$HOME/spark/bin/spark-submit}"
if [[ -x "$SPARK_BIN" ]]; then
  "$SPARK_BIN" --version | head -n 1 || true
else
  echo "spark-submit not found at $SPARK_BIN"
fi

echo "[+] RAPIDS JARs in ./jars:"
ls -1 jars 2>/dev/null || echo "No jars directory or empty"

echo "[+] Delta package will be pulled via --packages (see run_*.sh)"

echo "[+] Done."


