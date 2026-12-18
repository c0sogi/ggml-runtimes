# Third-party notices

The release archives contain software built from these projects. Each archive also carries the upstream license files (`LICENSE-<runtime>.txt`, `LICENSE-ggml.txt`).

- **qwentts.cpp** — https://github.com/ServeurpersoCom/qwentts.cpp — MIT License (the `qwentts-*` archives).
- **qwenasr.cpp** — https://github.com/ServeurpersoCom/qwenasr.cpp — MIT License (the `qwenasr-*` archives, including its `convert.py`).
- **ggml** (the ServeurpersoCom fork bundled as a submodule of both) — https://github.com/ServeurpersoCom/ggml — MIT License.
- **cpp-httplib**, **yyjson** and other code vendored by the runtimes under `vendor/` — see the license headers in each source tree.
- **NVIDIA CUDA runtime libraries** (only in the `-cuda12` archives: `cudart`, `cublas`, `cublasLt`) — redistributed under the NVIDIA CUDA Toolkit End User License Agreement, Attachment A (redistributable software). https://docs.nvidia.com/cuda/eula/

The Vulkan SDK is used only at build time and is not redistributed. Model weights are not included; they are downloaded separately under their own licenses (Qwen3-TTS, Qwen3-ASR: Apache-2.0).
