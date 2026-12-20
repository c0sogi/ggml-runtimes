# ggml-runtimes

GGML 계열 추론 런타임을 Windows·Linux·macOS용으로 미리 빌드해 GitHub Release로 올리는 저장소입니다. 코드는 들어 있지 않고, 빌드 워크플로와 빌드할 업스트림 커밋(`versions.json`)만 있습니다. 개인 Claude Code·Codex 플러그인의 설치 스크립트가 여기 올라간 파일을 내려받습니다.

| 런타임 | 업스트림 | 쓰는 곳 |
| --- | --- | --- |
| qwentts.cpp | [ServeurpersoCom/qwentts.cpp](https://github.com/ServeurpersoCom/qwentts.cpp) (MIT) | 보이스 클론 TTS (Qwen3-TTS) |
| qwenasr.cpp | [ServeurpersoCom/qwenasr.cpp](https://github.com/ServeurpersoCom/qwenasr.cpp) (MIT) | 음성 인식 (Qwen3-ASR). 빌드를 멈췄습니다 (아래 참고) |

## 릴리스 파일

런타임마다 `<런타임>-<commit>` 태그로 릴리스하고, 파일 이름도 런타임 이름으로 시작합니다 (`qwentts-…`, `qwenasr-…`).

| 파일 | 내용 |
| --- | --- |
| `<런타임>-<commit>-windows-x64.zip` | CPU(x86 변형 전부, 실행할 때 CPU에 맞는 것을 고름) + Vulkan |
| `<런타임>-<commit>-windows-x64-cuda12.zip` | 위와 같은 파일 + CUDA 12.8 백엔드와 CUDA 런타임 DLL (NVIDIA GPU) |
| `<런타임>-<commit>-linux-x64.tar.gz` | CPU + Vulkan, Ubuntu 22.04(glibc 2.35)에서 빌드 |
| `<런타임>-<commit>-linux-x64-cuda12.tar.gz` | 위와 같은 파일 + CUDA 12.8 백엔드와 CUDA 런타임 라이브러리 |
| `<런타임>-<commit>-macos-arm64.tar.gz` | Apple Silicon Metal, macOS 13.3 이상 |
| `SHA256SUMS.txt` | 위 파일들의 SHA-256 |

패키지에 든 것:
- 업스트림의 프로그램
- C API 공유 라이브러리: `qwen.dll`·`libqwen.so`, `qwenasr.dll`·`libqwenasr.so` 등. ctypes 같은 바인딩이 모델을 프로세스 안에 올려 쓸 때 씁니다.
- ggml 라이브러리
- qwenasr 패키지에는 업스트림 `convert.py`도 들어 있습니다. 공식 Qwen3-ASR 체크포인트를 이 빌드가 읽는 GGUF로 바꾸는 스크립트로, numpy와 gguf 패키지만 씁니다.

백엔드는 실행할 때 고릅니다 (`--device CUDA0`, `Vulkan0`, `MTL0`, `CPU`, 지정하지 않으면 쓸 수 있는 것 중 가장 빠른 것). CUDA 패키지는 CUDA 12.8 이상을 지원하는 NVIDIA 드라이버가 필요하고, Vulkan은 GPU 드라이버의 Vulkan 런타임을 씁니다.

## 빌드

일반 커밋에서는 돌지 않습니다. 런타임마다 워크플로가 있고(`build-qwentts.yml`, `build-qwenasr.yml`), 작업은 공용 `build-runtime.yml` 에 있습니다.

- 직접 실행: Actions → **Build qwentts.cpp** (또는 qwenasr.cpp) → Run workflow. `targets`에 `all` 또는 `windows-x64,linux-x64,macos-arm64` 중 일부, `release`를 켜면 `<런타임>-<commit>` 릴리스를 만듭니다.
- 태그: `qwentts-*`·`qwenasr-*` 태그를 푸시하면 전부 빌드해 그 태그로 릴리스합니다 (같은 커밋을 다시 빌드할 때는 `qwentts-<commit>-r2`처럼).

qwenasr.cpp 빌드는 멈춰 두었습니다. voice-narration이 받아쓰기 검사를 meetdown과 같은 엔진인 CrispASR로 하게 되면서, 새 qwenasr 패키지를 받는 설치 스크립트가 없어졌기 때문입니다.
- 마지막 릴리스 `qwenasr-9f13c16`은 아직 그것을 쓰는 설치본을 위해 남겨 둡니다.
- `versions.json`의 qwenasr 항목도 그대로 둡니다.
- `build-qwenasr.yml`에는 원래 빌드가 주석으로 남아 있습니다. 파일 맨 위에 적힌 대로 주석을 풀면 다시 빌드합니다.
- 그전까지는 `qwenasr-*` 태그를 푸시해도 빌드하지 않고, 직접 실행하면 안내만 출력합니다.

빌드할 때마다 CUDA까지 모든 패키지를 만들고, 릴리스는 다섯 패키지가 모두 성공했을 때만 나갑니다. 그래서 어떤 버전에 CUDA 패키지가 빠지거나 다른 커밋의 패키지가 섞이지 않습니다. `targets`로 일부만 고르면 시험 빌드만 되고, 이때 `release`를 켜면 거부됩니다.

- OS마다 CPU·Vulkan 작업과 CUDA 백엔드 작업이 동시에 돕니다. CUDA 패키지는 CPU·Vulkan 패키지 파일에 CUDA 백엔드와 런타임을 더해 만들어서, 두 패키지의 공통 파일이 똑같습니다. 다른 ggml 커밋에서 나온 백엔드를 섞으려 하면 빌드가 실패합니다.
- 작업마다 컴파일 캐시(ccache)를 쓰고, 런타임끼리 캐시를 함께 씁니다. CUDA 아키텍처는 `versions.json` 의 `cuda_archs` 로 모든 런타임에 같게 정해서, 같은 ggml 커밋이면 다른 런타임의 CUDA 빌드도 캐시로 끝납니다. ccache는 공식 릴리스를 `versions.json`에 적힌 SHA-256으로 확인해 받습니다.
- 걸리는 시간 (무료 4코어 러너): CPU·Vulkan 패키지는 5분 안팎입니다. CUDA 백엔드는 다음과 같습니다.
  - Windows 100분, Linux 77분: 캐시가 없거나 ggml의 공통 헤더(`ggml.h`, `common.cuh`)가 바뀌었을 때
  - 2분쯤: 같은 ggml을 다시 빌드할 때. ggml 변경이 일부 파일에 그치면 그 파일만 다시 컴파일합니다.
- 캐시는 브랜치마다 따로 쌓입니다. 다른 브랜치에서는 main의 캐시만 읽을 수 있습니다. 7일 동안 쓰지 않은 캐시는 GitHub이 지웁니다.
- 아티팩트(실행마다 올라가는 패키지)는 7일만 둡니다. 릴리스에 영구 사본이 남고, 아티팩트는 시험 빌드를 받아 보는 용도입니다. CUDA 패키지는 대부분 NVIDIA cuBLAS(약 750MB)라 700MB 안팎이고, CPU·Vulkan 패키지는 20MB 안팎입니다. 패키지 작업에 CUDA 백엔드를 넘기는 중간 아티팩트는 하루 뒤 지워집니다.

업스트림을 올릴 때는 `versions.json`의 `commit`을 바꾸고, 새 커밋으로 실제 생성·인식 품질을 확인한 뒤 릴리스합니다.

## 라이선스

이 저장소의 워크플로는 MIT입니다. 릴리스 파일에 든 코드와 라이브러리의 라이선스는 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)를 보세요. 모델 가중치는 들어 있지 않습니다.
