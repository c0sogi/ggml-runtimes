# ggml-runtimes

GGML 계열 추론 런타임을 Windows·Linux·macOS용으로 미리 빌드해 GitHub Release로 올리는 저장소입니다. 코드는 들어 있지 않고, 빌드 워크플로와 빌드할 업스트림 커밋(`versions.json`)만 있습니다. 개인 Claude Code·Codex 플러그인의 설치 스크립트가 여기 올라간 파일을 내려받습니다.

| 런타임 | 업스트림 | 쓰는 곳 |
| --- | --- | --- |
| qwentts.cpp | [ServeurpersoCom/qwentts.cpp](https://github.com/ServeurpersoCom/qwentts.cpp) (MIT) | 보이스 클론 TTS (Qwen3-TTS) |

## 릴리스 파일

| 파일 | 내용 |
| --- | --- |
| `qwentts-<commit>-windows-x64.zip` | CPU(x86 변형 전부, 실행할 때 CPU에 맞는 것을 고름) + Vulkan |
| `qwentts-<commit>-windows-x64-cuda12.zip` | 위 + CUDA 12.8 백엔드와 CUDA 런타임 DLL (NVIDIA GPU) |
| `qwentts-<commit>-linux-x64.tar.gz` | CPU + Vulkan, Ubuntu 22.04(glibc 2.35)에서 빌드 |
| `qwentts-<commit>-linux-x64-cuda12.tar.gz` | 위 + CUDA 12.8 백엔드와 CUDA 런타임 라이브러리 |
| `qwentts-<commit>-macos-arm64.tar.gz` | Apple Silicon Metal, macOS 13.3 이상 |
| `SHA256SUMS.txt` | 위 파일들의 SHA-256 |

백엔드는 실행할 때 고릅니다 (`--device CUDA0`, `Vulkan0`, `MTL0`, `CPU`, 지정하지 않으면 쓸 수 있는 것 중 가장 빠른 것). CUDA 패키지는 CUDA 12.8 이상을 지원하는 NVIDIA 드라이버가 필요하고, Vulkan은 GPU 드라이버의 Vulkan 런타임을 씁니다.

## 빌드

일반 커밋에서는 돌지 않습니다.

- 직접 실행: Actions → **Build qwentts.cpp** → Run workflow. `targets`에 `all` 또는 `windows-x64,linux-x64,macos-arm64` 중 일부, `release`를 켜면 `qwentts-<commit>` 릴리스를 만듭니다.
- 태그: `qwentts-*` 태그를 푸시하면 전부 빌드해 그 태그로 릴리스합니다 (같은 커밋을 다시 빌드할 때는 `qwentts-<commit>-r2`처럼).

업스트림을 올릴 때는 `versions.json`의 `commit`을 바꾸고, 새 커밋으로 실제 생성 품질을 확인한 뒤 릴리스합니다.

## 라이선스

이 저장소의 워크플로는 MIT입니다. 릴리스 파일에 든 코드와 라이브러리의 라이선스는 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)를 보세요. 모델 가중치는 들어 있지 않습니다.
