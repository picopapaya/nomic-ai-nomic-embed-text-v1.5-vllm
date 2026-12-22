#!/usr/bin/env bash
set -euo pipefail

: "${MODEL_ID:?MODEL_ID is not set}"
: "${MODEL_REVISION:?MODEL_REVISION is not set}"

echo "==> nomic-embed-text-v1.5 + vLLM on NVIDIA GB10"
echo "    model=${MODEL_ID}@${MODEL_REVISION}  served-as=${SERVED_MODEL_NAME}"
echo "    port=${PORT}  dtype=${DTYPE}  gpu-mem-util=${GPU_MEMORY_UTILIZATION}"
echo "    max-model-len=${MAX_MODEL_LEN}  max-seqs=${MAX_NUM_SEQS}  max-batched-tokens=${MAX_NUM_BATCHED_TOKENS}"

# An empty HF_TOKEN is not the same as no token, so drop it.
[[ -n "${HF_TOKEN:-}" ]] || unset HF_TOKEN

# MEAN pooling is what the model was trained with (1_Pooling/config.json).
# use_activation scales each vector to length 1; vLLM turns it off for this model by default.
# shellcheck disable=SC2086
exec vllm serve "${MODEL_ID}" \
  --revision "${MODEL_REVISION}" \
  --tokenizer-revision "${MODEL_REVISION}" \
  --served-model-name "${SERVED_MODEL_NAME}" \
  --host "${HOST}" \
  --port "${PORT}" \
  --runner pooling \
  --convert embed \
  --pooler-config '{"pooling_type": "MEAN", "use_activation": true}' \
  --dtype "${DTYPE}" \
  --gpu-memory-utilization "${GPU_MEMORY_UTILIZATION}" \
  --max-model-len "${MAX_MODEL_LEN}" \
  --max-num-seqs "${MAX_NUM_SEQS}" \
  --max-num-batched-tokens "${MAX_NUM_BATCHED_TOKENS}" \
  --disable-access-log-for-endpoints "/health" \
  ${EXTRA_ARGS}
