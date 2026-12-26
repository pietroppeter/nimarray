## Internal: a float as text, the same text on Nim, on Nimony and on JavaScript.
##
## Each target's own `$` finds the same digits, the fewest that read back as the same float. They
## part on how to write them: at 0.0000001 JavaScript changes to `1e-7`, and it writes `1e+20`
## out as `100000000000000000000.0`. So the digits are taken from `$` and laid out here, the way
## Nim on C and Nimony do it. A compatibility module (decision 0006).

proc floatText*(x: float): string =
  ## The float as text: written out from 0.0000001 up to 1e+17, and with an exponent outside.
  let own = $x
  var digits = ""          # the digits, without the zeros before the first
  var point = 0            # where the decimal point falls among them
  var sawPoint = false
  var exponent = 0
  var k = 0
  let negative = own.len > 0 and own[0] == '-'
  if negative: k = 1
  if own[k] < '0' or own[k] > '9': return own      # inf, nan
  while k < own.len and own[k] != 'e':
    let c = own[k]
    if c == '.': sawPoint = true
    else:
      if digits.len > 0 or c != '0':
        digits.add c
        if not sawPoint: point = point + 1
      elif sawPoint: point = point - 1
    k = k + 1
  if k < own.len:
    k = k + 1
    let down = own[k] == '-'
    if own[k] == '-' or own[k] == '+': k = k + 1
    while k < own.len:
      exponent = exponent * 10 + (ord(own[k]) - ord('0'))
      k = k + 1
    if down: exponent = -exponent
  while digits.len > 0 and digits[digits.len - 1] == '0': digits.setLen(digits.len - 1)
  result = (if negative: "-" else: "")
  if digits.len == 0: return result & "0.0"
  # the number is 0.digits times ten to the `point`
  point = point + exponent
  if point < -6 or point > 17:
    result.add digits[0]
    if digits.len > 1:
      result.add '.'
      k = 1
      while k < digits.len:
        result.add digits[k]
        k = k + 1
    let e = point - 1
    result.add (if e < 0: "e-" else: "e+")
    result.add $(if e < 0: -e else: e)
  elif point <= 0:
    result.add "0."
    k = point
    while k < 0:
      result.add '0'
      k = k + 1
    result.add digits
  else:
    k = 0
    while k < point or k < digits.len:
      if k == point: result.add '.'
      result.add (if k < digits.len: digits[k] else: '0')
      k = k + 1
    if digits.len <= point: result.add ".0"
