"""Load a packaged runtime library and call its C API.

  python check-lib.py <library path> qt     qwentts.cpp (qwen.h)
  python check-lib.py <library path> qa     qwenasr.cpp (qwenasr.h)

Proves that the library and every ggml library it links are in the package, and prints the build
and the struct ABI version that bindings check against.
"""
import ctypes
import sys

path, prefix = sys.argv[1], sys.argv[2]
lib = ctypes.CDLL(path)
version = getattr(lib, f"{prefix}_version")
version.restype = ctypes.c_char_p
if prefix == "qt":
    params = (ctypes.c_char * 256)()   # larger than struct qt_init_params; abi_version is its first field
    lib.qt_init_default_params(params)
    abi = int.from_bytes(bytes(params[:4]), sys.byteorder, signed=True)
elif prefix == "qa":
    class InitParams(ctypes.Structure):   # qwenasr.h struct qa_init_params, returned by value
        _fields_ = [("abi_version", ctypes.c_int), ("model_path", ctypes.c_char_p), ("n_threads", ctypes.c_int),
                    ("use_gpu", ctypes.c_bool), ("clamp_fp16", ctypes.c_bool), ("flash_attn", ctypes.c_bool),
                    ("device", ctypes.c_char_p)]
    lib.qa_init_default_params.restype = InitParams
    abi = lib.qa_init_default_params().abi_version
else:
    sys.exit(f"unknown C API prefix {prefix}")
print(f"{path}: {version().decode()}, struct ABI {abi}")
if abi < 1:
    sys.exit("the default parameters left abi_version unset")
