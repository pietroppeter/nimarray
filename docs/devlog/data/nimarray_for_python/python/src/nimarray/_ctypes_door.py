"""The door through the C ABI (capi.nim), as nimaki does it."""
import ctypes
from pathlib import Path

_here = Path(__file__).parent
# hatch_build.py calls the library as its system does; nimlang names it after its source, capi.nim
_file = next(_here / name for name in ("libnimarray.dylib", "nimarray.dll", "libnimarray.so", "capi.pyd", "capi.so")
             if (_here / name).exists())
# PyDLL and not CDLL: it keeps Python's lock during a call. nimarray counts who holds an array
# without a lock of its own, so two threads must not be inside at once.
_lib = ctypes.PyDLL(str(_file))
_handle = ctypes.c_ssize_t
_room = 64
_lib.na_error.restype = _lib.na_backends.restype = ctypes.c_char_p
_lib.na_call.argtypes = [ctypes.c_char_p, ctypes.c_void_p, ctypes.c_int, ctypes.c_char_p, ctypes.c_void_p, ctypes.c_int]
_lib.na_from.argtypes = [ctypes.c_char_p, ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p, ctypes.c_char_p, ctypes.c_void_p]
_lib.na_read.argtypes = [_handle, ctypes.c_void_p]
_lib.na_shape.argtypes = [_handle, ctypes.c_void_p]
_lib.na_shape.restype = _lib.na_free.restype = None
for _f in (_lib.na_ndim, _lib.na_dtype, _lib.na_backend, _lib.na_free):
    _f.argtypes = [_handle]


def _checked(code):
    if code < 0:
        raise ValueError(_lib.na_error().decode())
    return code


def call(name, handles, params):
    answers = (_handle * _room)()
    n = _checked(_lib.na_call(name.encode(), (_handle * len(handles))(*handles), len(handles),
                              params.encode() or None, answers, _room))
    return answers[:n]


def from_address(dtype, shape, address, backend):
    answer = _handle()
    _checked(_lib.na_from(dtype.encode(), len(shape), (_handle * len(shape))(*shape), address, backend.encode(),
                          ctypes.byref(answer)))
    return answer.value


def read(x, address):
    _checked(_lib.na_read(x, address))


def describe(x):
    shape = (_handle * _lib.na_ndim(x))()
    _lib.na_shape(x, shape)
    return _lib.na_dtype(x), list(shape), _lib.na_backend(x)


def backends():
    return _lib.na_backends().decode().split(",")


free = _lib.na_free
