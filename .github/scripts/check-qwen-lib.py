"""Load the packaged qwen library and call its C API.

Proves that the library and every ggml library it links are in the package, and prints the build
and the struct ABI version (qwen.h QT_ABI_VERSION) that bindings check against.
"""
import ctypes
import sys

lib = ctypes.CDLL(sys.argv[1])
lib.qt_version.restype = ctypes.c_char_p
params = (ctypes.c_char * 256)()  # larger than struct qt_init_params; abi_version is its first field
lib.qt_init_default_params(params)
abi = int.from_bytes(bytes(params[:4]), sys.byteorder, signed=True)
print(f"qwen {lib.qt_version().decode()}, struct ABI {abi}")
if abi < 1:
    sys.exit("qt_init_default_params left abi_version unset")
