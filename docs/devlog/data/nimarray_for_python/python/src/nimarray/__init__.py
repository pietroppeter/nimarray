"""nimarray for Python: a try-out, not a release. An array library in Nim, seen as a namespace of
the Python array API standard, so that scikit-learn and SciPy can be handed its arrays.

    import nimarray as xp
    x = xp.asarray([[1.0, 2.0], [3.0, 4.0]])
    xp.sum(x, axis=0)

Every function goes through one door (door.nim). The door is a C ABI and ctypes, or a module made
with nimpy, whichever the wheel has.
"""
import builtins
import ctypes
import itertools
import json
import math
import os
import sys

try:
    from . import _ctypes_door as _door
except (ImportError, OSError, StopIteration):
    from . import nimpy_door as _door

__array_api_version__ = "2025.12"
_here = sys.modules[__name__]
way_in = "ctypes" if _door.__name__.endswith("_ctypes_door") else "nimpy"


class DType:
    def __init__(self, name, letter, bits):
        self.name, self._letter, self._bits = name, letter, bits

    def __repr__(self):
        return f"nimarray.{self.name}"


_dtypes = [DType(n, l, b) for n, l, b in [
    ("bool", "b", 8), ("int8", "i", 8), ("int16", "i", 16), ("int32", "i", 32), ("int64", "i", 64),
    ("uint8", "u", 8), ("uint16", "u", 16), ("uint32", "u", 32), ("uint64", "u", 64),
    ("float32", "f", 32), ("float64", "f", 64), ("complex64", "c", 64), ("complex128", "c", 128)]]
_backends = _door.backends()
globals().update({d.name: d for d in _dtypes})
_named = {d.name: d for d in _dtypes}
_by_letter = {f"{d._letter}{d._bits // 8}": d for d in _dtypes}
_bool, _int64, _float64, _complex128 = _named["bool"], _named["int64"], _named["float64"], _named["complex128"]
e, inf, nan, pi, newaxis = math.e, math.inf, math.nan, math.pi, None
_default = "cpu"


def set_backend(name):
    """Which of nimarray's backends a new array is made on."""
    global _default
    _default = name


def _call(name, *xs, **params):
    got = _door.call(name, [x._h for x in xs], json.dumps(params, default=int) if params else "")
    return [Array(h) for h in got]


def _one(name, *xs, **params):
    return _call(name, *xs, **params)[0]


class Array:
    __slots__ = ("_h", "_about", "__weakref__")

    def __init__(self, handle):
        self._h, self._about = handle, None

    def __del__(self, free=_door.free):
        free(self._h)

    def _describe(self):
        if self._about is None:
            d, shape, backend = _door.describe(self._h)
            self._about = _dtypes[d], tuple(shape), _backends[backend]
        return self._about

    dtype = property(lambda self: self._describe()[0])
    shape = property(lambda self: self._describe()[1])
    device = property(lambda self: self._describe()[2])
    ndim = property(lambda self: len(self.shape))
    size = property(lambda self: math.prod(self.shape))
    T = property(lambda self: _one("matrix_transpose", self))
    mT = property(lambda self: _one("matrix_transpose", self))

    def __array_namespace__(self, *, api_version=None):
        """The one question a library asks to find the functions that go with an array."""
        return _here

    def to_device(self, device, /, *, stream=None):
        return _one("to", self, backend=device)

    # ---- numbers out: NumPy, a Python number, text
    def _bytes(self):
        d = self.dtype
        raw = bytearray(builtins.max(1, self.size * d._bits // 8))
        _door.read(self._h, ctypes.addressof((ctypes.c_char * len(raw)).from_buffer(raw)))
        return raw

    @property
    def __array_interface__(self):
        d = self.dtype
        return {"version": 3, "shape": self.shape, "typestr": f"{'|' if d._bits == 8 else '<'}{d._letter}{d._bits // 8}",
                "data": self._bytes()}

    def __array__(self, dtype=None, copy=None):
        import numpy  # scikit-learn asks for this name before it takes `y` for an array
        return numpy.asarray(numpy.frombuffer(self._bytes(), self.__array_interface__["typestr"], self.size)
                             .reshape(self.shape), dtype)

    def _number(self):
        if self.size != 1:
            raise TypeError("only an array of one item is a number")
        kind = {"b": ctypes.c_bool, "i": ctypes.c_int64, "u": ctypes.c_uint64, "f": ctypes.c_double}
        wide = {"b": _bool, "i": _int64, "u": _named["uint64"], "f": _float64, "c": _complex128}[self.dtype._letter]
        raw = (self if self.dtype is wide else astype(self, wide))._bytes()
        if self.dtype._letter == "c":
            return complex(*(ctypes.c_double * 2).from_buffer(raw))
        return kind[self.dtype._letter].from_buffer(raw).value

    def __bool__(self): return builtins.bool(self._number())
    def __int__(self): return int(self._number())
    def __float__(self): return float(self._number())
    def __complex__(self): return complex(self._number())
    def __index__(self):
        if self.dtype._letter not in "iu":
            raise TypeError("only whole numbers can be an index")
        return self._number()

    def __len__(self):
        if self.ndim == 0:
            raise TypeError("an array with no axis has no length")
        return self.shape[0]

    def __iter__(self): return iter(unstack(self))

    def tolist(self):
        if self.ndim == 0:
            return self._number()
        return [x.tolist() for x in self]

    def __repr__(self):
        return f"nimarray({self.tolist() if self.size < 50 else self.shape}, dtype={self.dtype.name})"

    # ---- brackets, as Python writes them, in nimarray's requests
    def _view(self, key):
        """What the slices and the whole numbers of a key read, and the arrays that pick, by axis."""
        key = list(key) if isinstance(key, tuple) else [key]
        used = builtins.sum(k.ndim if isinstance(k, Array) and k.dtype is _bool else 1 for k in key if k is not None and k is not Ellipsis)
        if not builtins.any(k is Ellipsis for k in key):
            key.append(Ellipsis)
        at = next(i for i, k in enumerate(key) if k is Ellipsis)
        key[at:at + 1] = [slice(None)] * (self.ndim - used)
        x, axis, picks = self, 0, {}
        for k in key:
            if k is None:
                x = _one("expand_dims", x, axis=axis)
                axis += 1
            elif isinstance(k, slice):
                if k != slice(None):
                    part = {n: v for n, v in (("start", k.start), ("stop", k.stop)) if v is not None}
                    x = _one("slice", x, axis=axis, step=1 if k.step is None else k.step.__index__(),
                             **{n: v.__index__() for n, v in part.items()})
                axis += 1
            elif isinstance(k, Array) and (k.ndim > 0 or k.dtype is _bool):
                picks[axis] = k
                axis += k.ndim if k.dtype is _bool else 1
            else:
                at, n = k.__index__(), x.shape[axis]
                if not -n <= at < n:
                    raise IndexError(f"index {at} on an axis of length {n}")
                x = _one("pick", x, axis=axis, at=at % n)
        return x, picks

    def __getitem__(self, key):
        x, picks = self._view(key)
        if not picks:
            return x
        if len(picks) > 1:  # arrays of whole numbers in pairs: one position in the axes joined
            return x._in_pairs(picks)
        (axis, k), = picks.items()
        if k.dtype is not _bool:
            return _one("take", x, k, axis=axis)
        if k.ndim != 1:  # a mask over several axes: those axes become one
            x = reshape(x, x.shape[:axis] + (k.size,) + x.shape[axis + k.ndim:])
            k = reshape(k, (k.size,))
        return _one("take_where", x, k, axis=axis)

    def _in_pairs(self, picks):
        axes = sorted(picks)
        if axes != list(range(axes[0], axes[0] + len(axes))) or builtins.any(k.dtype is _bool for k in picks.values()):
            raise IndexError("this try-out reads arrays of whole numbers on axes that are side by side")
        flat = 0
        for a in axes:
            n = self.shape[a]
            flat = flat * n + where(picks[a] < 0, picks[a] + n, picks[a])
        first, last = axes[0], axes[-1]
        return _one("take", reshape(self, self.shape[:first] + (-1,) + self.shape[last + 1:]), flat, axis=first)

    def __setitem__(self, key, value):
        x, picks = self._view(key)
        value = _beside(x, value)
        if value.dtype is not x.dtype:
            value = astype(value, x.dtype)
        if not picks:
            _call("write", x, value)
        elif len(picks) == 1:
            (axis, k), = picks.items()
            if k.dtype is _bool and value.ndim == 0:
                mask = reshape(k, k.shape + (1,) * (x.ndim - axis - k.ndim))
                _call("write_where", x, mask, value)
            else:
                axes = k.ndim if k.dtype is _bool else 1
                if k.dtype is _bool and k.ndim > 1:
                    k = reshape(k, (-1,))
                count = (int(count_nonzero(k)),) if k.dtype is _bool else k.shape
                value = broadcast_to(value, x.shape[:axis] + count + x.shape[axis + axes:])
                _call("scatter", x, k, value, axis=axis, axes=axes)
        else:
            axes = sorted(picks)
            ks = broadcast_arrays(*(picks[a] for a in axes))
            flat = 0
            for a, k in zip(axes, ks):
                flat = flat * x.shape[a] + where(k < 0, k + x.shape[a], k)
            value = broadcast_to(value, x.shape[:axes[0]] + flat.shape + x.shape[axes[-1] + 1:])
            _call("scatter", x, flat, value, axis=axes[0], axes=len(axes))


def _beside(x, value):
    """A Python number beside an array takes the array's dtype, when it fits its family."""
    if isinstance(value, Array):
        return value
    d = x.dtype
    if isinstance(value, builtins.bool):
        d = _bool if d is _bool else d
    elif isinstance(value, int):
        d = _int64 if d is _bool else d
    elif isinstance(value, float):
        d = d if d._letter in "fc" else _float64
    elif isinstance(value, complex):
        d = d if d._letter == "c" else _named["complex64" if d._bits == 32 else "complex128"]
    else:
        return asarray(value)
    return full((), value, dtype=d, device=x.device)


def _pair(name):
    def f(x1, x2, /):
        if not isinstance(x1, Array):
            x1 = _beside(x2, x1)
        return _one(name, x1, _beside(x1, x2))
    f.__name__ = name
    return f


def _alone(name):
    def f(x, /):
        return _one(name, x)
    f.__name__ = name
    return f


for _n in """negative positive abs square reciprocal sign sqrt exp log sin cos expm1 log1p log2 log10 tan asin acos atan
sinh cosh tanh asinh acosh atanh floor ceil trunc round real imag conj logical_not isnan isfinite isinf signbit
bitwise_invert matrix_transpose unique_values""".split():
    globals()[_n] = _alone(_n)
for _n in """add subtract multiply divide floor_divide remainder pow logaddexp atan2 hypot copysign nextafter maximum
minimum equal not_equal less less_equal greater greater_equal logical_and logical_or logical_xor bitwise_and bitwise_or
bitwise_xor bitwise_left_shift bitwise_right_shift matmul""".split():
    globals()[_n] = _pair(_n)
_operators = dict(add="add", sub="subtract", mul="multiply", truediv="divide", floordiv="floor_divide", mod="remainder",
                  pow="pow", matmul="matmul", eq="equal", ne="not_equal", lt="less", le="less_equal", gt="greater",
                  ge="greater_equal", lshift="bitwise_left_shift", rshift="bitwise_right_shift")
_operators["and"], _operators["or"], _operators["xor"] = "bitwise_and", "bitwise_or", "bitwise_xor"


def _operator(f):
    def g(self, other):
        return f(self, other) if isinstance(other, (Array, int, float, complex)) else NotImplemented
    return g


def _in_place(f):
    def g(self, other):  # `a += b` writes into a, as NumPy's does: every view of it sees the change
        self[...] = f(self, other)
        return self
    return g


for _n, _f in _operators.items():
    _g = globals()[_f]
    setattr(Array, f"__{_n}__", _operator(_g))
    if _n not in ("eq", "ne", "lt", "le", "gt", "ge"):
        setattr(Array, f"__r{_n}__", _operator(lambda a, b, _g=_g: _g(b, a)))
        setattr(Array, f"__i{_n}__", _in_place(_g))
Array.__neg__, Array.__pos__, Array.__abs__ = (_alone(n) for n in ("negative", "positive", "abs"))
Array.__invert__ = _alone("bitwise_invert")
Array.__hash__ = None


def _axis(axis):
    return list(axis) if isinstance(axis, tuple) else axis


def _fold(name):
    def f(x, /, *, axis=None, keepdims=False):
        return _one(name, x, axis=_axis(axis), keepdims=keepdims)
    return f


for _n in "max min any all mean argmax argmin count_nonzero".split():
    globals()[_n] = _fold(_n)


def _name(dtype):
    return None if dtype is None else dtype.name


def sum(x, /, *, axis=None, dtype=None, keepdims=False):
    return _one("sum", x, axis=_axis(axis), dtype=_name(dtype), keepdims=keepdims)
def prod(x, /, *, axis=None, dtype=None, keepdims=False):
    return _one("prod", x, axis=_axis(axis), dtype=_name(dtype), keepdims=keepdims)
def var(x, /, *, axis=None, correction=0.0, keepdims=False):
    return _one("var", x, axis=_axis(axis), correction=float(correction), keepdims=keepdims)
def std(x, /, *, axis=None, correction=0.0, keepdims=False):
    return _one("std", x, axis=_axis(axis), correction=float(correction), keepdims=keepdims)
def cumulative_sum(x, /, *, axis=None, dtype=None, include_initial=False):
    a = _one("cumulative_sum", x, axis=axis, dtype=_name(dtype), include_initial=include_initial)
    return a if dtype in (None, a.dtype) else astype(a, dtype)
def cumulative_prod(x, /, *, axis=None, dtype=None, include_initial=False):
    a = _one("cumulative_prod", x, axis=axis, dtype=_name(dtype), include_initial=include_initial)
    return a if dtype in (None, a.dtype) else astype(a, dtype)


# ---- making arrays
def asarray(obj, /, *, dtype=None, device=None, copy=None):
    if isinstance(obj, Array):
        if device not in (None, obj.device):
            obj = obj.to_device(device)
        if dtype not in (None, obj.dtype):
            return astype(obj, dtype)
        return _one("copy", obj) if copy else obj
    if not hasattr(obj, "__array_interface__"):
        flat, shape = [], []

        def walk(o, depth):
            if isinstance(o, Array):
                o = o.tolist()
            if hasattr(o, "__array_interface__"):
                import numpy
                o = numpy.asarray(o).tolist()
            if isinstance(o, (list, tuple, range)):
                if len(shape) == depth:
                    shape.append(len(o))
                if shape[depth] != len(o):
                    raise ValueError("rows of different lengths")
                for i in o:
                    walk(i, depth + 1)
            else:
                flat.append(o)
        walk(obj, 0)
        kinds = {type(o) for o in flat}
        if not kinds <= {builtins.bool, int, float, complex}:
            raise TypeError(f"no array of {kinds}")
        guess = _complex128 if complex in kinds else _float64 if float in kinds or not kinds else \
            _int64 if int in kinds else _bool
        d = dtype if dtype is not None and dtype._letter == guess._letter else guess
        c = {"b": ctypes.c_bool, "i": ctypes.c_int64, "f": ctypes.c_double, "c": ctypes.c_double}[guess._letter]
        if guess is _complex128:
            flat = [part for z in flat for part in (complex(z).real, complex(z).imag)]
        elif dtype is not None and dtype.name == "uint64":
            guess, c = dtype, ctypes.c_uint64
        row = (c * builtins.max(1, len(flat)))(*flat)
        a = Array(_door.from_address(guess.name, shape, ctypes.addressof(row), device or _default))
        return a if dtype in (None, guess) else astype(a, dtype)
    about = obj.__array_interface__
    if about["typestr"][1:] not in _by_letter or about["typestr"][0] == ">":
        raise TypeError(f"nimarray holds no {about['typestr']}")
    if about.get("strides") is not None:
        import numpy  # the door wants reading order; an array with strides is NumPy's here
        obj = numpy.ascontiguousarray(obj).reshape(about["shape"])
        about = obj.__array_interface__
    if copy is False:
        raise ValueError("this door always copies")
    d = _by_letter[about["typestr"][1:]]
    a = Array(_door.from_address(d.name, list(about["shape"]), about["data"][0], device or _default))
    return a if dtype in (None, d) else astype(a, dtype)


def _shape(shape):
    return [shape] if isinstance(shape, int) else [int(n) for n in shape]


def full(shape, fill_value, *, dtype=None, device=None):
    if isinstance(fill_value, Array):
        fill_value = fill_value._number()
    if dtype is None:
        dtype = {builtins.bool: _bool, int: _int64, complex: _complex128}.get(type(fill_value), _float64)
    if dtype._letter == "c":
        z = complex(fill_value)
        row = (ctypes.c_double * 2)(z.real, z.imag)
        one = Array(_door.from_address("complex128", [], ctypes.addressof(row), device or _default))
        return _one("copy", broadcast_to(astype(one, dtype), tuple(_shape(shape))))
    if dtype._letter == "f":
        v = float(fill_value)
        if v != v or v in (inf, -inf):  # JSON has no word for these
            row = ctypes.c_double(v)
            one = Array(_door.from_address("float64", [], ctypes.addressof(row), device or _default))
            return _one("copy", broadcast_to(astype(one, dtype), tuple(_shape(shape))))
        return _one("full", shape=_shape(shape), value=v, dtype=dtype.name, backend=device or _default)
    if int(fill_value) > 2**63 - 1:
        row = ctypes.c_uint64(int(fill_value))
        one = Array(_door.from_address("uint64", [], ctypes.addressof(row), device or _default))
        return _one("copy", broadcast_to(one, tuple(_shape(shape))))
    return _one("full_int", shape=_shape(shape), value=int(fill_value), dtype=dtype.name, backend=device or _default)


def zeros(shape, *, dtype=None, device=None): return full(shape, 0, dtype=dtype or _float64, device=device)
def ones(shape, *, dtype=None, device=None): return full(shape, 1, dtype=dtype or _float64, device=device)
def empty(shape, *, dtype=None, device=None): return zeros(shape, dtype=dtype, device=device)
def zeros_like(x, /, *, dtype=None, device=None): return zeros(x.shape, dtype=dtype or x.dtype, device=device or x.device)
def ones_like(x, /, *, dtype=None, device=None): return ones(x.shape, dtype=dtype or x.dtype, device=device or x.device)
def empty_like(x, /, *, dtype=None, device=None): return zeros_like(x, dtype=dtype, device=device)
def full_like(x, /, fill_value, *, dtype=None, device=None):
    return full(x.shape, fill_value, dtype=dtype or x.dtype, device=device or x.device)


def arange(start, /, stop=None, step=1, *, dtype=None, device=None):
    if stop is None:
        start, stop = 0, start
    whole = builtins.all(isinstance(n, int) for n in (start, stop, step))
    d = dtype or (_int64 if whole else _float64)
    a = _one("arange_int" if whole else "arange", start=start, stop=stop, step=step, backend=device or _default)
    return a if d is a.dtype else astype(a, d)


def linspace(start, stop, /, num, *, dtype=None, device=None, endpoint=True):
    return _one("linspace", start=float(start), stop=float(stop), num=num, endpoint=endpoint, dtype=_name(dtype or _float64),
                backend=device or _default)
def eye(n_rows, n_cols=None, /, *, k=0, dtype=None, device=None):
    return _one("eye", n_rows=n_rows, n_cols=n_rows if n_cols is None else n_cols, k=k, dtype=_name(dtype or _float64),
                backend=device or _default)
def tril(x, /, *, k=0): return _one("tril", x, k=k)
def triu(x, /, *, k=0): return _one("triu", x, k=k)
def meshgrid(*arrays, indexing="xy"): return tuple(_call("meshgrid", *arrays, indexing=indexing))


# ---- dtypes
def astype(x, dtype, /, *, copy=True, device=None):
    if not copy and x.dtype is dtype:
        return x
    return _one("astype", x, dtype=dtype.name)


def result_type(*things):
    ds = [t.dtype if isinstance(t, Array) else t for t in things if isinstance(t, (Array, DType))]
    a = _one("full_int", shape=[], value=0, dtype=ds[0].name)
    if len(ds) > 1:
        a = _one("concat", *[_one("full_int", shape=[0], value=0, dtype=d.name) for d in ds], axis=0)
    for n in things:
        if isinstance(n, (int, float, complex)):
            a = astype(a, _beside(a, n).dtype)
    return a.dtype


def can_cast(source, to, /):
    source = source.dtype if isinstance(source, Array) else source
    try:
        return result_type(source, to) is to
    except ValueError:
        return False


_families = {"bool": "b", "signed integer": "i", "unsigned integer": "u", "integral": "iu", "real floating": "f",
             "complex floating": "c", "numeric": "iufc"}


def isdtype(dtype, kind):
    if isinstance(kind, tuple):
        return builtins.any(isdtype(dtype, k) for k in kind)
    return dtype is kind if isinstance(kind, DType) else dtype._letter in _families[kind]


class _Info:
    def __init__(self, **facts):
        self.__dict__.update(facts)


def finfo(d, /):
    d = d.dtype if isinstance(d, Array) else d
    bits, real = (d._bits // 2, _named[f"float{d._bits // 2}"]) if d._letter == "c" else (d._bits, d)
    eps, top, low = (2.0**-52, sys.float_info.max, 2.0**-1022) if bits == 64 else (2.0**-23, (2 - 2.0**-23) * 2.0**127, 2.0**-126)
    return _Info(bits=bits, eps=eps, max=top, min=-top, smallest_normal=low, dtype=real)


def iinfo(d, /):
    d = d.dtype if isinstance(d, Array) else d
    signed = d._letter == "i"
    return _Info(bits=d._bits, max=2 ** (d._bits - signed) - 1, min=-(2 ** (d._bits - 1)) if signed else 0, dtype=d)


# ---- shapes
def reshape(x, /, shape, *, copy=None): return _one("reshape", x, shape=_shape(shape), copy=copy)
def permute_dims(x, /, axes): return _one("permute_dims", x, axes=list(axes))
def expand_dims(x, /, axis=0):
    axes = axis if isinstance(axis, tuple) else (axis,)
    ndim = x.ndim + len(axes)
    if builtins.any(not -ndim <= a < ndim for a in axes) or len({a % ndim for a in axes}) < len(axes):
        raise IndexError(f"axis {axis} of an answer with {ndim} axes")
    for a in sorted(a % ndim for a in axes):
        x = _one("expand_dims", x, axis=a)
    return x
def squeeze(x, /, axis):
    axes = axis if isinstance(axis, tuple) else (axis,)
    for a in sorted((a % x.ndim if x.ndim else a for a in axes), reverse=True):
        x = _one("squeeze", x, axis=a)
    return x
def broadcast_to(x, /, shape): return _one("broadcast_to", x, shape=list(shape))
def broadcast_shapes(*shapes):
    out = []
    for sizes in itertools.zip_longest(*(reversed(s) for s in shapes), fillvalue=1):
        wide = {n for n in sizes if n != 1}
        if len(wide) > 1: raise ValueError(f"shapes {shapes} do not broadcast")
        out.append(wide.pop() if wide else 1)
    return tuple(reversed(out))
def broadcast_arrays(*arrays): return tuple(_call("broadcast_arrays", *arrays))
def concat(arrays, /, *, axis=0):
    if axis is None:
        arrays, axis = [reshape(a, (-1,)) for a in arrays], 0
    return _one("concat", *arrays, axis=axis)
def stack(arrays, /, *, axis=0): return _one("stack", *arrays, axis=axis)
def unstack(x, /, *, axis=0):  # not through the door's one call: it has room for 64 answers
    return tuple(_one("pick", x, axis=axis % x.ndim, at=i) for i in range(x.shape[axis]))
def flip(x, /, *, axis=None): return _one("flip", x, axis=_axis(axis))
def moveaxis(x, source, destination, /): return _one("moveaxis", x, source=_axis(source), destination=_axis(destination))
def roll(x, /, shift, *, axis=None): return _one("roll", x, shift=_axis(shift), axis=_axis(axis))
def tile(x, repetitions, /): return _one("tile", x, repetitions=list(repetitions))
def repeat(x, repeats, /, *, axis=None):
    return _one("repeat", x, repeats, axis=axis) if isinstance(repeats, Array) else _one("repeat", x, repeats=repeats, axis=axis)


# ---- choosing and searching
def where(condition, x1, x2, /):
    if not isinstance(x1, Array):
        x1 = _beside(x2, x1) if isinstance(x2, Array) else full((), x1, dtype=None if type(x1) is type(x2) else _float64)
    return _one("where", condition, x1, _beside(x1, x2))
def clip(x, /, min=None, max=None):
    if min is not None:
        low = _beside(x, min)
        x = where(isnan(x), x, maximum(x, astype(low, x.dtype))) if x.dtype._letter == "f" else maximum(x, astype(low, x.dtype))
    if max is not None:
        x = minimum(x, astype(_beside(x, max), x.dtype))
    return x if min is not None or max is not None else _one("copy", x)
def take(x, indices, /, *, axis=None): return _one("take", x, asarray(indices), axis=0 if axis is None else axis)
def take_along_axis(x, indices, /, *, axis=-1): return _one("take_along_axis", x, indices, axis=axis)
def nonzero(x, /): return tuple(_call("nonzero", x))
def searchsorted(x1, x2, /, *, side="left", sorter=None):
    return _one("searchsorted", x1, _beside(x1, x2), *([] if sorter is None else [sorter]), side=side)
def sort(x, /, *, axis=-1, descending=False, stable=True): return _one("sort", x, axis=axis, descending=descending)
def argsort(x, /, *, axis=-1, descending=False, stable=True): return _one("argsort", x, axis=axis, descending=descending)
def diff(x, /, *, axis=-1, n=1, prepend=None, append=None):
    ends = [a for a in (prepend, x, append) if a is not None]
    return _one("diff", concat(ends, axis=axis) if len(ends) > 1 else x, axis=axis, n=n)
def isin(x1, x2, /, *, invert=False):
    x1 = x1 if isinstance(x1, Array) else _beside(x2, x1)
    return _one("isin", x1, _beside(x1, x2), invert=invert)


class _Answers(tuple):
    """Several arrays, by name or in order."""
    def __new__(cls, names, arrays):
        self = super().__new__(cls, arrays)
        self.__dict__.update(zip(names, arrays))
        return self


def unique_all(x, /): return _Answers(("values", "indices", "inverse_indices", "counts"), _call("unique_all", x))
def unique_counts(x, /): return _Answers(("values", "counts"), _call("unique_counts", x))
def unique_inverse(x, /): return _Answers(("values", "inverse_indices"), _call("unique_inverse", x))
def vecdot(x1, x2, /, *, axis=-1): return _one("vecdot", x1, x2, axis=axis)
def tensordot(x1, x2, /, *, axes=2):
    return _one("tensordot", x1, x2, axes=axes if isinstance(axes, int) else [list(a) for a in axes])


class linalg:
    """The names of the linalg extension that nimarray has today. The others are phase 4 of its roadmap."""
    matmul, matrix_transpose, vecdot, tensordot = map(staticmethod, (matmul, matrix_transpose, vecdot, tensordot))


class __array_namespace_info__:
    def capabilities(self):
        return {"boolean indexing": True, "data-dependent shapes": True, "max dimensions": None}
    def default_device(self): return _default
    def devices(self): return tuple(_backends)
    def default_dtypes(self, *, device=None):
        return {"real floating": _float64, "complex floating": _complex128, "integral": _int64, "indexing": _int64}
    def dtypes(self, *, device=None, kind=None):
        return {d.name: d for d in _dtypes if kind is None or isdtype(d, kind)}


# SciPy 1.18.1 takes a namespace for one of masked arrays when its name has "marray" in it
# (scipy/_lib/_array_api.py, is_marray), and "nimarray" has.
if not os.environ.get("NIMARRAY_KEEP_NAME"):
    __name__ = "nim_array"
