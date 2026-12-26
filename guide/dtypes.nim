## The guide's examples on dtypes: what an array holds, and what that does to arithmetic.
import narry

# ---- pixel
let pixel = asarray([215, 40, 35], dtUint8)
echo pixel[0] + pixel[1] + pixel[2]
echo sum(pixel), " ", dtype(sum(pixel))
echo mean(pixel)

# ---- wider
let wide = astype(pixel, dtInt64)
echo wide[0] + wide[1] + wide[2]

# ---- meet
let small = asarray([1, 2, 3], dtInt8)
echo dtype(small + small), " ", dtype(small + asarray([1.5])), " ", dtype(small + 1), " ", dtype(small + 0.5)

# ---- refuse
echo fails(small + 300)
echo fails(asarray([1], dtUint64) + asarray([1], dtInt64))
var fits = false
echo promote(dtUint64, dtInt64, fits), " ", fits

# ---- division
echo small / 2
echo dtype(small / 2), " ", small // 2

# ---- cast
let measured = asarray([1.9, -1.9, 254.6, 300.0, nan])
echo astype(measured, dtInt64)
echo astype(round(measured), dtInt64)
echo astype(measured, dtUint8)

# ---- limits
echo iinfo(dtUint8)
echo toInt(iinfo(dtInt16).max) + 1, " ", finfo(dtFloat64).eps
echo canCast(dtInt8, dtInt16), " ", canCast(dtInt16, dtInt8)
echo resultType(small, 0.5), " ", resultType([dtInt8, dtUint16, dtFloat32])

# ---- into
echo sum(pixel, dtype = dtUint8), " ", sum(pixel, dtype = dtFloat32)

# ---- names
for d in [dtBool, dtInt8, dtUint8, dtInt64, dtFloat32, dtFloat64]:
  echo name(d), " ", bits(d)

# ---- backend
let info = arrayNamespaceInfo()
echo info.dtypes(bkCpu).len, " dtypes"
echo info.defaultDtypes(bkCpu).realFloating, " ", info.defaultDtypes(bkCpu).integral
