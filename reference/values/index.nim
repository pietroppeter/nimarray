## Every file of reference/values/, by function: written by tools/reference.py, do not edit.
import abs_values
import add_values
import ceil_values
import cos_values
import divide_values
import equal_values
import exp_values
import floor_values
import floor_divide_values
import less_values
import log_values
import logical_and_values
import logical_not_values
import logical_or_values
import logical_xor_values
import multiply_values
import negative_values
import remainder_values
import result_type_values
import sin_values
import sqrt_values
import subtract_values
import sum_values
import trunc_values

proc referenceValues*(): seq[(string, string)] =
  ## The name of each function with reference values, and the text of its cases.
  result = @[]
  result.add (("abs", absCases))
  result.add (("add", addCases))
  result.add (("ceil", ceilCases))
  result.add (("cos", cosCases))
  result.add (("divide", divideCases))
  result.add (("equal", equalCases))
  result.add (("exp", expCases))
  result.add (("floor", floorCases))
  result.add (("floor_divide", floorDivideCases))
  result.add (("less", lessCases))
  result.add (("log", logCases))
  result.add (("logical_and", logicalAndCases))
  result.add (("logical_not", logicalNotCases))
  result.add (("logical_or", logicalOrCases))
  result.add (("logical_xor", logicalXorCases))
  result.add (("multiply", multiplyCases))
  result.add (("negative", negativeCases))
  result.add (("remainder", remainderCases))
  result.add (("result_type", resultTypeCases))
  result.add (("sin", sinCases))
  result.add (("sqrt", sqrtCases))
  result.add (("subtract", subtractCases))
  result.add (("sum", sumCases))
  result.add (("trunc", truncCases))
