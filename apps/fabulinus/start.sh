#!/usr/bin/env bash

# Models are stored in /config/models (/app/models points here)
mkdir -p /config/models /tmp/huggingface

export TAKEOFF_MODEL_NAME="${TAKEOFF_MODEL_NAME:-google/flan-t5-small}"
export TAKEOFF_DEVICE="${TAKEOFF_DEVICE:-cpu}"
export TAKEOFF_QUANT_TYPE="${TAKEOFF_QUANT_TYPE:-int8}"
export TAKEOFF_MAX_BATCH_SIZE="${TAKEOFF_MAX_BATCH_SIZE:-32}"
export TAKEOFF_DISABLE_BATCHING="${TAKEOFF_DISABLE_BATCHING:-true}"

cd /app || exit 1
exec python3 -m uvicorn app.main:app --host 0.0.0.0 --port 8080
