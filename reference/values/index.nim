## Every file of reference/values/, by function: written by tools/reference.py, do not edit.
import abs_values
import add_values
import all_values
import any_values
import arange_values
import argmax_values
import argmin_values
import argsort_values
import astype_values
import broadcast_to_values
import can_cast_values
import ceil_values
import clip_values
import concat_values
import cos_values
import count_nonzero_values
import cumulative_prod_values
import cumulative_sum_values
import default_dtypes_values
import diff_values
import divide_values
import dtypes_values
import empty_values
import empty_like_values
import equal_values
import exp_values
import finfo_values
import flip_values
import floor_values
import floor_divide_values
import full_values
import full_like_values
import getitem_values
import greater_values
import greater_equal_values
import iadd_values
import ifloordiv_values
import iinfo_values
import imod_values
import imul_values
import index_array_values
import isdtype_values
import isfinite_values
import isnan_values
import isub_values
import itruediv_values
import less_values
import less_equal_values
import linspace_values
import log_values
import logical_and_values
import logical_not_values
import logical_or_values
import logical_xor_values
import matmul_values
import matrix_transpose_values
import max_values
import maximum_values
import mean_values
import min_values
import minimum_values
import multiply_values
import negative_values
import nonzero_values
import not_equal_values
import ones_values
import ones_like_values
import permute_dims_values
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
import remainder_values
import repeat_values
import reshape_values
import result_type_values
import result_type_many_values
import result_type_number_values
import round_values
import searchsorted_values
import setitem_values
import setitem_overlap_values
import sin_values
import slice_values
import sort_values
import sqrt_values
import stack_values
import std_values
import subtract_values
import sum_values
import take_values
import trunc_values
import unique_values_values
import var_values
import where_values
import zeros_values
import zeros_like_values

proc referenceValues*(): seq[(string, string)] =
  ## The name of each function with reference values, and the text of its cases.
  result = @[]
  result.add (("abs", absCases))
  result.add (("add", addCases))
  result.add (("all", allCases))
  result.add (("any", anyCases))
  result.add (("arange", arangeCases))
  result.add (("argmax", argmaxCases))
  result.add (("argmin", argminCases))
  result.add (("argsort", argsortCases))
  result.add (("astype", astypeCases))
  result.add (("broadcast_to", broadcastToCases))
  result.add (("can_cast", canCastCases))
  result.add (("ceil", ceilCases))
  result.add (("clip", clipCases))
  result.add (("concat", concatCases))
  result.add (("cos", cosCases))
  result.add (("count_nonzero", countNonzeroCases))
  result.add (("cumulative_prod", cumulativeProdCases))
  result.add (("cumulative_sum", cumulativeSumCases))
  result.add (("default_dtypes", defaultDtypesCases))
  result.add (("diff", diffCases))
  result.add (("divide", divideCases))
  result.add (("dtypes", dtypesCases))
  result.add (("empty", emptyCases))
  result.add (("empty_like", emptyLikeCases))
  result.add (("equal", equalCases))
  result.add (("exp", expCases))
  result.add (("finfo", finfoCases))
  result.add (("flip", flipCases))
  result.add (("floor", floorCases))
  result.add (("floor_divide", floorDivideCases))
  result.add (("full", fullCases))
  result.add (("full_like", fullLikeCases))
  result.add (("getitem", getitemCases))
  result.add (("greater", greaterCases))
  result.add (("greater_equal", greaterEqualCases))
  result.add (("iadd", iaddCases))
  result.add (("ifloordiv", ifloordivCases))
  result.add (("iinfo", iinfoCases))
  result.add (("imod", imodCases))
  result.add (("imul", imulCases))
  result.add (("index_array", indexArrayCases))
  result.add (("isdtype", isdtypeCases))
  result.add (("isfinite", isfiniteCases))
  result.add (("isnan", isnanCases))
  result.add (("isub", isubCases))
  result.add (("itruediv", itruedivCases))
  result.add (("less", lessCases))
  result.add (("less_equal", lessEqualCases))
  result.add (("linspace", linspaceCases))
  result.add (("log", logCases))
  result.add (("logical_and", logicalAndCases))
  result.add (("logical_not", logicalNotCases))
  result.add (("logical_or", logicalOrCases))
  result.add (("logical_xor", logicalXorCases))
  result.add (("matmul", matmulCases))
  result.add (("matrix_transpose", matrixTransposeCases))
  result.add (("max", maxCases))
  result.add (("maximum", maximumCases))
  result.add (("mean", meanCases))
  result.add (("min", minCases))
  result.add (("minimum", minimumCases))
  result.add (("multiply", multiplyCases))
  result.add (("negative", negativeCases))
  result.add (("nonzero", nonzeroCases))
  result.add (("not_equal", notEqualCases))
  result.add (("ones", onesCases))
  result.add (("ones_like", onesLikeCases))
  result.add (("permute_dims", permuteDimsCases))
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
  result.add (("remainder", remainderCases))
  result.add (("repeat", repeatCases))
  result.add (("reshape", reshapeCases))
  result.add (("result_type", resultTypeCases))
  result.add (("result_type_many", resultTypeManyCases))
  result.add (("result_type_number", resultTypeNumberCases))
  result.add (("round", roundCases))
  result.add (("searchsorted", searchsortedCases))
  result.add (("setitem", setitemCases))
  result.add (("setitem_overlap", setitemOverlapCases))
  result.add (("sin", sinCases))
  result.add (("slice", sliceCases))
  result.add (("sort", sortCases))
  result.add (("sqrt", sqrtCases))
  result.add (("stack", stackCases))
  result.add (("std", stdCases))
  result.add (("subtract", subtractCases))
  result.add (("sum", sumCases))
  result.add (("take", takeCases))
  result.add (("trunc", truncCases))
  result.add (("unique_values", uniqueValuesCases))
  result.add (("var", varCases))
  result.add (("where", whereCases))
  result.add (("zeros", zerosCases))
  result.add (("zeros_like", zerosLikeCases))
