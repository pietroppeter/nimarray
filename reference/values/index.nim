## Every file of reference/values/, by function: written by tools/reference.py, do not edit.
import abs_values
import acos_values
import acosh_values
import add_values
import all_values
import any_values
import arange_values
import argmax_values
import argmin_values
import argsort_values
import asarray_values
import asin_values
import asinh_values
import astype_values
import atan_values
import atan2_values
import atanh_values
import bitwise_and_values
import bitwise_invert_values
import bitwise_left_shift_values
import bitwise_or_values
import bitwise_right_shift_values
import bitwise_xor_values
import block_at_values
import broadcast_arrays_values
import broadcast_shapes_values
import broadcast_to_values
import can_cast_values
import ceil_values
import clip_values
import complex_values
import concat_values
import conj_values
import copysign_values
import cos_values
import cosh_values
import count_nonzero_values
import cross_values
import cumulative_prod_values
import cumulative_sum_values
import default_dtypes_values
import diagonal_values
import diff_values
import divide_values
import dtypes_values
import empty_values
import empty_like_values
import equal_values
import exp_values
import expm1_values
import eye_values
import fft_values
import fftfreq_values
import fftn_values
import fftshift_values
import finfo_values
import flip_values
import floor_values
import floor_divide_values
import full_values
import full_like_values
import getitem_values
import greater_values
import greater_equal_values
import hfft_values
import hypot_values
import iadd_values
import iadd_block_at_values
import ifft_values
import ifftn_values
import ifftshift_values
import ifloordiv_values
import ihfft_values
import iinfo_values
import imag_values
import imod_values
import imul_values
import index_array_values
import ipow_values
import irfft_values
import irfftn_values
import isdtype_values
import isfinite_values
import isin_values
import isinf_values
import isnan_values
import isub_values
import itruediv_values
import less_values
import less_equal_values
import linspace_values
import log_values
import log10_values
import log1p_values
import log2_values
import logaddexp_values
import logical_and_values
import logical_not_values
import logical_or_values
import logical_xor_values
import matmul_values
import matrix_norm_values
import matrix_power_values
import matrix_transpose_values
import max_values
import maximum_values
import mean_values
import meshgrid_values
import min_values
import minimum_values
import moveaxis_values
import multiply_values
import negative_values
import nextafter_values
import nonzero_values
import not_equal_values
import ones_values
import ones_like_values
import outer_values
import permute_dims_values
import positive_values
import pow_values
import prod_values
import random_choice_values
import random_exponential_values
import random_normal_values
import random_permutation_values
import random_randint_values
import random_sample_values
import random_shuffle_values
import random_standard_normal_values
import random_uniform_values
import real_values
import reciprocal_values
import remainder_values
import repeat_values
import reshape_values
import result_type_values
import result_type_many_values
import result_type_number_values
import rfft_values
import rfftfreq_values
import rfftn_values
import roll_values
import round_values
import searchsorted_values
import set_block_at_values
import setitem_values
import setitem_overlap_values
import sign_values
import signbit_values
import sin_values
import sinh_values
import slice_values
import sort_values
import sqrt_values
import square_values
import stack_values
import std_values
import subtract_values
import sum_values
import sum_tiled_values
import take_values
import take_along_axis_values
import tan_values
import tanh_values
import tensordot_values
import tile_values
import trace_values
import tril_values
import triu_values
import trunc_values
import unique_all_values
import unique_counts_values
import unique_inverse_values
import unique_values_values
import unstack_values
import var_values
import vecdot_values
import vector_norm_values
import where_values
import zeros_values
import zeros_like_values

proc referenceValues*(): seq[(string, string)] =
  ## The name of each function with reference values, and the text of its cases.
  result = @[]
  result.add (("abs", absCases))
  result.add (("acos", acosCases))
  result.add (("acosh", acoshCases))
  result.add (("add", addCases))
  result.add (("all", allCases))
  result.add (("any", anyCases))
  result.add (("arange", arangeCases))
  result.add (("argmax", argmaxCases))
  result.add (("argmin", argminCases))
  result.add (("argsort", argsortCases))
  result.add (("asarray", asarrayCases))
  result.add (("asin", asinCases))
  result.add (("asinh", asinhCases))
  result.add (("astype", astypeCases))
  result.add (("atan", atanCases))
  result.add (("atan2", atan2Cases))
  result.add (("atanh", atanhCases))
  result.add (("bitwise_and", bitwiseAndCases))
  result.add (("bitwise_invert", bitwiseInvertCases))
  result.add (("bitwise_left_shift", bitwiseLeftShiftCases))
  result.add (("bitwise_or", bitwiseOrCases))
  result.add (("bitwise_right_shift", bitwiseRightShiftCases))
  result.add (("bitwise_xor", bitwiseXorCases))
  result.add (("block_at", blockAtCases))
  result.add (("broadcast_arrays", broadcastArraysCases))
  result.add (("broadcast_shapes", broadcastShapesCases))
  result.add (("broadcast_to", broadcastToCases))
  result.add (("can_cast", canCastCases))
  result.add (("ceil", ceilCases))
  result.add (("clip", clipCases))
  result.add (("complex", complexCases))
  result.add (("concat", concatCases))
  result.add (("conj", conjCases))
  result.add (("copysign", copysignCases))
  result.add (("cos", cosCases))
  result.add (("cosh", coshCases))
  result.add (("count_nonzero", countNonzeroCases))
  result.add (("cross", crossCases))
  result.add (("cumulative_prod", cumulativeProdCases))
  result.add (("cumulative_sum", cumulativeSumCases))
  result.add (("default_dtypes", defaultDtypesCases))
  result.add (("diagonal", diagonalCases))
  result.add (("diff", diffCases))
  result.add (("divide", divideCases))
  result.add (("dtypes", dtypesCases))
  result.add (("empty", emptyCases))
  result.add (("empty_like", emptyLikeCases))
  result.add (("equal", equalCases))
  result.add (("exp", expCases))
  result.add (("expm1", expm1Cases))
  result.add (("eye", eyeCases))
  result.add (("fft", fftCases))
  result.add (("fftfreq", fftfreqCases))
  result.add (("fftn", fftnCases))
  result.add (("fftshift", fftshiftCases))
  result.add (("finfo", finfoCases))
  result.add (("flip", flipCases))
  result.add (("floor", floorCases))
  result.add (("floor_divide", floorDivideCases))
  result.add (("full", fullCases))
  result.add (("full_like", fullLikeCases))
  result.add (("getitem", getitemCases))
  result.add (("greater", greaterCases))
  result.add (("greater_equal", greaterEqualCases))
  result.add (("hfft", hfftCases))
  result.add (("hypot", hypotCases))
  result.add (("iadd", iaddCases))
  result.add (("iadd_block_at", iaddBlockAtCases))
  result.add (("ifft", ifftCases))
  result.add (("ifftn", ifftnCases))
  result.add (("ifftshift", ifftshiftCases))
  result.add (("ifloordiv", ifloordivCases))
  result.add (("ihfft", ihfftCases))
  result.add (("iinfo", iinfoCases))
  result.add (("imag", imagCases))
  result.add (("imod", imodCases))
  result.add (("imul", imulCases))
  result.add (("index_array", indexArrayCases))
  result.add (("ipow", ipowCases))
  result.add (("irfft", irfftCases))
  result.add (("irfftn", irfftnCases))
  result.add (("isdtype", isdtypeCases))
  result.add (("isfinite", isfiniteCases))
  result.add (("isin", isinCases))
  result.add (("isinf", isinfCases))
  result.add (("isnan", isnanCases))
  result.add (("isub", isubCases))
  result.add (("itruediv", itruedivCases))
  result.add (("less", lessCases))
  result.add (("less_equal", lessEqualCases))
  result.add (("linspace", linspaceCases))
  result.add (("log", logCases))
  result.add (("log10", log10Cases))
  result.add (("log1p", log1pCases))
  result.add (("log2", log2Cases))
  result.add (("logaddexp", logaddexpCases))
  result.add (("logical_and", logicalAndCases))
  result.add (("logical_not", logicalNotCases))
  result.add (("logical_or", logicalOrCases))
  result.add (("logical_xor", logicalXorCases))
  result.add (("matmul", matmulCases))
  result.add (("matrix_norm", matrixNormCases))
  result.add (("matrix_power", matrixPowerCases))
  result.add (("matrix_transpose", matrixTransposeCases))
  result.add (("max", maxCases))
  result.add (("maximum", maximumCases))
  result.add (("mean", meanCases))
  result.add (("meshgrid", meshgridCases))
  result.add (("min", minCases))
  result.add (("minimum", minimumCases))
  result.add (("moveaxis", moveaxisCases))
  result.add (("multiply", multiplyCases))
  result.add (("negative", negativeCases))
  result.add (("nextafter", nextafterCases))
  result.add (("nonzero", nonzeroCases))
  result.add (("not_equal", notEqualCases))
  result.add (("ones", onesCases))
  result.add (("ones_like", onesLikeCases))
  result.add (("outer", outerCases))
  result.add (("permute_dims", permuteDimsCases))
  result.add (("positive", positiveCases))
  result.add (("pow", powCases))
  result.add (("prod", prodCases))
  result.add (("random_choice", randomChoiceCases))
  result.add (("random_exponential", randomExponentialCases))
  result.add (("random_normal", randomNormalCases))
  result.add (("random_permutation", randomPermutationCases))
  result.add (("random_randint", randomRandintCases))
  result.add (("random_sample", randomSampleCases))
  result.add (("random_shuffle", randomShuffleCases))
  result.add (("random_standard_normal", randomStandardNormalCases))
  result.add (("random_uniform", randomUniformCases))
  result.add (("real", realCases))
  result.add (("reciprocal", reciprocalCases))
  result.add (("remainder", remainderCases))
  result.add (("repeat", repeatCases))
  result.add (("reshape", reshapeCases))
  result.add (("result_type", resultTypeCases))
  result.add (("result_type_many", resultTypeManyCases))
  result.add (("result_type_number", resultTypeNumberCases))
  result.add (("rfft", rfftCases))
  result.add (("rfftfreq", rfftfreqCases))
  result.add (("rfftn", rfftnCases))
  result.add (("roll", rollCases))
  result.add (("round", roundCases))
  result.add (("searchsorted", searchsortedCases))
  result.add (("set_block_at", setBlockAtCases))
  result.add (("setitem", setitemCases))
  result.add (("setitem_overlap", setitemOverlapCases))
  result.add (("sign", signCases))
  result.add (("signbit", signbitCases))
  result.add (("sin", sinCases))
  result.add (("sinh", sinhCases))
  result.add (("slice", sliceCases))
  result.add (("sort", sortCases))
  result.add (("sqrt", sqrtCases))
  result.add (("square", squareCases))
  result.add (("stack", stackCases))
  result.add (("std", stdCases))
  result.add (("subtract", subtractCases))
  result.add (("sum", sumCases))
  result.add (("sum_tiled", sumTiledCases))
  result.add (("take", takeCases))
  result.add (("take_along_axis", takeAlongAxisCases))
  result.add (("tan", tanCases))
  result.add (("tanh", tanhCases))
  result.add (("tensordot", tensordotCases))
  result.add (("tile", tileCases))
  result.add (("trace", traceCases))
  result.add (("tril", trilCases))
  result.add (("triu", triuCases))
  result.add (("trunc", truncCases))
  result.add (("unique_all", uniqueAllCases))
  result.add (("unique_counts", uniqueCountsCases))
  result.add (("unique_inverse", uniqueInverseCases))
  result.add (("unique_values", uniqueValuesCases))
  result.add (("unstack", unstackCases))
  result.add (("var", varCases))
  result.add (("vecdot", vecdotCases))
  result.add (("vector_norm", vectorNormCases))
  result.add (("where", whereCases))
  result.add (("zeros", zerosCases))
  result.add (("zeros_like", zerosLikeCases))
