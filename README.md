# nomic-ai-nomic-embed-text-v1.5-vllm

Docker image that runs **Nomic Embed Text v1.5** as an OpenAI-compatible embeddings server, built for the **NVIDIA GB10 (DGX Spark)** and served with [vLLM](https://github.com/vllm-project/vllm).

## What this image is

An embedding model turns text into a list of numbers. Texts with similar meaning get similar numbers, so you can use it for search.

- About 137 million parameters, stored on the GPU in FP16 (16-bit numbers). The weights take about 0.26 GiB.
- Each text becomes 768 numbers, scaled to length 1.
- Accepts up to 2,048 tokens per text. Longer texts get a `400` error, so split them first.
- Text only. It does not chat.

### Why vLLM and not SGLang

This model averages the output of all its tokens to make one vector ("mean pooling").

- vLLM has a native class for this model (`NomicBertModel`) and supports mean pooling.
- SGLang v0.5.20 has no class for it. Its generic fallback uses only the first or last token, which gives wrong vectors for this model.

### Compared with `hermes-embed`

`hermes-embed` serves the same model on the CPU with llama.cpp, from 8-bit (Q8) weights. It rejects texts over 512 tokens. The vectors of the two servers are nearly the same, but not identical.

## Configuration

### Fixed configuration

These define what this image is, not how it's tuned.

| Variable / flag | Value | Why it's fixed |
| --- | --- | --- |
| `MODEL_ID` | [`nomic-ai/nomic-embed-text-v1.5`](https://huggingface.co/nomic-ai/nomic-embed-text-v1.5) | The model the image downloads and runs. |
| `MODEL_REVISION` | `e9b6763023c676ca8431644204f50c2b100d9aab` | Pins the exact weights, so stored vectors stay comparable. |
| `SERVED_MODEL_NAME` | `nomic-embed-text-v1.5` | The model name clients put in API requests. |
| `DTYPE` | `float16` | The number format of the weights on the GPU. |
| `PORT` | `8000` | The port inside `llm-net`. |
| `--pooler-config` | `MEAN`, `use_activation: true` | Mean pooling, as the model was trained, with each vector scaled to length 1. |

### Tunable via `.env`

Set these in a `.env` file next to `docker-compose.yml`, then run `docker compose up -d`. No rebuild is needed.

| Variable | Default | What it does |
| --- | --- | --- |
| `HF_TOKEN` | *(empty)* | Optional Hugging Face token. It avoids download rate limits. |
| `GPU_MEMORY_UTILIZATION` | `0.05` | Share of total GPU memory vLLM may claim. |
| `MAX_MODEL_LEN` | `2048` | Longest text in tokens. The model was trained up to 2,048. |
| `MAX_NUM_SEQS` | `256` | Most texts processed in one step. |
| `MAX_NUM_BATCHED_TOKENS` | `32768` | Most tokens processed in one step. |
| `EXTRA_ARGS` | *(empty)* | Extra flags passed straight to `vllm serve`. |

## Requirements

- NVIDIA GB10 / DGX Spark
- Docker with NVIDIA Container Toolkit
- The `llm-net` Docker network: `docker network create llm-net`
- A Hugging Face token is **optional**. The model is not gated.

## Usage

```bash
docker compose up --build -d
```

The server has no host port. Clients on `llm-net` use `http://nomic-ai-nomic-embed-text-v1.5-vllm:8000/v1`. To test it from the host:

```bash
docker exec nomic-ai-nomic-embed-text-v1.5-vllm curl -s http://localhost:8000/v1/embeddings \
  -H 'Content-Type: application/json' \
  -d '{"model": "nomic-embed-text-v1.5", "input": ["search_query: how do I reset my password?"]}'
```

Start every text with a task prefix. The model needs it, and the server does not add it:

- `search_document: ` for texts you store
- `search_query: ` for questions
- `clustering: ` or `classification: ` for those tasks

## License

The files in this repository are MIT. See [LICENSE](LICENSE). That license does not cover the parts made by others:

- **Model weights:** [Apache 2.0](https://www.apache.org/licenses/LICENSE-2.0), by [Nomic AI](https://huggingface.co/nomic-ai/nomic-embed-text-v1.5). The image does not contain them. The server downloads them from Hugging Face, unchanged, when it first starts.
- **vLLM:** Apache 2.0.
- **Base image** (`nvcr.io/nvidia/vllm`): NVIDIA's own license terms.
