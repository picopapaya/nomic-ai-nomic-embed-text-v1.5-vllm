<!-- Dated findings for this image: benchmarks, config sweeps and quality checks. Add entries as they happen. -->

## 2026-12-22 — Vector check and speed vs hermes-embed (CPU)

Setup: vLLM 0.22.1 (nvcr.io/nvidia/vllm:26.06-py3), image defaults, Qwen4 loaded
on the same GPU. hermes-embed: llama.cpp, Q8_0, 4 threads. SGLang was not
benchmarked: v0.5.20 has no NomicBert class and its fallback has no mean pooling.

Cosine similarity to Hugging Face transformers (FP32, mean pooling):

- vLLM FP16: 1.00000 on 6 texts, 13 to 1506 tokens.
- hermes-embed Q8: 0.9985 to 0.9990 on 5 texts. The 1506-token text failed
  with a 500 (physical batch size 512).

Speed, ~206 tokens per text, client inside the vLLM container, second pass:

| Server | Concurrency | Texts per request | Texts/s | p50 latency |
|---|---|---|---|---|
| vLLM, no orjson | 1 | 1 | 129 | 8 ms |
| vLLM, no orjson | 32 | 1 | 640 | 48 ms |
| vLLM, no orjson | 8 | 64 | 832 | 567 ms |
| vLLM, orjson | 1 | 1 | 135 | 7 ms |
| vLLM, orjson | 8 | 1 | 515 | 15 ms |
| vLLM, orjson | 32 | 1 | 743 | 41 ms |
| vLLM, orjson | 8 | 64 | 862 | 551 ms |
| hermes-embed | 1 | 1 | 6.3 | 159 ms |
| hermes-embed | 4 | 1 | 7.4 | 533 ms |

The CPU rows are one short pass (20 to 30 requests). GPU memory: 2.6 GiB.

Vector length: vLLM returned unscaled vectors with only `pooling_type: MEAN`.
With `use_activation: true` the length is 1.0, the same as hermes-embed, and the
cosine results above did not change. The speed table was measured before this fix.
