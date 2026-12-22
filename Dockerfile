ARG VLLM_IMAGE=nvcr.io/nvidia/vllm:26.06-py3
FROM --platform=linux/arm64 ${VLLM_IMAGE}

ENV MODEL_ID="nomic-ai/nomic-embed-text-v1.5" \
    MODEL_REVISION="e9b6763023c676ca8431644204f50c2b100d9aab" \
    SERVED_MODEL_NAME="nomic-embed-text-v1.5" \
    HOST="0.0.0.0" \
    PORT="8000" \
    DTYPE="float16" \
    GPU_MEMORY_UTILIZATION="0.05" \
    MAX_MODEL_LEN="2048" \
    MAX_NUM_SEQS="256" \
    MAX_NUM_BATCHED_TOKENS="32768" \
    EXTRA_ARGS="" \
    HF_HOME="/root/.cache/huggingface"

# Faster JSON output for /v1/embeddings (vLLM warns when it is absent)
RUN pip install --no-cache-dir orjson==3.13.0

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=600s --retries=3 \
    CMD curl -fsS "http://localhost:${PORT}/health" || exit 1

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
