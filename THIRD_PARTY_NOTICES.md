# Third-party notices

The release archives contain software built from these projects. Each archive also carries the upstream license files (`LICENSE-qwentts.txt`, `LICENSE-ggml.txt`).

- **qwentts.cpp** — https://github.com/ServeurpersoCom/qwentts.cpp — MIT License.
- **ggml** (the ServeurpersoCom fork bundled as a qwentts.cpp submodule) — https://github.com/ServeurpersoCom/ggml — MIT License.
- **cpp-httplib** and other code vendored by qwentts.cpp under `vendor/` — see the license headers in the qwentts.cpp source tree.
- **NVIDIA CUDA runtime libraries** (only in the `-cuda12` archives: `cudart`, `cublas`, `cublasLt`) — redistributed under the NVIDIA CUDA Toolkit End User License Agreement, Attachment A (redistributable software). https://docs.nvidia.com/cuda/eula/

The Vulkan SDK is used only at build time and is not redistributed. Model weights are not included; they are downloaded separately under their own licenses (Qwen3-TTS: Apache-2.0).
