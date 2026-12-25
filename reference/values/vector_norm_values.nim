## NumPy's values for `vector_norm`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const vectorNormCases* = """
nimarray-reference 1
numpy 2.5.5
function vector_norm
case float32/7/0/axis-all
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord int 0
out float32 - : 40e00000
case float32/7/0/axis-axis0
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord int 0
out float32 - : 40e00000
case float32/7/1/axis-all
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord int 1
out float32 - : 410d726f
case float32/7/1/axis-axis0
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord int 1
out float32 - : 410d726f
case float32/7/2/axis-all
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord int 2
out float32 - : 406907ea
case float32/7/2/axis-axis0
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord int 2
out float32 - : 406907ea
case float32/7/inf/axis-all
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord float 7ff0000000000000
out float32 - : 3fe9b4fd
case float32/7/inf/axis-axis0
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord float 7ff0000000000000
out float32 - : 3fe9b4fd
case float32/7/-inf/axis-all
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord float fff0000000000000
out float32 - : 3e69c50c
case float32/7/-inf/axis-axis0
tol 0
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord float fff0000000000000
out float32 - : 3e69c50c
case float32/7/3/axis-all
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord int 3
out float32 - : 4030cbda
case float32/7/3/axis-axis0
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord int 3
out float32 - : 4030cbda
case float32/7/0.5/axis-all
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord float 3fe0000000000000
out float32 - : 42668bba
case float32/7/0.5/axis-axis0
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord float 3fe0000000000000
out float32 - : 42668bba
case float32/7/-1/axis-all
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord int -1
out float32 - : 3de32c37
case float32/7/-1/axis-axis0
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord int -1
out float32 - : 3de32c37
case float32/7/1.5/axis-all
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord float 3ff8000000000000
out float32 - : 409b71ce
case float32/7/1.5/axis-axis0
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord float 3ff8000000000000
out float32 - : 409b71ce
case float32/7/-2/axis-all
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis none
arg ord int -2
out float32 - : 3e542343
case float32/7/-2/axis-axis0
tol 4
in x float32 7 : bfe9b4fd bf9ae687 bfc72f3f be69c50c bfcef47d bfd8c627 3f35aadd
arg axis int 0
arg ord int -2
out float32 - : 3e542343
case float32/3x4/0/axis-all
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord int 0
out float32 - : 41400000
case float32/3x4/0/axis-axis0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord int 0
out float32 4 : 40400000 40400000 40400000 40400000
case float32/3x4/0/axis-axis1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord int 0
out float32 3 : 40800000 40800000 40800000
case float32/3x4/0/axis-axes0+1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord int 0
out float32 - : 41400000
case float32/3x4/0/axis-axes1+0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord int 0
out float32 - : 41400000
case float32/3x4/1/axis-all
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord int 1
out float32 - : 40e8afea
case float32/3x4/1/axis-axis0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord int 1
out float32 4 : 3fc9ba3c 40209c98 4006166b 3f8b9f68
case float32/3x4/1/axis-axis1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord int 1
out float32 3 : 3fe033e5 40456a17 401bdbcc
case float32/3x4/1/axis-axes0+1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord int 1
out float32 - : 40e8afea
case float32/3x4/1/axis-axes1+0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord int 1
out float32 - : 40e8afe9
case float32/3x4/2/axis-all
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord int 2
out float32 - : 4023fea8
case float32/3x4/2/axis-axis0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord int 2
out float32 4 : 3f6f019a 3fe973ad 3fb39bc2 3f21b493
case float32/3x4/2/axis-axis1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord int 2
out float32 3 : 3f664840 3ff75dd5 3fb603d3
case float32/3x4/2/axis-axes0+1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord int 2
out float32 - : 4023fea8
case float32/3x4/2/axis-axes1+0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord int 2
out float32 - : 4023fea8
case float32/3x4/inf/axis-all
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord float 7ff0000000000000
out float32 - : 3fdec0ba
case float32/3x4/inf/axis-axis0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord float 7ff0000000000000
out float32 4 : 3f3228ce 3fdec0ba 3f9ed249 3ecd2ed5
case float32/3x4/inf/axis-axis1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord float 7ff0000000000000
out float32 3 : 3f1b4e6c 3fdec0ba 3f9ed249
case float32/3x4/inf/axis-axes0+1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord float 7ff0000000000000
out float32 - : 3fdec0ba
case float32/3x4/inf/axis-axes1+0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord float 7ff0000000000000
out float32 - : 3fdec0ba
case float32/3x4/-inf/axis-all
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord float fff0000000000000
out float32 - : 3e7d9ab8
case float32/3x4/-inf/axis-axis0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord float fff0000000000000
out float32 4 : 3ede6804 3eb4c35f 3e7d9ab8 3eaa4773
case float32/3x4/-inf/axis-axis1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord float fff0000000000000
out float32 3 : 3eb4c35f 3e7d9ab8 3eaa4773
case float32/3x4/-inf/axis-axes0+1
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord float fff0000000000000
out float32 - : 3e7d9ab8
case float32/3x4/-inf/axis-axes1+0
tol 0
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord float fff0000000000000
out float32 - : 3e7d9ab8
case float32/3x4/3/axis-all
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord int 3
out float32 - : 400100dc
case float32/3x4/3/axis-axis0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord int 3
out float32 4 : 3f4c3459 3fe06085 3fa52c3f 3f070dee
case float32/3x4/3/axis-axis1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord int 3
out float32 3 : 3f3bd299 3fe47959 3fa41d4d
case float32/3x4/3/axis-axes0+1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord int 3
out float32 - : 400100dc
case float32/3x4/3/axis-axes1+0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord int 3
out float32 - : 400100db
case float32/3x4/0.5/axis-all
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord float 3fe0000000000000
out float32 - : 429f0b65
case float32/3x4/0.5/axis-axis0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord float 3fe0000000000000
out float32 4 : 40956c4e 40d17a07 40b6db2f 40511f79
case float32/3x4/0.5/axis-axis1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord float 3fe0000000000000
out float32 3 : 40dd5934 412c9117 411052b9
case float32/3x4/0.5/axis-axes0+1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord float 3fe0000000000000
out float32 - : 429f0b65
case float32/3x4/0.5/axis-axes1+0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord float 3fe0000000000000
out float32 - : 429f0b65
case float32/3x4/-1/axis-all
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord int -1
out float32 - : 3d1a1408
case float32/3x4/-1/axis-axis0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord int -1
out float32 4 : 3e2b2840 3e304385 3e1dbb11 3df6c2be
case float32/3x4/-1/axis-axis1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord int -1
out float32 3 : 3dd5c5de 3defae8a 3df21c1a
case float32/3x4/-1/axis-axes0+1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord int -1
out float32 - : 3d1a1408
case float32/3x4/-1/axis-axes1+0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord int -1
out float32 - : 3d1a1408
case float32/3x4/1.5/axis-all
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord float 3ff8000000000000
out float32 - : 4060a16e
case float32/3x4/1.5/axis-axis0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord float 3ff8000000000000
out float32 4 : 3f8dab58 3ffcb568 3fc9b01d 3f41e842
case float32/3x4/1.5/axis-axis1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord float 3ff8000000000000
out float32 3 : 3f8f1ef2 400c83ea 3fd48ff0
case float32/3x4/1.5/axis-axes0+1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord float 3ff8000000000000
out float32 - : 4060a16e
case float32/3x4/1.5/axis-axes1+0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord float 3ff8000000000000
out float32 - : 4060a16f
case float32/3x4/-2/axis-all
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis none
arg ord int -2
out float32 - : 3df60a19
case float32/3x4/-2/axis-axis0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 0
arg ord int -2
out float32 4 : 3e91677d 3e883bc4 3e66e25c 3e55169a
case float32/3x4/-2/axis-axis1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis int 1
arg ord int -2
out float32 3 : 3e519d61 3e4d1b47 3e622e82
case float32/3x4/-2/axis-axes0+1
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 0,1
arg ord int -2
out float32 - : 3df60a19
case float32/3x4/-2/axis-axes1+0
tol 4
in x float32 3,4 : 3ede6804 3eb4c35f 3f1b4e6c 3eb70757 3f3228ce bfdec0ba 3e7d9ab8 becd2ed5 3ee42f51 bed51e7b bf9ed249 beaa4773
arg axis ints 1,0
arg ord int -2
out float32 - : 3df60a19
case float32/2x3x4/0/axis-all
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord int 0
out float32 - : 41c00000
case float32/2x3x4/0/axis-axis1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord int 0
out float32 2,4 : 40400000 40400000 40400000 40400000 40400000 40400000 40400000 40400000
case float32/2x3x4/0/axis-axis-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord int 0
out float32 2,3 : 40800000 40800000 40800000 40800000 40800000 40800000
case float32/2x3x4/0/axis-axes0+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord int 0
out float32 3 : 41000000 41000000 41000000
case float32/2x3x4/0/axis-axes2+0
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord int 0
out float32 3 : 41000000 41000000 41000000
case float32/2x3x4/0/axis-axes0+1+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord int 0
out float32 - : 41c00000
case float32/2x3x4/0/axis-axes-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord int 0
out float32 2,3 : 40800000 40800000 40800000 40800000 40800000 40800000
case float32/2x3x4/1/axis-all
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord int 1
out float32 - : 41d18e32
case float32/2x3x4/1/axis-axis1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord int 1
out float32 2,4 : 40a72d38 401917e7 4099ca14 401751d8 408f0838 4029e08f 3facfa33 403bab20
case float32/2x3x4/1/axis-axis-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord int 1
out float32 2,3 : 409a2438 40bcaed3 40825921 40584b3f 4097119a 4053aac6
case float32/2x3x4/1/axis-axes0+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord int 1
out float32 3 : 410324ec 4129e036 40ec2e83
case float32/2x3x4/1/axis-axes2+0
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord int 1
out float32 3 : 410324ec 4129e036 40ec2e83
case float32/2x3x4/1/axis-axes0+1+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord int 1
out float32 - : 41d18e32
case float32/2x3x4/1/axis-axes-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord int 1
out float32 2,3 : 409a2438 40bcaed3 40825921 40584b3f 4097119a 4053aac6
case float32/2x3x4/2/axis-all
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord int 2
out float32 - : 40bf8677
case float32/2x3x4/2/axis-axis1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord int 2
out float32 2,4 : 40410f88 3fccc0a4 40343465 3fd858db 402ab529 3fc8e7e9 3f65e885 3fdd7b74
case float32/2x3x4/2/axis-axis-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord int 2
out float32 2,3 : 4029a29d 403e1496 40246224 3ff341ac 4021628c 3fec4f4b
case float32/2x3x4/2/axis-axes0+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord int 2
out float32 3 : 4050bbb1 407959ba 404a70f6
case float32/2x3x4/2/axis-axes2+0
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord int 2
out float32 3 : 4050bbb1 407959ba 404a70f6
case float32/2x3x4/2/axis-axes0+1+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord int 2
out float32 - : 40bf8677
case float32/2x3x4/2/axis-axes-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord int 2
out float32 2,3 : 4029a29d 403e1496 40246224 3ff341ac 4021628c 3fec4f4b
case float32/2x3x4/inf/axis-all
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord float 7ff0000000000000
out float32 - : 3ff6094f
case float32/2x3x4/inf/axis-axis1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord float 7ff0000000000000
out float32 2,4 : 3fe26173 3fb72e8c 3fe9f52f 3fc5ee93 3ff6094f 3f8d0764 3f46ea66 3fa0864d
case float32/2x3x4/inf/axis-axis-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord float 7ff0000000000000
out float32 2,3 : 3fe1f83c 3fda6349 3fe9f52f 3fc8e0c9 3ff6094f 3fa0864d
case float32/2x3x4/inf/axis-axes0+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord float 7ff0000000000000
out float32 3 : 3fe1f83c 3ff6094f 3fe9f52f
case float32/2x3x4/inf/axis-axes2+0
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord float 7ff0000000000000
out float32 3 : 3fe1f83c 3ff6094f 3fe9f52f
case float32/2x3x4/inf/axis-axes0+1+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord float 7ff0000000000000
out float32 - : 3ff6094f
case float32/2x3x4/inf/axis-axes-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord float 7ff0000000000000
out float32 2,3 : 3fe1f83c 3fda6349 3fe9f52f 3fc8e0c9 3ff6094f 3fa0864d
case float32/2x3x4/-inf/axis-all
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord float fff0000000000000
out float32 - : 3e193822
case float32/2x3x4/-inf/axis-axis1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord float fff0000000000000
out float32 2,4 : 3fda6349 3ea5dd63 3f9b3ae6 3e1cb435 3f7a6d8c 3f20908c 3e193822 3f421ee5
case float32/2x3x4/-inf/axis-axis-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord float fff0000000000000
out float32 2,3 : 3f2313d3 3f9b3ae6 3e1cb435 3ed977f1 3f46ea66 3e193822
case float32/2x3x4/-inf/axis-axes0+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord float fff0000000000000
out float32 3 : 3ed977f1 3f46ea66 3e193822
case float32/2x3x4/-inf/axis-axes2+0
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord float fff0000000000000
out float32 3 : 3ed977f1 3f46ea66 3e193822
case float32/2x3x4/-inf/axis-axes0+1+2
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord float fff0000000000000
out float32 - : 3e193822
case float32/2x3x4/-inf/axis-axes-1
tol 0
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord float fff0000000000000
out float32 2,3 : 3f2313d3 3f9b3ae6 3e1cb435 3ed977f1 3f46ea66 3e193822
case float32/2x3x4/3/axis-all
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord int 3
out float32 - : 40729e90
case float32/2x3x4/3/axis-axis1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord int 3
out float32 2,4 : 4020c6c1 3fbd154c 4017fb9e 3fcb1b50 401220b9 3faad0a2 3f51a1b8 3fbc5d8b
case float32/2x3x4/3/axis-axis-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord int 3
out float32 2,3 : 4010145b 4017eed2 40113157 3fd54148 40086e00 3fc60cb7
case float32/2x3x4/3/axis-axes0+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord int 3
out float32 3 : 40216258 40362e3d 401f28f6
case float32/2x3x4/3/axis-axes2+0
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord int 3
out float32 3 : 40216258 40362e3c 401f28f6
case float32/2x3x4/3/axis-axes0+1+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord int 3
out float32 - : 40729e90
case float32/2x3x4/3/axis-axes-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord int 3
out float32 2,3 : 4010145b 4017eed2 40113157 3fd54148 40086e00 3fc60cb7
case float32/2x3x4/0.5/axis-all
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord float 3fe0000000000000
out float32 - : 4410ac5f
case float32/2x3x4/0.5/axis-axis1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord float 3fe0000000000000
out float32 2,4 : 417ac036 40d24e01 4164d78f 40c01beb 41529f98 40fb8518 406bef93 410b3877
case float32/2x3x4/0.5/axis-axis-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord float 3fe0000000000000
out float32 2,3 : 4191853f 41bbf77c 4154403d 414b99e9 41925238 413f4a14
case float32/2x3x4/0.5/axis-axes0+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord float 3fe0000000000000
out float32 3 : 42755fa5 42a67e2c 4249a24b
case float32/2x3x4/0.5/axis-axes2+0
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord float 3fe0000000000000
out float32 3 : 42755fa9 42a67e2e 4249a24d
case float32/2x3x4/0.5/axis-axes0+1+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord float 3fe0000000000000
out float32 - : 4410ac5f
case float32/2x3x4/0.5/axis-axes-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord float 3fe0000000000000
out float32 2,3 : 4191853f 41bbf77c 4154403d 414b99e9 41925238 413f4a14
case float32/2x3x4/-1/axis-all
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord int -1
out float32 - : 3cdd743a
case float32/2x3x4/-1/axis-axis1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord int -1
out float32 2,4 : 3f14915b 3e3f3550 3f0415e7 3debce94 3eeae506 3e8ee8f2 3dc65c99 3e9fd74b
case float32/2x3x4/-1/axis-axis-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord int -1
out float32 2,3 : 3e732332 3eb9c454 3dbecbb4 3e2d6bc5 3e86aba4 3dd5b30d
case float32/2x3x4/-1/axis-axes0+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord int -1
out float32 3 : 3dca71fb 3e1c2512 3d499960
case float32/2x3x4/-1/axis-axes2+0
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord int -1
out float32 3 : 3dca71fb 3e1c2512 3d49995f
case float32/2x3x4/-1/axis-axes0+1+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord int -1
out float32 - : 3cdd743a
case float32/2x3x4/-1/axis-axes-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord int -1
out float32 2,3 : 3e732332 3eb9c454 3dbecbb4 3e2d6bc5 3e86aba4 3dd5b30d
case float32/2x3x4/1.5/axis-all
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord float 3ff8000000000000
out float32 - : 411ac566
case float32/2x3x4/1.5/axis-axis1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord float 3ff8000000000000
out float32 2,4 : 4067d737 3fe5c185 4056e225 3fed59de 4049c950 3fee7ef0 3f81ab34 40038e14
case float32/2x3x4/1.5/axis-axis-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord float 3ff8000000000000
out float32 2,3 : 404c77d2 406e9d25 403cd09d 4010b4bb 4044b6d0 400e6e10
case float32/2x3x4/1.5/axis-axes0+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord float 3ff8000000000000
out float32 3 : 408b95a9 40ad28fe 4084195a
case float32/2x3x4/1.5/axis-axes2+0
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord float 3ff8000000000000
out float32 3 : 408b95a9 40ad28fd 4084195a
case float32/2x3x4/1.5/axis-axes0+1+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord float 3ff8000000000000
out float32 - : 411ac566
case float32/2x3x4/1.5/axis-axes-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord float 3ff8000000000000
out float32 2,3 : 404c77d2 406e9d25 403cd09d 4010b4bb 4044b6d0 400e6e10
case float32/2x3x4/-2/axis-all
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis none
arg ord int -2
out float32 - : 3db98c20
case float32/2x3x4/-2/axis-axis1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int 1
arg ord int -2
out float32 2,4 : 3f80a618 3e90eca8 3f608419 3e1801d9 3f431a55 3ef07605 3e0e3023 3f07be94
case float32/2x3x4/-2/axis-axis-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis int -1
arg ord int -2
out float32 2,3 : 3edce0fa 3f3846a8 3e0cdbb1 3ea0138d 3f011891 3e148e20
case float32/2x3x4/-2/axis-axes0+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,2
arg ord int -2
out float32 3 : 3e819dd0 3ed376b2 3dcc6dda
case float32/2x3x4/-2/axis-axes2+0
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 2,0
arg ord int -2
out float32 3 : 3e819dd0 3ed376b2 3dcc6dda
case float32/2x3x4/-2/axis-axes0+1+2
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints 0,1,2
arg ord int -2
out float32 - : 3db98c20
case float32/2x3x4/-2/axis-axes-1
tol 4
in x float32 2,3,4 : bfdff023 bf2313d3 bfe1f83c bf2a3d2f bfda6349 bfb72e8c bf9b3ae6 bfc5ee93 3fe26173 3ea5dd63 3fe9f52f be1cb435 3fc8e0c9 bf20908c 3ed977f1 3f421ee5 3ff6094f 3f8d0764 bf46ea66 3f6b8101 bf7a6d8c bf6ce2e9 3e193822 3fa0864d
arg axis ints -1
arg ord int -2
out float32 2,3 : 3edce0fa 3f3846a8 3e0cdbb1 3ea0138d 3f011891 3e148e20
case float32/scalar/0/axis-all
tol 0
in x float32 - : bf5f257b
arg axis none
arg ord int 0
out float32 - : 3f800000
case float32/scalar/1/axis-all
tol 0
in x float32 - : bf5f257b
arg axis none
arg ord int 1
out float32 - : 3f5f257b
case float32/scalar/2/axis-all
tol 0
in x float32 - : bf5f257b
arg axis none
arg ord int 2
out float32 - : 3f5f257b
case float32/scalar/inf/axis-all
tol 0
in x float32 - : bf5f257b
arg axis none
arg ord float 7ff0000000000000
out float32 - : 3f5f257b
case float32/scalar/-inf/axis-all
tol 0
in x float32 - : bf5f257b
arg axis none
arg ord float fff0000000000000
out float32 - : 3f5f257b
case float32/scalar/3/axis-all
tol 4
in x float32 - : bf5f257b
arg axis none
arg ord int 3
out float32 - : 3f5f257b
case float32/scalar/0.5/axis-all
tol 4
in x float32 - : bf5f257b
arg axis none
arg ord float 3fe0000000000000
out float32 - : 3f5f257a
case float32/scalar/-1/axis-all
tol 4
in x float32 - : bf5f257b
arg axis none
arg ord int -1
out float32 - : 3f5f257b
case float32/scalar/1.5/axis-all
tol 4
in x float32 - : bf5f257b
arg axis none
arg ord float 3ff8000000000000
out float32 - : 3f5f257b
case float32/scalar/-2/axis-all
tol 4
in x float32 - : bf5f257b
arg axis none
arg ord int -2
out float32 - : 3f5f257b
case float32/keepdims/axis-all
tol 0
in x float32 2,3,4 : bf1e0a59 bfb93b14 3fde8160 3fd7f8ad bfd5af5b be80eb13 3feebb06 3fbcea66 3fa42e7b 3f5675a6 3fb7fcab 3e1c2c67 3efac6e2 3fcdcddb 3cba2cfe bf911d77 3eba2c7d 3dd26667 3f1ffa29 3fdbb5fd bdd7d669 bfaa12c4 3f8ad46b 3f3cb462
arg axis none
arg keepdims bool 1
out float32 1,1,1 : 40b6132d
case float32/keepdims/axis-axis1
tol 0
in x float32 2,3,4 : bf1e0a59 bfb93b14 3fde8160 3fd7f8ad bfd5af5b be80eb13 3feebb06 3fbcea66 3fa42e7b 3f5675a6 3fb7fcab 3e1c2c67 3efac6e2 3fcdcddb 3cba2cfe bf911d77 3eba2c7d 3dd26667 3f1ffa29 3fdbb5fd bdd7d669 bfaa12c4 3f8ad46b 3f3cb462
arg axis int 1
arg keepdims bool 1
out float32 2,1,4 : 400c693b 3fd87150 403b5168 400fccd2 3f1e7a6a 4005a755 3fa04039 400bd9f4
case float32/keepdims/axis-axes0+2
tol 0
in x float32 2,3,4 : bf1e0a59 bfb93b14 3fde8160 3fd7f8ad bfd5af5b be80eb13 3feebb06 3fbcea66 3fa42e7b 3f5675a6 3fb7fcab 3e1c2c67 3efac6e2 3fcdcddb 3cba2cfe bf911d77 3eba2c7d 3dd26667 3f1ffa29 3fdbb5fd bdd7d669 bfaa12c4 3f8ad46b 3f3cb462
arg axis ints 0,2
arg keepdims bool 1
out float32 1,3,1 : 4061dd65 405d949c 40344192
case float64/7/0/axis-all
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord int 0
out float64 - : 401c000000000000
case float64/7/0/axis-axis0
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord int 0
out float64 - : 401c000000000000
case float64/7/1/axis-all
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord int 1
out float64 - : 401d629c2b7294a8
case float64/7/1/axis-axis0
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord int 1
out float64 - : 401d629c2b7294a8
case float64/7/2/axis-all
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord int 2
out float64 - : 40074c4f0f905230
case float64/7/2/axis-axis0
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord int 2
out float64 - : 40074c4f0f905230
case float64/7/inf/axis-all
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord float 7ff0000000000000
out float64 - : 3ffd7e46ddaee582
case float64/7/inf/axis-axis0
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord float 7ff0000000000000
out float64 - : 3ffd7e46ddaee582
case float64/7/-inf/axis-all
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord float fff0000000000000
out float64 - : 3fe8c467c17e91fc
case float64/7/-inf/axis-axis0
tol 0
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord float fff0000000000000
out float64 - : 3fe8c467c17e91fc
case float64/7/3/axis-all
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord int 3
out float64 - : 4001c970fadc901e
case float64/7/3/axis-axis0
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord int 3
out float64 - : 4001c970fadc901e
case float64/7/0.5/axis-all
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord float 3fe0000000000000
out float64 - : 404931c027d7e1d8
case float64/7/0.5/axis-axis0
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord float 3fe0000000000000
out float64 - : 404931c027d7e1d8
case float64/7/-1/axis-all
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord int -1
out float64 - : 3fc1f0ea6b63dd53
case float64/7/-1/axis-axis0
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord int -1
out float64 - : 3fc1f0ea6b63dd53
case float64/7/1.5/axis-all
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord float 3ff8000000000000
out float64 - : 400f6e04e63b48b5
case float64/7/1.5/axis-axis0
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord float 3ff8000000000000
out float64 - : 400f6e04e63b48b5
case float64/7/-2/axis-all
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis none
arg ord int -2
out float64 - : 3fd738f10f35f940
case float64/7/-2/axis-axis0
tol 4
in x float64 7 : 3fe8c467c17e91fc 3feccc09b998c74c bff07a2f3a7eaef2 bffd7e46ddaee582 3feea792456e83e4 3fee36345d25c868 bfecb5bd0d8dd6c4
arg axis int 0
arg ord int -2
out float64 - : 3fd738f10f35f940
case float64/3x4/0/axis-all
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord int 0
out float64 - : 4028000000000000
case float64/3x4/0/axis-axis0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord int 0
out float64 4 : 4008000000000000 4008000000000000 4008000000000000 4008000000000000
case float64/3x4/0/axis-axis1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord int 0
out float64 3 : 4010000000000000 4010000000000000 4010000000000000
case float64/3x4/0/axis-axes0+1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord int 0
out float64 - : 4028000000000000
case float64/3x4/0/axis-axes1+0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord int 0
out float64 - : 4028000000000000
case float64/3x4/1/axis-all
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord int 1
out float64 - : 4028b7e043057633
case float64/3x4/1/axis-axis0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord int 1
out float64 4 : 4009005f4ec882dd 4002c349c6788146 4004bfe1923d8802 40112dfb324ba654
case float64/3x4/1/axis-axis1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord int 1
out float64 3 : 4015dc50fecf14e8 40070fcb7b733143 40100b89c9823ede
case float64/3x4/1/axis-axes0+1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord int 1
out float64 - : 4028b7e043057633
case float64/3x4/1/axis-axes1+0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord int 1
out float64 - : 4028b7e043057633
case float64/3x4/2/axis-all
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord int 2
out float64 - : 401069dbab34c5d6
case float64/3x4/2/axis-axis0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord int 2
out float64 4 : 40004741a60344f4 3ff9209873062478 3ffccd73de6b7efd 400526c8f849b62c
case float64/3x4/2/axis-axis1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord int 2
out float64 3 : 4006c11fd9201cbc 3ffeafb369329d6b 4002031ce6a1b722
case float64/3x4/2/axis-axes0+1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord int 2
out float64 - : 401069dbab34c5d6
case float64/3x4/2/axis-axes1+0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord int 2
out float64 - : 401069dbab34c5d7
case float64/3x4/inf/axis-all
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord float 7ff0000000000000
out float64 - : 3ffd20f90a3c85d2
case float64/3x4/inf/axis-axis0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord float 7ff0000000000000
out float64 4 : 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 3ffabf812c942320 3ffd20f90a3c85d2
case float64/3x4/inf/axis-axis1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord float 7ff0000000000000
out float64 3 : 3ffd20f90a3c85d2 3ffcaa6f97636534 3ffaa4c7b62e6c6c
case float64/3x4/inf/axis-axes0+1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord float 7ff0000000000000
out float64 - : 3ffd20f90a3c85d2
case float64/3x4/inf/axis-axes1+0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord float 7ff0000000000000
out float64 - : 3ffd20f90a3c85d2
case float64/3x4/-inf/axis-all
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord float fff0000000000000
out float64 - : 3fc7de97799ec320
case float64/3x4/-inf/axis-axis0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord float fff0000000000000
out float64 4 : 3fd5dcdcf1c19358 3fc7de97799ec320 3fd6f8931020b330 3fe5d9084f1d5c94
case float64/3x4/-inf/axis-axis1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord float fff0000000000000
out float64 3 : 3feb581432f2ec68 3fc7de97799ec320 3fd6f8931020b330
case float64/3x4/-inf/axis-axes0+1
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord float fff0000000000000
out float64 - : 3fc7de97799ec320
case float64/3x4/-inf/axis-axes1+0
tol 0
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord float fff0000000000000
out float64 - : 3fc7de97799ec320
case float64/3x4/3/axis-all
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord int 3
out float64 - : 4007abdce2a35e3b
case float64/3x4/3/axis-axis0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord int 3
out float64 4 : 3ffd2a1c27efa0e4 3ff6af15003c7c50 3ffb2b912761826a 40025e24528e5b08
case float64/3x4/3/axis-axis1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord int 3
out float64 3 : 4002add0fb3ee334 3ffd08d7e0125bf2 3ffee5cd62ec1de6
case float64/3x4/3/axis-axes0+1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord int 3
out float64 - : 4007abdce2a35e3b
case float64/3x4/3/axis-axes1+0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord int 3
out float64 - : 4007abdce2a35e3b
case float64/3x4/0.5/axis-all
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord float 3fe0000000000000
out float64 - : 4060c870c2a60acb
case float64/3x4/0.5/axis-axis0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord float 3fe0000000000000
out float64 4 : 402132c102dd53f5 4018f7644955f3a9 401bede571d58bf2 4028b288023e9d43
case float64/3x4/0.5/axis-axis1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord float 3fe0000000000000
out float64 3 : 403561fe6e74659a 402348b577843cb6 402dc45916f4ac55
case float64/3x4/0.5/axis-axes0+1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord float 3fe0000000000000
out float64 - : 4060c870c2a60acb
case float64/3x4/0.5/axis-axes1+0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord float 3fe0000000000000
out float64 - : 4060c870c2a60acb
case float64/3x4/-1/axis-all
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord int -1
out float64 - : 3faa518624129533
case float64/3x4/-1/axis-axis0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord int -1
out float64 4 : 3fccf223c3a2c563 3fc18920430247e0 3fc8cdd7300c10b1 3fd8e1d7064df4ac
case float64/3x4/-1/axis-axis1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord int -1
out float64 3 : 3fd3ed047fb91342 3fb81896391ec407 3fc6c8b5db40be03
case float64/3x4/-1/axis-axes0+1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord int -1
out float64 - : 3faa518624129533
case float64/3x4/-1/axis-axes1+0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord int -1
out float64 - : 3faa518624129530
case float64/3x4/1.5/axis-all
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord float 3ff8000000000000
out float64 - : 40175b08016eaa85
case float64/3x4/1.5/axis-axis0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord float 3ff8000000000000
out float64 4 : 40028d1b96642859 3ffc5cce5267c9ac 3fffc716137fcd4e 4008ae2a4c49007c
case float64/3x4/1.5/axis-axis1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord float 3ff8000000000000
out float64 3 : 400c1f108c93e04c 400102d8715d359b 400589f8e27e8d08
case float64/3x4/1.5/axis-axes0+1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord float 3ff8000000000000
out float64 - : 40175b08016eaa85
case float64/3x4/1.5/axis-axes1+0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord float 3ff8000000000000
out float64 - : 40175b08016eaa85
case float64/3x4/-2/axis-all
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis none
arg ord int -2
out float64 - : 3fc1579b327fd1fe
case float64/3x4/-2/axis-axis0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 0
arg ord int -2
out float64 4 : 3fd484956bec794e 3fc718ae689fef51 3fd30f59295e3406 3fe3444f6cef4a69
case float64/3x4/-2/axis-axis1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis int 1
arg ord int -2
out float64 3 : 3fe306d4667c23ea 3fc40a88db68a4a4 3fd36c95c21a554c
case float64/3x4/-2/axis-axes0+1
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 0,1
arg ord int -2
out float64 - : 3fc1579b327fd1fe
case float64/3x4/-2/axis-axes1+0
tol 4
in x float64 3,4 : bff1e4bfaaf23478 3feb581432f2ec68 bffabf812c942320 3ffd20f90a3c85d2 3fd5dcdcf1c19358 bfc7de97799ec320 3fe2043a67bd8030 3ffcaa6f97636534 3ffaa4c7b62e6c6c 3ff4deb68443b3f4 bfd6f8931020b330 3fe5d9084f1d5c94
arg axis ints 1,0
arg ord int -2
out float64 - : 3fc1579b327fd1fe
case float64/2x3x4/0/axis-all
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord int 0
out float64 - : 4038000000000000
case float64/2x3x4/0/axis-axis1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord int 0
out float64 2,4 : 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000
case float64/2x3x4/0/axis-axis-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord int 0
out float64 2,3 : 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000
case float64/2x3x4/0/axis-axes0+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord int 0
out float64 3 : 4020000000000000 4020000000000000 4020000000000000
case float64/2x3x4/0/axis-axes2+0
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord int 0
out float64 3 : 4020000000000000 4020000000000000 4020000000000000
case float64/2x3x4/0/axis-axes0+1+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord int 0
out float64 - : 4038000000000000
case float64/2x3x4/0/axis-axes-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord int 0
out float64 2,3 : 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000
case float64/2x3x4/1/axis-all
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord int 1
out float64 - : 40371170be1cbf95
case float64/2x3x4/1/axis-axis1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord int 1
out float64 2,4 : 4011cb4431adc4b4 4007afb54d2429be 400f001c7946345f 3fecd6c960482be4 40113f2b32dd19c5 3ff66cda0e80ad6e 40088d23365a4a4e 4000cd92cbb9359b
case float64/2x3x4/1/axis-axis-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord int 1
out float64 2,3 : 4013f94710a2fb7c 4000ce8c58afc69c 40145d7903f11a74 400d69dc78872b98 400c4fcbbf07ce4d 400d55d1377f1045
case float64/2x3x4/1/axis-axes0+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord int 1
out float64 3 : 4021571aa67348a4 40168f2c0bdbca74 40218430cfd8514b
case float64/2x3x4/1/axis-axes2+0
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord int 1
out float64 3 : 4021571aa67348a4 40168f2c0bdbca74 40218430cfd8514c
case float64/2x3x4/1/axis-axes0+1+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord int 1
out float64 - : 40371170be1cbf95
case float64/2x3x4/1/axis-axes-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord int 1
out float64 2,3 : 4013f94710a2fb7c 4000ce8c58afc69c 40145d7903f11a74 400d69dc78872b98 400c4fcbbf07ce4d 400d55d1377f1045
case float64/2x3x4/2/axis-all
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord int 2
out float64 - : 40163a514e3d5682
case float64/2x3x4/2/axis-axis1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord int 2
out float64 2,4 : 400585543b45f0c7 4000a3e40368258c 4002f1ea9a61e902 3fe17e12d0e34bd9 4004647c3d96ac36 3feb8e2319ab287a 40003644b1a390f7 3ff6fc4ae3344e14
case float64/2x3x4/2/axis-axis-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord int 2
out float64 2,3 : 4006d1aa387e3c3f 3ff3a7653722d6c2 400660ed3f2aad4f 40002ba1a19efd0c 4000f0e61987730b 400199778b77de5e
case float64/2x3x4/2/axis-axes0+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord int 2
out float64 3 : 400bf7b86fb84fc8 400395b94a9406d8 400c7855e2fd5061
case float64/2x3x4/2/axis-axes2+0
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord int 2
out float64 3 : 400bf7b86fb84fc8 400395b94a9406d8 400c7855e2fd5061
case float64/2x3x4/2/axis-axes0+1+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord int 2
out float64 - : 40163a514e3d5682
case float64/2x3x4/2/axis-axes-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord int 2
out float64 2,3 : 4006d1aa387e3c3f 3ff3a7653722d6c2 400660ed3f2aad4f 40002ba1a19efd0c 4000f0e61987730b 400199778b77de5e
case float64/2x3x4/inf/axis-all
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord float 7ff0000000000000
out float64 - : 3ffe59051523e09a
case float64/2x3x4/inf/axis-axis1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord float 7ff0000000000000
out float64 2,4 : 3ffd3e84fd7f17e2 3ffbc8a30dffa0b8 3ffe59051523e09a 3fd7f405e782c6d0 3ffd98f18021425a 3fe32a66558b52d8 3ff7cb1677853c44 3ff04a8bc92b3210
case float64/2x3x4/inf/axis-axis-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord float 7ff0000000000000
out float64 2,3 : 3ffe59051523e09a 3fea8e2611ddea5c 3ffd3e84fd7f17e2 3ff5bc342d0e2a02 3ff7cb1677853c44 3ffd98f18021425a
case float64/2x3x4/inf/axis-axes0+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord float 7ff0000000000000
out float64 3 : 3ffe59051523e09a 3ff7cb1677853c44 3ffd98f18021425a
case float64/2x3x4/inf/axis-axes2+0
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord float 7ff0000000000000
out float64 3 : 3ffe59051523e09a 3ff7cb1677853c44 3ffd98f18021425a
case float64/2x3x4/inf/axis-axes0+1+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord float 7ff0000000000000
out float64 - : 3ffe59051523e09a
case float64/2x3x4/inf/axis-axes-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord float 7ff0000000000000
out float64 2,3 : 3ffe59051523e09a 3fea8e2611ddea5c 3ffd3e84fd7f17e2 3ff5bc342d0e2a02 3ff7cb1677853c44 3ffd98f18021425a
case float64/2x3x4/-inf/axis-all
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord float fff0000000000000
out float64 - : 3fb23ca9cd26a7a0
case float64/2x3x4/-inf/axis-axis1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord float fff0000000000000
out float64 2,4 : 3fea8e2611ddea5c 3fb50c88eaddcfc0 3fea6af2a6071144 3fc4f4fb7c218e90 3ff148380c60d84a 3fcd13ec315431c0 3fcc97de410972b0 3fb23ca9cd26a7a0
case float64/2x3x4/-inf/axis-axis-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord float fff0000000000000
out float64 2,3 : 3fc4f4fb7c218e90 3fb50c88eaddcfc0 3fd7f405e782c6d0 3fcd13ec315431c0 3fb23ca9cd26a7a0 3fcc97de410972b0
case float64/2x3x4/-inf/axis-axes0+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord float fff0000000000000
out float64 3 : 3fc4f4fb7c218e90 3fb23ca9cd26a7a0 3fcc97de410972b0
case float64/2x3x4/-inf/axis-axes2+0
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord float fff0000000000000
out float64 3 : 3fc4f4fb7c218e90 3fb23ca9cd26a7a0 3fcc97de410972b0
case float64/2x3x4/-inf/axis-axes0+1+2
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord float fff0000000000000
out float64 - : 3fb23ca9cd26a7a0
case float64/2x3x4/-inf/axis-axes-1
tol 0
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord float fff0000000000000
out float64 2,3 : 3fc4f4fb7c218e90 3fb50c88eaddcfc0 3fd7f405e782c6d0 3fcd13ec315431c0 3fb23ca9cd26a7a0 3fcc97de410972b0
case float64/2x3x4/3/axis-all
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord int 3
out float64 - : 400ccfbabb6717ad
case float64/2x3x4/3/axis-axis1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord int 3
out float64 2,4 : 40028700ba1923ee 3ffe33ed1eea0112 400097113d3f35a9 3fde2afd745fcc4c 40015d9209b7a55c 3fe7e8fa129feeb9 3ffcc20fc3c2e7ba 3ff47431e3d5b2d8
case float64/2x3x4/3/axis-axis-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord int 3
out float64 2,3 : 40034f347a1e7424 3ff0eb84d6f5f2ec 4002c670c143a10c 3ffb031ecb030ffc 3ffd4d0ad364a25a 3fff70a415e091c0
case float64/2x3x4/3/axis-axes0+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord int 3
out float64 3 : 40054cbcfe626823 3fff12877177d1c9 4005e654a25eb621
case float64/2x3x4/3/axis-axes2+0
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord int 3
out float64 3 : 40054cbcfe626823 3fff12877177d1c9 4005e654a25eb621
case float64/2x3x4/3/axis-axes0+1+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord int 3
out float64 - : 400ccfbabb6717ad
case float64/2x3x4/3/axis-axes-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord int 3
out float64 2,3 : 40034f347a1e7424 3ff0eb84d6f5f2ec 4002c670c143a10c 3ffb031ecb030ffc 3ffd4d0ad364a25a 3fff70a415e091c0
case float64/2x3x4/0.5/axis-all
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord float 3fe0000000000000
out float64 - : 407e2f1052840346
case float64/2x3x4/0.5/axis-axis1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord float 3fe0000000000000
out float64 2,4 : 4029efc2efe99f64 401c956ec9d02991 40269284bf86afe4 4004f8b6aa0a12ad 40298f1e3541537f 4010257b9c167320 402054fd3953c2a2 4014d1c9a6f097b0
case float64/2x3x4/0.5/axis-axis-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord float 3fe0000000000000
out float64 2,3 : 40318bbc8d65a9a2 401d5abe421d6456 4032f7a2dbeda71d 402b2fb9d83a47b1 40279bc73314bf97 4029ecf177696380
case float64/2x3x4/0.5/axis-axes0+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord float 3fe0000000000000
out float64 3 : 404f035bce4184f2 4042e0f886b6127c 404fa530b4ee9170
case float64/2x3x4/0.5/axis-axes2+0
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord float 3fe0000000000000
out float64 3 : 404f035bce4184f2 4042e0f886b6127c 404fa530b4ee9170
case float64/2x3x4/0.5/axis-axes0+1+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord float 3fe0000000000000
out float64 - : 407e2f1052840346
case float64/2x3x4/0.5/axis-axes-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord float 3fe0000000000000
out float64 2,3 : 40318bbc8d65a9a2 401d5abe421d6456 4032f7a2dbeda71d 402b2fb9d83a47b1 40279bc73314bf97 4029ecf177696380
case float64/2x3x4/-1/axis-all
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord int -1
out float64 - : 3f90871d948c4b83
case float64/2x3x4/-1/axis-axis1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord int -1
out float64 2,4 : 3fdbb300ec1bed1f 3fb2ce03ea1322fa 3fd88f033148a4df 3fb63298fbed2398 3fdd38ceda73a162 3fc06403239dc950 3fc5bfe375e8bb71 3faffb88c5a361b2
case float64/2x3x4/-1/axis-axis-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord int -1
out float64 2,3 : 3fbfb9ffea497fe1 3fad8a9c369d30c6 3fcb7438381323c0 3fc225e57c705c94 3fadef8fe0b371e5 3fc08b3e98fbcc12
case float64/2x3x4/-1/axis-axes0+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord int -1
out float64 3 : 3fb0edcd74290d73 3f9dbcc05f313029 3fb4a572c2ddca85
case float64/2x3x4/-1/axis-axes2+0
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord int -1
out float64 3 : 3fb0edcd74290d73 3f9dbcc05f313029 3fb4a572c2ddca85
case float64/2x3x4/-1/axis-axes0+1+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord int -1
out float64 - : 3f90871d948c4b83
case float64/2x3x4/-1/axis-axes-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord int -1
out float64 2,3 : 3fbfb9ffea497fe1 3fad8a9c369d30c6 3fcb7438381323c0 3fc225e57c705c94 3fadef8fe0b371e5 3fc08b3e98fbcc12
case float64/2x3x4/1.5/axis-all
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord float 3ff8000000000000
out float64 - : 402199c1da6052fd
case float64/2x3x4/1.5/axis-axis1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord float 3ff8000000000000
out float64 2,4 : 40094c8520a22f4d 40028e27a2acead2 40062098a6452636 3fe48960b3b4a406 400834545a2cc06f 3ff016c1d50da814 4002732c884f9d44 3ff9ed98e6375f37
case float64/2x3x4/1.5/axis-axis-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord float 3ff8000000000000
out float64 2,3 : 400b46b1eda6976e 3ff738e85096f4e8 400b1314ae0b3af6 400395e4d44585d8 4003e3b360272e0c 400471ec52603749
case float64/2x3x4/1.5/axis-axes0+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord float 3ff8000000000000
out float64 3 : 4012b8e7fc06a93b 40096f0b6d477201 4012f32d111707ff
case float64/2x3x4/1.5/axis-axes2+0
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord float 3ff8000000000000
out float64 3 : 4012b8e7fc06a93b 40096f0b6d477202 4012f32d111707ff
case float64/2x3x4/1.5/axis-axes0+1+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord float 3ff8000000000000
out float64 - : 402199c1da6052fd
case float64/2x3x4/1.5/axis-axes-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord float 3ff8000000000000
out float64 2,3 : 400b46b1eda6976e 3ff738e85096f4e8 400b1314ae0b3af6 400395e4d44585d8 4003e3b360272e0c 400471ec52603749
case float64/2x3x4/-2/axis-all
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis none
arg ord int -2
out float64 - : 3fa811cfdad74001
case float64/2x3x4/-2/axis-axis1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int 1
arg ord int -2
out float64 2,4 : 3fe6472933784e14 3fb4f8a3fa3e71a9 3fe43f69de4e996e 3fc1bf164c8a45c2 3fe8bd2ba072ac4b 3fc9818570381ee2 3fcbe8ccfcc585a1 3fb225d0603cf858
case float64/2x3x4/-2/axis-axis-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis int -1
arg ord int -2
out float64 2,3 : 3fc4960721c3dd1e 3fb456e934d24a16 3fd5ec45f4d25fab 3fcb7166a683aa38 3fb210b47c5a9ce6 3fc9f51da99630dd
case float64/2x3x4/-2/axis-axes0+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,2
arg ord int -2
out float64 3 : 3fc077bda6b52a14 3fab0382368251ec 3fc6562e6e05d1d7
case float64/2x3x4/-2/axis-axes2+0
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 2,0
arg ord int -2
out float64 3 : 3fc077bda6b52a15 3fab0382368251ec 3fc6562e6e05d1d7
case float64/2x3x4/-2/axis-axes0+1+2
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints 0,1,2
arg ord int -2
out float64 - : 3fa811cfdad74001
case float64/2x3x4/-2/axis-axes-1
tol 4
in x float64 2,3,4 : bffca778c04905c0 3ff245fefd9ad5c8 3ffe59051523e09a bfc4f4fb7c218e90 bfea8e2611ddea5c 3fb50c88eaddcfc0 bfea6af2a6071144 3fd73f0f1afcc9b0 bffd3e84fd7f17e2 bffbc8a30dffa0b8 bff271ba8a64ff82 3fd7f405e782c6d0 bff148380c60d84a 3fcd13ec315431c0 3ff5bc342d0e2a02 3ff02ccf3174ceac bff61b833ef24c70 bfe32a66558b52d8 3ff7cb1677853c44 3fb23ca9cd26a7a0 3ffd98f18021425a 3fe26a52bb20fb94 3fcc97de410972b0 bff04a8bc92b3210
arg axis ints -1
arg ord int -2
out float64 2,3 : 3fc4960721c3dd1e 3fb456e934d24a16 3fd5ec45f4d25fab 3fcb7166a683aa38 3fb210b47c5a9ce6 3fc9f51da99630dd
case float64/scalar/0/axis-all
tol 0
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord int 0
out float64 - : 3ff0000000000000
case float64/scalar/1/axis-all
tol 0
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord int 1
out float64 - : 3ffa96ad4dee8e36
case float64/scalar/2/axis-all
tol 0
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord int 2
out float64 - : 3ffa96ad4dee8e36
case float64/scalar/inf/axis-all
tol 0
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord float 7ff0000000000000
out float64 - : 3ffa96ad4dee8e36
case float64/scalar/-inf/axis-all
tol 0
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord float fff0000000000000
out float64 - : 3ffa96ad4dee8e36
case float64/scalar/3/axis-all
tol 4
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord int 3
out float64 - : 3ffa96ad4dee8e36
case float64/scalar/0.5/axis-all
tol 4
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord float 3fe0000000000000
out float64 - : 3ffa96ad4dee8e35
case float64/scalar/-1/axis-all
tol 4
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord int -1
out float64 - : 3ffa96ad4dee8e36
case float64/scalar/1.5/axis-all
tol 4
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord float 3ff8000000000000
out float64 - : 3ffa96ad4dee8e36
case float64/scalar/-2/axis-all
tol 4
in x float64 - : bffa96ad4dee8e36
arg axis none
arg ord int -2
out float64 - : 3ffa96ad4dee8e36
case float64/keepdims/axis-all
tol 0
in x float64 2,3,4 : bfece451403343e0 bfed25662ca281f4 3ff4f36bc1fca9bc 3ff57cef5af38a9c bffa809fdab6b8ea 3fe95b9922280bbc 3ff559624d928bda bfd99e9d449d0940 3ff597da1ced49fc 3fc3f400fcfb5690 bff311397999404a 3ff78dfa61e4b0cc bffefdc4216f456a bfea8a946ee8340c 3fe54ab7878d558c bffb68e09239e656 3fc12d0ad7d88060 3ff35d6520c54de4 3fe38709b94fa990 bfd01aec505b6310 bffa41503a2837d6 3ffcf35841e4e724 3fe84b8930068504 bfff5f2297b17202
arg axis none
arg keepdims bool 1
out float64 1,1,1 : 401802b285a915e5
case float64/keepdims/axis-axis1
tol 0
in x float64 2,3,4 : bfece451403343e0 bfed25662ca281f4 3ff4f36bc1fca9bc 3ff57cef5af38a9c bffa809fdab6b8ea 3fe95b9922280bbc 3ff559624d928bda bfd99e9d449d0940 3ff597da1ced49fc 3fc3f400fcfb5690 bff311397999404a 3ff78dfa61e4b0cc bffefdc4216f456a bfea8a946ee8340c 3fe54ab7878d558c bffb68e09239e656 3fc12d0ad7d88060 3ff35d6520c54de4 3fe38709b94fa990 bfd01aec505b6310 bffa41503a2837d6 3ffcf35841e4e724 3fe84b8930068504 bfff5f2297b17202
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 40028e62b802c3cc 3ff37a14fe7cbaf9 4001bc756a1a20bd 4000429ce78fcf2d 40045650339feb24 4002a2e290573b3f 3ff2dfc098aaf395 4004ed319f9fe2fc
case float64/keepdims/axis-axes0+2
tol 0
in x float64 2,3,4 : bfece451403343e0 bfed25662ca281f4 3ff4f36bc1fca9bc 3ff57cef5af38a9c bffa809fdab6b8ea 3fe95b9922280bbc 3ff559624d928bda bfd99e9d449d0940 3ff597da1ced49fc 3fc3f400fcfb5690 bff311397999404a 3ff78dfa61e4b0cc bffefdc4216f456a bfea8a946ee8340c 3fe54ab7878d558c bffb68e09239e656 3fc12d0ad7d88060 3ff35d6520c54de4 3fe38709b94fa990 bfd01aec505b6310 bffa41503a2837d6 3ffcf35841e4e724 3fe84b8930068504 bfff5f2297b17202
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : 400cd28a59564f0b 4005831c6af275d0 400fd1f1f762aede
case int8/7/0/axis-all
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord int 0
out float64 - : 401c000000000000
case int8/7/0/axis-axis0
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord int 0
out float64 - : 401c000000000000
case int8/7/1/axis-all
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord int 1
out float64 - : 407f800000000000
case int8/7/1/axis-axis0
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord int 1
out float64 - : 407f800000000000
case int8/7/2/axis-all
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord int 2
out float64 - : 406ba1852bbc45c3
case int8/7/2/axis-axis0
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord int 2
out float64 - : 406ba1852bbc45c3
case int8/7/inf/axis-all
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord float 7ff0000000000000
out float64 - : 4060000000000000
case int8/7/inf/axis-axis0
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord float 7ff0000000000000
out float64 - : 4060000000000000
case int8/7/-inf/axis-all
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord float fff0000000000000
out float64 - : 4037000000000000
case int8/7/-inf/axis-axis0
tol 0
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord float fff0000000000000
out float64 - : 4037000000000000
case int8/7/3/axis-all
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord int 3
out float64 - : 4065ed1da60ff92f
case int8/7/3/axis-axis0
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord int 3
out float64 - : 4065ed1da60ff92f
case int8/7/0.5/axis-all
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord float 3fe0000000000000
out float64 - : 40a8e9c80501f23f
case int8/7/0.5/axis-axis0
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord float 3fe0000000000000
out float64 - : 40a8e9c80501f23f
case int8/7/-1/axis-all
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord int -1
out float64 - : 401a43948d6d0bf9
case int8/7/-1/axis-axis0
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord int -1
out float64 - : 401a43948d6d0bf9
case int8/7/1.5/axis-all
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord float 3ff8000000000000
out float64 - : 4071e40212198422
case int8/7/1.5/axis-axis0
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord float 3ff8000000000000
out float64 - : 4071e40212198422
case int8/7/-2/axis-all
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis none
arg ord int -2
out float64 - : 402d2427a995edae
case int8/7/-2/axis-axis0
tol 4
in x int8 7 : 127 -128 81 -23 -31 27 87
arg axis int 0
arg ord int -2
out float64 - : 402d2427a995edae
case int8/3x4/0/axis-all
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord int 0
out float64 - : 4028000000000000
case int8/3x4/0/axis-axis0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord int 0
out float64 4 : 4008000000000000 4008000000000000 4008000000000000 4008000000000000
case int8/3x4/0/axis-axis1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord int 0
out float64 3 : 4010000000000000 4010000000000000 4010000000000000
case int8/3x4/0/axis-axes0+1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord int 0
out float64 - : 4028000000000000
case int8/3x4/0/axis-axes1+0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord int 0
out float64 - : 4028000000000000
case int8/3x4/1/axis-all
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord int 1
out float64 - : 4082e80000000000
case int8/3x4/1/axis-axis0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord int 1
out float64 4 : 4067400000000000 4065000000000000 4065e00000000000 4053000000000000
case int8/3x4/1/axis-axis1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord int 1
out float64 3 : 4077600000000000 4064c00000000000 4050400000000000
case int8/3x4/1/axis-axes0+1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord int 1
out float64 - : 4082e80000000000
case int8/3x4/1/axis-axes1+0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord int 1
out float64 - : 4082e80000000000
case int8/3x4/2/axis-all
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord int 2
out float64 - : 406ca884e17bca26
case int8/3x4/2/axis-axis0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord int 2
out float64 4 : 40614e95a91a0dde 40607688ebea4436 405d6ba230a181ca 40477100a945e8e1
case int8/3x4/2/axis-axis1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord int 2
out float64 3 : 4069b22904c69612 40572835e4cec1f1 4044c43d40f2840b
case int8/3x4/2/axis-axes0+1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord int 2
out float64 - : 406ca884e17bca26
case int8/3x4/2/axis-axes1+0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord int 2
out float64 - : 406ca884e17bca26
case int8/3x4/inf/axis-all
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord float 7ff0000000000000
out float64 - : 4060000000000000
case int8/3x4/inf/axis-axis0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord float 7ff0000000000000
out float64 4 : 405fc00000000000 4060000000000000 4058000000000000 4043000000000000
case int8/3x4/inf/axis-axis1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord float 7ff0000000000000
out float64 3 : 4060000000000000 4050c00000000000 4043000000000000
case int8/3x4/inf/axis-axes0+1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord float 7ff0000000000000
out float64 - : 4060000000000000
case int8/3x4/inf/axis-axes1+0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord float 7ff0000000000000
out float64 - : 4060000000000000
case int8/3x4/-inf/axis-all
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord float fff0000000000000
out float64 - : 4010000000000000
case int8/3x4/-inf/axis-axis0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord float fff0000000000000
out float64 4 : 4010000000000000 4026000000000000 4028000000000000 402e000000000000
case int8/3x4/-inf/axis-axis1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord float fff0000000000000
out float64 3 : 4037000000000000 402e000000000000 4010000000000000
case int8/3x4/-inf/axis-axes0+1
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord float fff0000000000000
out float64 - : 4010000000000000
case int8/3x4/-inf/axis-axes1+0
tol 0
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord float fff0000000000000
out float64 - : 4010000000000000
case int8/3x4/3/axis-all
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord int 3
out float64 - : 40663101da840eb4
case int8/3x4/3/axis-axis0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord int 3
out float64 4 : 40604b37e3cf19a5 406010ad42c6e0fe 405a78cc5fe886a1 4044a59fe0617fe0
case int8/3x4/3/axis-axis1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord int 3
out float64 3 : 40656f5c504907cf 4053c65c36766ba9 40435a94687433be
case int8/3x4/3/axis-axes0+1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord int 3
out float64 - : 40663101da840eb4
case int8/3x4/3/axis-axes1+0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord int 3
out float64 - : 40663101da840eb4
case int8/3x4/0.5/axis-all
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord float 3fe0000000000000
out float64 - : 40b726313f39386d
case int8/3x4/0.5/axis-axis0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord float 3fe0000000000000
out float64 4 : 407abe52734de247 407909ec31238d2c 407cbfdd58ca49c7 406b80ca2b291514
case int8/3x4/0.5/axis-axis1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord float 3fe0000000000000
out float64 3 : 4095987ed960d46e 40835009887e2159 406beb6e5c78eeae
case int8/3x4/0.5/axis-axes0+1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord float 3fe0000000000000
out float64 - : 40b726313f39386d
case int8/3x4/0.5/axis-axes1+0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord float 3fe0000000000000
out float64 - : 40b726313f39386d
case int8/3x4/-1/axis-all
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord int -1
out float64 - : 3ff87334500b73c7
case int8/3x4/-1/axis-axis0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord int -1
out float64 4 : 400cfac9ffab0822 401e076fc90672c1 402267476a933a3c 401d4ffdb5e03b88
case int8/3x4/-1/axis-axis1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord int -1
out float64 3 : 402cbe48a09e6364 401dcb2f42a03b01 4001c178fa1c178f
case int8/3x4/-1/axis-axes0+1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord int -1
out float64 - : 3ff87334500b73c7
case int8/3x4/-1/axis-axes1+0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord int -1
out float64 - : 3ff87334500b73c8
case int8/3x4/1.5/axis-all
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord float 3ff8000000000000
out float64 - : 407349957756867b
case int8/3x4/1.5/axis-axis0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord float 3ff8000000000000
out float64 4 : 4062d163159a0e61 406163a838340b70 40609a01a64e502c 404b4386f14a182c
case int8/3x4/1.5/axis-axis1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord float 3ff8000000000000
out float64 3 : 406f2185d9042b23 405bc4855859165c 40476820d7d45d15
case int8/3x4/1.5/axis-axes0+1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord float 3ff8000000000000
out float64 - : 407349957756867b
case int8/3x4/1.5/axis-axes1+0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord float 3ff8000000000000
out float64 - : 407349957756867b
case int8/3x4/-2/axis-all
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis none
arg ord int -2
out float64 - : 400b2af6e06cbe79
case int8/3x4/-2/axis-axis0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 0
arg ord int -2
out float64 4 : 400fe6647d6cf812 402480fd1bb41b96 4027727f8013ba4c 4027dba958bff117
case int8/3x4/-2/axis-axis1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis int 1
arg ord int -2
out float64 3 : 4035b5791aa98a92 40296d50209e3701 400c9238170a10bc
case int8/3x4/-2/axis-axes0+1
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 0,1
arg ord int -2
out float64 - : 400b2af6e06cbe79
case int8/3x4/-2/axis-axes1+0
tol 4
in x int8 3,4 : 127 -128 96 23 55 29 -67 15 4 -11 -12 -38
arg axis ints 1,0
arg ord int -2
out float64 - : 400b2af6e06cbe79
case int8/2x3x4/0/axis-all
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord int 0
out float64 - : 4038000000000000
case int8/2x3x4/0/axis-axis1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord int 0
out float64 2,4 : 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000
case int8/2x3x4/0/axis-axis-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord int 0
out float64 2,3 : 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000
case int8/2x3x4/0/axis-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord int 0
out float64 3 : 4020000000000000 4020000000000000 4020000000000000
case int8/2x3x4/0/axis-axes2+0
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord int 0
out float64 3 : 4020000000000000 4020000000000000 4020000000000000
case int8/2x3x4/0/axis-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord int 0
out float64 - : 4038000000000000
case int8/2x3x4/0/axis-axes-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord int 0
out float64 2,3 : 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000
case int8/2x3x4/1/axis-all
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord int 1
out float64 - : 4094100000000000
case int8/2x3x4/1/axis-axis1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord int 1
out float64 2,4 : 4072900000000000 4073600000000000 4056c00000000000 4060a00000000000 4059800000000000 405e000000000000 4060600000000000 4059000000000000
case int8/2x3x4/1/axis-axis-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord int 1
out float64 2,3 : 4076100000000000 4070b00000000000 406a600000000000 406e800000000000 405ec00000000000 4055800000000000
case int8/2x3x4/1/axis-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord int 1
out float64 3 : 4082a80000000000 4078600000000000 4072900000000000
case int8/2x3x4/1/axis-axes2+0
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord int 1
out float64 3 : 4082a80000000000 4078600000000000 4072900000000000
case int8/2x3x4/1/axis-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord int 1
out float64 - : 4094100000000000
case int8/2x3x4/1/axis-axes-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord int 1
out float64 2,3 : 4076100000000000 4070b00000000000 406a600000000000 406e800000000000 405ec00000000000 4055800000000000
case int8/2x3x4/2/axis-all
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord int 2
out float64 - : 4073e080cc753484
case int8/2x3x4/2/axis-axis1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord int 2
out float64 2,4 : 4065ee0ff5c34a21 4066b32691b126e9 404dd6496668c7bf 405485d9b3a7a4c3 4058459b103c642a 405245b1f5efbe45 4056c86ef6de16b8 404fad95df5c6089
case int8/2x3x4/2/axis-axis-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord int 2
out float64 2,3 : 40685ae926981ebe 40623bf1859245cc 405e6de170006d17 40614a6c27dc5298 4051792339d66cb1 404bb1dc1beda79b
case int8/2x3x4/2/axis-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord int 2
out float64 3 : 406dde64a49a4421 40643817bd78fca3 4060b746530f7311
case int8/2x3x4/2/axis-axes2+0
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord int 2
out float64 3 : 406dde64a49a4421 40643817bd78fca3 4060b746530f7311
case int8/2x3x4/2/axis-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord int 2
out float64 - : 4073e080cc753484
case int8/2x3x4/2/axis-axes-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord int 2
out float64 2,3 : 40685ae926981ebe 40623bf1859245cc 405e6de170006d17 40614a6c27dc5298 4051792339d66cb1 404bb1dc1beda79b
case int8/2x3x4/inf/axis-all
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord float 7ff0000000000000
out float64 - : 4060000000000000
case int8/2x3x4/inf/axis-axis1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord float 7ff0000000000000
out float64 2,4 : 405fc00000000000 4060000000000000 4049000000000000 4050c00000000000 4058400000000000 4049000000000000 4055000000000000 4048800000000000
case int8/2x3x4/inf/axis-axis-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord float 7ff0000000000000
out float64 2,3 : 4060000000000000 4057c00000000000 4055c00000000000 4058400000000000 4048800000000000 4048800000000000
case int8/2x3x4/inf/axis-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord float 7ff0000000000000
out float64 3 : 4060000000000000 4057c00000000000 4055c00000000000
case int8/2x3x4/inf/axis-axes2+0
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord float 7ff0000000000000
out float64 3 : 4060000000000000 4057c00000000000 4055c00000000000
case int8/2x3x4/inf/axis-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord float 7ff0000000000000
out float64 - : 4060000000000000
case int8/2x3x4/inf/axis-axes-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord float 7ff0000000000000
out float64 2,3 : 4060000000000000 4057c00000000000 4055c00000000000 4058400000000000 4048800000000000 4048800000000000
case int8/2x3x4/-inf/axis-all
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord float fff0000000000000
out float64 - : 3ff0000000000000
case int8/2x3x4/-inf/axis-axis1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord float fff0000000000000
out float64 2,4 : 4052c00000000000 4055c00000000000 4024000000000000 403b000000000000 3ff0000000000000 4035000000000000 402e000000000000 402a000000000000
case int8/2x3x4/-inf/axis-axis-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord float fff0000000000000
out float64 2,3 : 403f000000000000 403b000000000000 4024000000000000 402a000000000000 4010000000000000 3ff0000000000000
case int8/2x3x4/-inf/axis-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord float fff0000000000000
out float64 3 : 402a000000000000 4010000000000000 3ff0000000000000
case int8/2x3x4/-inf/axis-axes2+0
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord float fff0000000000000
out float64 3 : 402a000000000000 4010000000000000 3ff0000000000000
case int8/2x3x4/-inf/axis-axes0+1+2
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord float fff0000000000000
out float64 - : 3ff0000000000000
case int8/2x3x4/-inf/axis-axes-1
tol 0
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord float fff0000000000000
out float64 2,3 : 403f000000000000 403b000000000000 4024000000000000 402a000000000000 4010000000000000 3ff0000000000000
case int8/2x3x4/3/axis-all
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord int 3
out float64 - : 406a6c13e97d5849
case int8/2x3x4/3/axis-axis1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord int 3
out float64 2,4 : 4062a9704baeea36 40632e4a503e7617 404ae76f001659da 40521aaa1214ae1c 40584025ba3ec754 404f93fa4912a922 40556b208312e996 404bf3c2ecff8441
case int8/2x3x4/3/axis-axis-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord int 3
out float64 2,3 : 406499b5ac071e02 405ebdfa371eaba0 405a1f155a7aaa56 405d6ff162001364 404d7fae69f36494 404958f8c7a6bc76
case int8/2x3x4/3/axis-axes0+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord int 3
out float64 3 : 4066d9add213ea2e 405fd5a359d3ddf4 405b148da930a3dc
case int8/2x3x4/3/axis-axes2+0
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord int 3
out float64 3 : 4066d9add213ea2e 405fd5a359d3ddf4 405b148da930a3dc
case int8/2x3x4/3/axis-axes0+1+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord int 3
out float64 - : 406a6c13e97d5849
case int8/2x3x4/3/axis-axes-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord int 3
out float64 2,3 : 406499b5ac071e02 405ebdfa371eaba0 405a1f155a7aaa56 405d6ff162001364 404d7fae69f36494 404958f8c7a6bc76
case int8/2x3x4/0.5/axis-all
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord float 3fe0000000000000
out float64 - : 40d9c6442d767dcf
case int8/2x3x4/0.5/axis-axis1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord float 3fe0000000000000
out float64 2,4 : 408b858bbca190f4 408cdb630dcea43b 406f359a309f8453 40781331acb1877a 4064a2fb0f054064 4075bf55ac195be6 4075d80ab41c0db3 407193b53038777c
case int8/2x3x4/0.5/axis-axis-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord float 3fe0000000000000
out float64 2,3 : 4094a14b103c3048 408f85fdeb1237ab 408773d923d76aa1 408b8c446b34b3c9 407b186744525617 4070ec9118150bb0
case int8/2x3x4/0.5/axis-axes0+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord float 3fe0000000000000
out float64 3 : 40b1078c91426f74 40a599bfeb0e61b7 409e0b744004a7c0
case int8/2x3x4/0.5/axis-axes2+0
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord float 3fe0000000000000
out float64 3 : 40b1078c91426f77 40a599bfeb0e61b7 409e0b744004a7be
case int8/2x3x4/0.5/axis-axes0+1+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord float 3fe0000000000000
out float64 - : 40d9c6442d767dcf
case int8/2x3x4/0.5/axis-axes-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord float 3fe0000000000000
out float64 2,3 : 4094a14b103c3048 408f85fdeb1237ab 408773d923d76aa1 408b8c446b34b3c9 407b186744525617 4070ec9118150bb0
case int8/2x3x4/-1/axis-all
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord int -1
out float64 - : 3fe1153002567373
case int8/2x3x4/-1/axis-axis1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord int -1
out float64 2,4 : 403f832481fbcf53 4040c28a75a1362d 401a456c797dd49b 4029c5a5620d2f8d 3fe963fde7eb0f2f 4026b8622071f422 4022361d2361d236 40202cd1ba08b970
case int8/2x3x4/-1/axis-axis-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord int -1
out float64 2,3 : 402fcfcb7877ee64 40299c90add1bbc0 401a9567f247e7b0 4020c991b4242fe9 40086465f866e9dd 3fec33917f14424d
case int8/2x3x4/-1/axis-axes0+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord int -1
out float64 3 : 4015fa27b19f6791 4003b38b6d5e4599 3fe8e64a8ecc8253
case int8/2x3x4/-1/axis-axes2+0
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord int -1
out float64 3 : 4015fa27b19f6791 4003b38b6d5e4599 3fe8e64a8ecc8252
case int8/2x3x4/-1/axis-axes0+1+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord int -1
out float64 - : 3fe1153002567373
case int8/2x3x4/-1/axis-axes-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord int -1
out float64 2,3 : 402fcfcb7877ee64 40299c90add1bbc0 401a9567f247e7b0 4020c991b4242fe9 40086465f866e9dd 3fec33917f14424d
case int8/2x3x4/1.5/axis-all
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord float 3ff8000000000000
out float64 - : 407f0c7ecd258d47
case int8/2x3x4/1.5/axis-axis1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord float 3ff8000000000000
out float64 2,4 : 406a0a25ec30b010 406b100552b22a27 4050f0a4851fdeea 4057dba721d96a89 405866eda7038683 40556a2733e18391 4059264957600f25 405242090d504380
case int8/2x3x4/1.5/axis-axis-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord float 3ff8000000000000
out float64 2,3 : 406d5d1730209a45 4066116994932cf5 40620e874ce34f9e 4064aa3fbc5fa83b 4054ef339195282a 404f6d847b56eb94
case int8/2x3x4/1.5/axis-axes0+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord float 3ff8000000000000
out float64 3 : 40740102b1fc50fb 406aa4eea6fdddcc 40655d608738831a
case int8/2x3x4/1.5/axis-axes2+0
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord float 3ff8000000000000
out float64 3 : 40740102b1fc50fb 406aa4eea6fdddcc 40655d608738831a
case int8/2x3x4/1.5/axis-axes0+1+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord float 3ff8000000000000
out float64 - : 407f0c7ecd258d47
case int8/2x3x4/1.5/axis-axes-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord float 3ff8000000000000
out float64 2,3 : 406d5d1730209a45 4066116994932cf5 40620e874ce34f9e 4064aa3fbc5fa83b 4054ef339195282a 404f6d847b56eb94
case int8/2x3x4/-2/axis-all
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis none
arg ord int -2
out float64 - : 3fee9d13b1d8fded
case int8/2x3x4/-2/axis-axis1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int 1
arg ord int -2
out float64 2,4 : 404ab436c11c0c89 404cadd4b1ff287c 4022b2ce8253c521 403512976ad257b8 3fef0b02890f821b 403201c1e8b4a1b7 402ad0c4fd495c30 4027dc2960f085c7
case int8/2x3x4/-2/axis-axis-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis int -1
arg ord int -2
out float64 2,3 : 403adb66d480b1ba 403665e055bf3eda 402318fce123794e 4028aefb8c37389d 400f7aa5de8f18e9 3fefe2f4f0f9e50f
case int8/2x3x4/-2/axis-axes0+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,2
arg ord int -2
out float64 3 : 40266dbf5aa2915c 400f01183ebd6e87 3fefb6decef4a81d
case int8/2x3x4/-2/axis-axes2+0
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 2,0
arg ord int -2
out float64 3 : 40266dbf5aa2915c 400f01183ebd6e87 3fefb6decef4a81d
case int8/2x3x4/-2/axis-axes0+1+2
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints 0,1,2
arg ord int -2
out float64 - : 3fee9d13b1d8fded
case int8/2x3x4/-2/axis-axes-1
tol 4
in x int8 2,3,4 : 127 -128 31 -67 -95 95 50 27 75 -87 -10 -39 97 -50 84 13 4 49 32 38 1 -21 -15 -49
arg axis ints -1
arg ord int -2
out float64 2,3 : 403adb66d480b1ba 403665e055bf3eda 402318fce123794e 4028aefb8c37389d 400f7aa5de8f18e9 3fefe2f4f0f9e50f
case int8/scalar/0/axis-all
tol 0
in x int8 - : 127
arg axis none
arg ord int 0
out float64 - : 3ff0000000000000
case int8/scalar/1/axis-all
tol 0
in x int8 - : 127
arg axis none
arg ord int 1
out float64 - : 405fc00000000000
case int8/scalar/2/axis-all
tol 0
in x int8 - : 127
arg axis none
arg ord int 2
out float64 - : 405fc00000000000
case int8/scalar/inf/axis-all
tol 0
in x int8 - : 127
arg axis none
arg ord float 7ff0000000000000
out float64 - : 405fc00000000000
case int8/scalar/-inf/axis-all
tol 0
in x int8 - : 127
arg axis none
arg ord float fff0000000000000
out float64 - : 405fc00000000000
case int8/scalar/3/axis-all
tol 4
in x int8 - : 127
arg axis none
arg ord int 3
out float64 - : 405fbffffffffffe
case int8/scalar/0.5/axis-all
tol 4
in x int8 - : 127
arg axis none
arg ord float 3fe0000000000000
out float64 - : 405fbfffffffffff
case int8/scalar/-1/axis-all
tol 4
in x int8 - : 127
arg axis none
arg ord int -1
out float64 - : 405fc00000000000
case int8/scalar/1.5/axis-all
tol 4
in x int8 - : 127
arg axis none
arg ord float 3ff8000000000000
out float64 - : 405fbffffffffffe
case int8/scalar/-2/axis-all
tol 4
in x int8 - : 127
arg axis none
arg ord int -2
out float64 - : 405fc00000000001
case int8/keepdims/axis-all
tol 0
in x int8 2,3,4 : 127 -128 -60 65 67 62 -71 50 32 -21 -33 32 1 -15 -78 2 -36 58 24 58 36 68 88 -68
arg axis none
arg keepdims bool 1
out float64 1,1,1 : 40730f2264b9c586
case int8/keepdims/axis-axis1
tol 0
in x int8 2,3,4 : 127 -128 -60 65 67 62 -71 50 32 -21 -33 32 1 -15 -78 2 -36 58 24 58 36 68 88 -68
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 4062639728cf8263 4061f88cae27a75a 4058a9024026d395 405601d16122dcf7 404975f3fb469bfa 4056a809e3097ec4 405e01110c367b85 405659789c98f706
case int8/keepdims/axis-axes0+2
tol 0
in x int8 2,3,4 : 127 -128 -60 65 67 62 -71 50 32 -21 -33 32 1 -15 -78 2 -36 58 24 58 36 68 88 -68
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : 406affb425827c72 40638e22432e628c 40627be3de287b77
case uint8/7/0/axis-all
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord int 0
out float64 - : 4018000000000000
case uint8/7/0/axis-axis0
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord int 0
out float64 - : 4018000000000000
case uint8/7/1/axis-all
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord int 1
out float64 - : 407ca00000000000
case uint8/7/1/axis-axis0
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord int 1
out float64 - : 407ca00000000000
case uint8/7/2/axis-all
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord int 2
out float64 - : 407159169152913f
case uint8/7/2/axis-axis0
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord int 2
out float64 - : 407159169152913f
case uint8/7/inf/axis-all
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord float 7ff0000000000000
out float64 - : 406fe00000000000
case uint8/7/inf/axis-axis0
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord float 7ff0000000000000
out float64 - : 406fe00000000000
case uint8/7/-inf/axis-all
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord float fff0000000000000
out float64 - : 0000000000000000
case uint8/7/-inf/axis-axis0
tol 0
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord float fff0000000000000
out float64 - : 0000000000000000
case uint8/7/3/axis-all
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord int 3
out float64 - : 407034c3763c995a
case uint8/7/3/axis-axis0
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord int 3
out float64 - : 407034c3763c995a
case uint8/7/0.5/axis-all
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord float 3fe0000000000000
out float64 - : 40a06b7389e9a186
case uint8/7/0.5/axis-axis0
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord float 3fe0000000000000
out float64 - : 40a06b7389e9a186
case uint8/7/-1/axis-all
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord int -1
out float64 - : 0000000000000000
case uint8/7/-1/axis-axis0
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord int -1
out float64 - : 0000000000000000
case uint8/7/1.5/axis-all
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord float 3ff8000000000000
out float64 - : 4073acc6eacce414
case uint8/7/1.5/axis-axis0
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord float 3ff8000000000000
out float64 - : 4073acc6eacce414
case uint8/7/-2/axis-all
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis none
arg ord int -2
out float64 - : 0000000000000000
case uint8/7/-2/axis-axis0
tol 4
in x uint8 7 : 255 0 38 51 87 9 18
arg axis int 0
arg ord int -2
out float64 - : 0000000000000000
case uint8/3x4/0/axis-all
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord int 0
out float64 - : 4024000000000000
case uint8/3x4/0/axis-axis0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord int 0
out float64 4 : 4008000000000000 4000000000000000 4008000000000000 4000000000000000
case uint8/3x4/0/axis-axis1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord int 0
out float64 3 : 4008000000000000 4010000000000000 4008000000000000
case uint8/3x4/0/axis-axes0+1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord int 0
out float64 - : 4024000000000000
case uint8/3x4/0/axis-axes1+0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord int 0
out float64 - : 4024000000000000
case uint8/3x4/1/axis-all
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord int 1
out float64 - : 4082400000000000
case uint8/3x4/1/axis-axis0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord int 1
out float64 4 : 4076700000000000 4053000000000000 405f800000000000 4037000000000000
case uint8/3x4/1/axis-axis1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord int 1
out float64 3 : 4072500000000000 406ce00000000000 404e000000000000
case uint8/3x4/1/axis-axes0+1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord int 1
out float64 - : 4082400000000000
case uint8/3x4/1/axis-axes1+0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord int 1
out float64 - : 4082400000000000
case uint8/3x4/2/axis-all
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord int 2
out float64 - : 4072171bd53d9019
case uint8/3x4/2/axis-axis0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord int 2
out float64 4 : 4070c547c3c4a936 4050e6837bcff323 4054cfc8a5c43b10 4030a4b06be193b9
case uint8/3x4/2/axis-axis1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord int 2
out float64 3 : 40700825ecdc9f19 40601a4a666c9491 40429d508edf5881
case uint8/3x4/2/axis-axes0+1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord int 2
out float64 - : 4072171bd53d9019
case uint8/3x4/2/axis-axes1+0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord int 2
out float64 - : 4072171bd53d9019
case uint8/3x4/inf/axis-all
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord float 7ff0000000000000
out float64 - : 406fe00000000000
case uint8/3x4/inf/axis-axis0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord float 7ff0000000000000
out float64 4 : 406fe00000000000 4050c00000000000 4052c00000000000 402c000000000000
case uint8/3x4/inf/axis-axis1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord float 7ff0000000000000
out float64 3 : 406fe00000000000 4054000000000000 403b000000000000
case uint8/3x4/inf/axis-axes0+1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord float 7ff0000000000000
out float64 - : 406fe00000000000
case uint8/3x4/inf/axis-axes1+0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord float 7ff0000000000000
out float64 - : 406fe00000000000
case uint8/3x4/-inf/axis-all
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord float fff0000000000000
out float64 - : 0000000000000000
case uint8/3x4/-inf/axis-axis0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord float fff0000000000000
out float64 4 : 4038000000000000 0000000000000000 4038000000000000 0000000000000000
case uint8/3x4/-inf/axis-axis1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord float fff0000000000000
out float64 3 : 0000000000000000 4022000000000000 0000000000000000
case uint8/3x4/-inf/axis-axes0+1
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord float fff0000000000000
out float64 - : 0000000000000000
case uint8/3x4/-inf/axis-axes1+0
tol 0
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord float fff0000000000000
out float64 - : 0000000000000000
case uint8/3x4/3/axis-all
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord int 3
out float64 - : 407056e02990edcb
case uint8/3x4/3/axis-axis0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord int 3
out float64 4 : 40701aae0f82eedd 4050c3763039bee5 40533bdae5698567 402e49a07050535c
case uint8/3x4/3/axis-axis1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord int 3
out float64 3 : 406fe2b786d77390 405ad32eec3acecf 40403c467bb0c554
case uint8/3x4/3/axis-axes0+1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord int 3
out float64 - : 407056e02990edcb
case uint8/3x4/3/axis-axes1+0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord int 3
out float64 - : 407056e02990edcb
case uint8/3x4/0.5/axis-all
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord float 3fe0000000000000
out float64 - : 40b14580368ee00e
case uint8/3x4/0.5/axis-axis0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord float 3fe0000000000000
out float64 4 : 408bc6076191bd13 405f472ceb3c1f69 4075fc3b666fb66d 4046b997c68717ba
case uint8/3x4/0.5/axis-axis1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord float 3fe0000000000000
out float64 3 : 4082ecf69d525add 4089e6db5fff8fe6 40656f707941e9d2
case uint8/3x4/0.5/axis-axes0+1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord float 3fe0000000000000
out float64 - : 40b14580368ee00e
case uint8/3x4/0.5/axis-axes1+0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord float 3fe0000000000000
out float64 - : 40b14580368ee00e
case uint8/3x4/-1/axis-all
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord int -1
out float64 - : 0000000000000000
case uint8/3x4/-1/axis-axis0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord int -1
out float64 4 : 40313716aefcc26e 0000000000000000 4025bafa558149a9 0000000000000000
case uint8/3x4/-1/axis-axis1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord int -1
out float64 3 : 0000000000000000 401a569dedc27c78 0000000000000000
case uint8/3x4/-1/axis-axes0+1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord int -1
out float64 - : 0000000000000000
case uint8/3x4/-1/axis-axes1+0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord int -1
out float64 - : 0000000000000000
case uint8/3x4/1.5/axis-all
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord float 3ff8000000000000
out float64 - : 4075b1f8242b450b
case uint8/3x4/1.5/axis-axis0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord float 3ff8000000000000
out float64 4 : 40720b113ef89d6c 40514b9be3b1dc3c 40576e80a8093cfa 403278867699056d
case uint8/3x4/1.5/axis-axis1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord float 3ff8000000000000
out float64 3 : 407060c098227ea4 40637265178ea43c 4045a5b263554d49
case uint8/3x4/1.5/axis-axes0+1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord float 3ff8000000000000
out float64 - : 4075b1f8242b450b
case uint8/3x4/1.5/axis-axes1+0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord float 3ff8000000000000
out float64 - : 4075b1f8242b450b
case uint8/3x4/-2/axis-all
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis none
arg ord int -2
out float64 - : 0000000000000000
case uint8/3x4/-2/axis-axis0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 0
arg ord int -2
out float64 4 : 4036e51df65d614f 0000000000000000 4031721f3408c0af 0000000000000000
case uint8/3x4/-2/axis-axis1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis int 1
arg ord int -2
out float64 3 : 0000000000000000 40219b79fc98e4ee 0000000000000000
case uint8/3x4/-2/axis-axes0+1
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 0,1
arg ord int -2
out float64 - : 0000000000000000
case uint8/3x4/-2/axis-axes1+0
tol 4
in x uint8 3,4 : 255 0 24 14 80 67 75 9 24 9 27 0
arg axis ints 1,0
arg ord int -2
out float64 - : 0000000000000000
case uint8/2x3x4/0/axis-all
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord int 0
out float64 - : 4037000000000000
case uint8/2x3x4/0/axis-axis1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord int 0
out float64 2,4 : 4008000000000000 4000000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000
case uint8/2x3x4/0/axis-axis-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord int 0
out float64 2,3 : 4008000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000
case uint8/2x3x4/0/axis-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord int 0
out float64 3 : 401c000000000000 4020000000000000 4020000000000000
case uint8/2x3x4/0/axis-axes2+0
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord int 0
out float64 3 : 401c000000000000 4020000000000000 4020000000000000
case uint8/2x3x4/0/axis-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord int 0
out float64 - : 4037000000000000
case uint8/2x3x4/0/axis-axes-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord int 0
out float64 2,3 : 4008000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000 4010000000000000
case uint8/2x3x4/1/axis-all
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord int 1
out float64 - : 4095480000000000
case uint8/2x3x4/1/axis-axis1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord int 1
out float64 2,4 : 4078c00000000000 4047000000000000 404c800000000000 4067200000000000 4066800000000000 4067800000000000 405cc00000000000 4068600000000000
case uint8/2x3x4/1/axis-axis-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord int 1
out float64 2,3 : 4077300000000000 405bc00000000000 4069400000000000 4068e00000000000 4071c00000000000 4068600000000000
case uint8/2x3x4/1/axis-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord int 1
out float64 3 : 4081d00000000000 4078b00000000000 4078d00000000000
case uint8/2x3x4/1/axis-axes2+0
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord int 1
out float64 3 : 4081d00000000000 4078b00000000000 4078d00000000000
case uint8/2x3x4/1/axis-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord int 1
out float64 - : 4095480000000000
case uint8/2x3x4/1/axis-axes-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord int 1
out float64 2,3 : 4077300000000000 405bc00000000000 4069400000000000 4068e00000000000 4071c00000000000 4068600000000000
case uint8/2x3x4/2/axis-all
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord int 2
out float64 - : 40775f45ce8ecdfd
case uint8/2x3x4/2/axis-axis1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord int 2
out float64 2,4 : 4071354326999f59 404605d0af9d3a44 4040a2c419c92f0e 405c68aa187bd633 405bfdb6c3899e3a 406087822b9e7467 4051daf656cc4512 405c73eb799318c0
case uint8/2x3x4/2/axis-axis-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord int 2
out float64 2,3 : 4071066fb9044a08 4050e05b04bae498 405c82ce7553d18b 405cd2e5c128ae3e 4062898104aa8c7e 405c463a375da302
case uint8/2x3x4/2/axis-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord int 2
out float64 3 : 40727cc171fbc05f 40645e0954258907 406413a988ef5c14
case uint8/2x3x4/2/axis-axes2+0
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord int 2
out float64 3 : 40727cc171fbc05f 40645e0954258907 406413a988ef5c14
case uint8/2x3x4/2/axis-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord int 2
out float64 - : 40775f45ce8ecdfd
case uint8/2x3x4/2/axis-axes-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord int 2
out float64 2,3 : 4071066fb9044a08 4050e05b04bae498 405c82ce7553d18b 405cd2e5c128ae3e 4062898104aa8c7e 405c463a375da302
case uint8/2x3x4/inf/axis-all
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord float 7ff0000000000000
out float64 - : 406fe00000000000
case uint8/2x3x4/inf/axis-axis1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord float 7ff0000000000000
out float64 2,4 : 406fe00000000000 4046000000000000 4037000000000000 4057400000000000 4053800000000000 4057800000000000 404d000000000000 4053800000000000
case uint8/2x3x4/inf/axis-axis-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord float 7ff0000000000000
out float64 2,3 : 406fe00000000000 4049000000000000 4056c00000000000 4053800000000000 4057800000000000 4057400000000000
case uint8/2x3x4/inf/axis-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord float 7ff0000000000000
out float64 3 : 406fe00000000000 4057800000000000 4057400000000000
case uint8/2x3x4/inf/axis-axes2+0
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord float 7ff0000000000000
out float64 3 : 406fe00000000000 4057800000000000 4057400000000000
case uint8/2x3x4/inf/axis-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord float 7ff0000000000000
out float64 - : 406fe00000000000
case uint8/2x3x4/inf/axis-axes-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord float 7ff0000000000000
out float64 2,3 : 406fe00000000000 4049000000000000 4056c00000000000 4053800000000000 4057800000000000 4057400000000000
case uint8/2x3x4/-inf/axis-all
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord float fff0000000000000
out float64 - : 0000000000000000
case uint8/2x3x4/-inf/axis-axis1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord float fff0000000000000
out float64 2,4 : 4049000000000000 0000000000000000 4031000000000000 4045000000000000 403a000000000000 3ff0000000000000 4035000000000000 404b800000000000
case uint8/2x3x4/-inf/axis-axis-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord float fff0000000000000
out float64 2,3 : 0000000000000000 4000000000000000 4031000000000000 3ff0000000000000 4042000000000000 4035000000000000
case uint8/2x3x4/-inf/axis-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord float fff0000000000000
out float64 3 : 0000000000000000 4000000000000000 4031000000000000
case uint8/2x3x4/-inf/axis-axes2+0
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord float fff0000000000000
out float64 3 : 0000000000000000 4000000000000000 4031000000000000
case uint8/2x3x4/-inf/axis-axes0+1+2
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord float fff0000000000000
out float64 - : 0000000000000000
case uint8/2x3x4/-inf/axis-axes-1
tol 0
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord float fff0000000000000
out float64 2,3 : 0000000000000000 4000000000000000 4031000000000000 3ff0000000000000 4042000000000000 4035000000000000
case uint8/2x3x4/3/axis-all
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord int 3
out float64 - : 407195520f95e2b9
case uint8/2x3x4/3/axis-axis1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord int 3
out float64 2,4 : 407036d2da01ea90 4046002d2231dd16 403c0475b615a483 4059075745e01ac6 40586982d21d8a32 405d7395ae931445 404f8a8aedbd1057 4057f34945063638
case uint8/2x3x4/3/axis-axis-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord int 3
out float64 2,3 : 407031e6a1eda261 404d6f2ba03b23b4 4058bc72a93ff644 4058355ee5cc176d 405e5be2c9f40c57 4058facf45c74a26
case uint8/2x3x4/3/axis-axes0+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord int 3
out float64 3 : 407078ce51d6fb1e 405f787825e184bd 405f51dcc2307380
case uint8/2x3x4/3/axis-axes2+0
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord int 3
out float64 3 : 407078ce51d6fb1e 405f787825e184bd 405f51dcc2307380
case uint8/2x3x4/3/axis-axes0+1+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord int 3
out float64 - : 407195520f95e2b9
case uint8/2x3x4/3/axis-axes-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord int 3
out float64 2,3 : 407031e6a1eda261 404d6f2ba03b23b4 4058bc72a93ff644 4058355ee5cc176d 405e5be2c9f40c57 4058facf45c74a26
case uint8/2x3x4/0.5/axis-all
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord float 3fe0000000000000
out float64 - : 40d9aef181c0fa85
case uint8/2x3x4/0.5/axis-axis1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord float 3fe0000000000000
out float64 2,4 : 4090959c973255ab 405030bf165515aa 406543094138dc91 4080d03c11ca0102 408007aa2f07de77 4079dace38cc577d 4074b2e0ddda9475 40822ef455171007
case uint8/2x3x4/0.5/axis-axis-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord float 3fe0000000000000
out float64 2,3 : 408ce54514c93067 4076c65115e79e72 4087678a5f86e288 40840971a044b86e 409144e5fe949bd7 408658d6bc73356e
case uint8/2x3x4/0.5/axis-axes0+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord float 3fe0000000000000
out float64 3 : 40a8439bcf5f6a5a 40a565b46c387c02 40a6df6851415dcc
case uint8/2x3x4/0.5/axis-axes2+0
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord float 3fe0000000000000
out float64 3 : 40a8439bcf5f6a5a 40a565b46c387c02 40a6df6851415dcc
case uint8/2x3x4/0.5/axis-axes0+1+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord float 3fe0000000000000
out float64 - : 40d9aef181c0fa85
case uint8/2x3x4/0.5/axis-axes-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord float 3fe0000000000000
out float64 2,3 : 408ce54514c93067 4076c65115e79e72 4087678a5f86e288 40840971a044b86e 409144e5fe949bd7 408658d6bc73356e
case uint8/2x3x4/-1/axis-all
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord int -1
out float64 - : 0000000000000000
case uint8/2x3x4/-1/axis-axis1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord int -1
out float64 2,4 : 403ca5054701ed7b 0000000000000000 4018d34d34d34d35 403253e45306eb3e 402f0961d7ca632f 3fef546f5b50e13c 402596e09d4e4656 403537a0979b5d48
case uint8/2x3x4/-1/axis-axis-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord int -1
out float64 2,3 : 0000000000000000 3ffa8cd6da3b5a75 4021c58045fb4c1c 3fee964f8ab1a094 402f0efdde841c02 40216396f61bd363
case uint8/2x3x4/-1/axis-axes0+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord int -1
out float64 3 : 0000000000000000 3ff7fcad0fe13a21 401194034a64b6a3
case uint8/2x3x4/-1/axis-axes2+0
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord int -1
out float64 3 : 0000000000000000 3ff7fcad0fe13a22 401194034a64b6a3
case uint8/2x3x4/-1/axis-axes0+1+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord int -1
out float64 - : 0000000000000000
case uint8/2x3x4/-1/axis-axes-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord int -1
out float64 2,3 : 0000000000000000 3ffa8cd6da3b5a75 4021c58045fb4c1c 3fee964f8ab1a094 402f0efdde841c02 40216396f61bd363
case uint8/2x3x4/1.5/axis-all
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord float 3ff8000000000000
out float64 - : 4081459046856832
case uint8/2x3x4/1.5/axis-axis1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord float 3ff8000000000000
out float64 2,4 : 4072fbdd1fb57a92 40462453e69f8d9a 4043de50978deca5 40608b34f43434c7 40604352baa2898f 40628f49f0ba4aac 4054b59ca0e6c24c 4060fe0e871d6e66
case uint8/2x3x4/1.5/axis-axis-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord float 3ff8000000000000
out float64 2,3 : 407277b1ef926b48 4053af2d44c519c9 4060fb9008e9b7fa 40613d8b3f34002a 4066e511ef3c520e 40609f7f49a5e34d
case uint8/2x3x4/1.5/axis-axes0+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord float 3ff8000000000000
out float64 3 : 407635cde748cfc4 406b043d32ff00a9 406aac72d92ce639
case uint8/2x3x4/1.5/axis-axes2+0
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord float 3ff8000000000000
out float64 3 : 407635cde748cfc4 406b043d32ff00a9 406aac72d92ce639
case uint8/2x3x4/1.5/axis-axes0+1+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord float 3ff8000000000000
out float64 - : 4081459046856832
case uint8/2x3x4/1.5/axis-axes-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord float 3ff8000000000000
out float64 2,3 : 407277b1ef926b48 4053af2d44c519c9 4060fb9008e9b7fa 40613d8b3f34002a 4066e511ef3c520e 40609f7f49a5e34d
case uint8/2x3x4/-2/axis-all
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis none
arg ord int -2
out float64 - : 0000000000000000
case uint8/2x3x4/-2/axis-axis1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int 1
arg ord int -2
out float64 2,4 : 4045980d194c0445 0000000000000000 40254e99a3c668f8 403e64c83edf2aff 40377609dec96b7c 3fefff1022331fb6 40314ffb93b77c3d 4042321ec09b34a5
case uint8/2x3x4/-2/axis-axis-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis int -1
arg ord int -2
out float64 2,3 : 0000000000000000 3fffb86a6c8638ff 402dd29219521f75 3feffd0b92721407 403c9a6ff936daa6 402ee2dd4edf95d3
case uint8/2x3x4/-2/axis-axes0+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,2
arg ord int -2
out float64 3 : 0000000000000000 3fffa4fafa099ca4 402574328f3b70c2
case uint8/2x3x4/-2/axis-axes2+0
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 2,0
arg ord int -2
out float64 3 : 0000000000000000 3fffa4fafa099ca4 402574328f3b70c3
case uint8/2x3x4/-2/axis-axes0+1+2
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints 0,1,2
arg ord int -2
out float64 - : 0000000000000000
case uint8/2x3x4/-2/axis-axes-1
tol 4
in x uint8 2,3,4 : 255 0 23 93 50 2 17 42 91 44 17 50 78 1 58 62 76 94 36 78 26 93 21 55
arg axis ints -1
arg ord int -2
out float64 2,3 : 0000000000000000 3fffb86a6c8638ff 402dd29219521f75 3feffd0b92721407 403c9a6ff936daa6 402ee2dd4edf95d3
case uint8/scalar/0/axis-all
tol 0
in x uint8 - : 255
arg axis none
arg ord int 0
out float64 - : 3ff0000000000000
case uint8/scalar/1/axis-all
tol 0
in x uint8 - : 255
arg axis none
arg ord int 1
out float64 - : 406fe00000000000
case uint8/scalar/2/axis-all
tol 0
in x uint8 - : 255
arg axis none
arg ord int 2
out float64 - : 406fe00000000000
case uint8/scalar/inf/axis-all
tol 0
in x uint8 - : 255
arg axis none
arg ord float 7ff0000000000000
out float64 - : 406fe00000000000
case uint8/scalar/-inf/axis-all
tol 0
in x uint8 - : 255
arg axis none
arg ord float fff0000000000000
out float64 - : 406fe00000000000
case uint8/scalar/3/axis-all
tol 4
in x uint8 - : 255
arg axis none
arg ord int 3
out float64 - : 406fdffffffffffd
case uint8/scalar/0.5/axis-all
tol 4
in x uint8 - : 255
arg axis none
arg ord float 3fe0000000000000
out float64 - : 406fdfffffffffff
case uint8/scalar/-1/axis-all
tol 4
in x uint8 - : 255
arg axis none
arg ord int -1
out float64 - : 406fe00000000000
case uint8/scalar/1.5/axis-all
tol 4
in x uint8 - : 255
arg axis none
arg ord float 3ff8000000000000
out float64 - : 406fdffffffffffd
case uint8/scalar/-2/axis-all
tol 4
in x uint8 - : 255
arg axis none
arg ord int -2
out float64 - : 406fe00000000000
case uint8/keepdims/axis-all
tol 0
in x uint8 2,3,4 : 255 0 99 49 24 25 31 66 13 32 71 39 42 76 60 96 58 77 4 2 45 16 69 10
arg axis none
arg keepdims bool 1
out float64 1,1,1 : 40766348b292da18
case uint8/keepdims/axis-axis1
tol 0
in x uint8 2,3,4 : 255 0 99 49 24 25 31 66 13 32 71 39 42 76 60 96 58 77 4 2 45 16 69 10
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 4070074e54fb12fe 40444dcf0b7daba0 405f6d705f712116 4056bef1e8dbac9a 405524d3850b0e10 405b577263cc1d8b 4056e1a9351bf2ac 40582291c518c2f8
case uint8/keepdims/axis-axes0+2
tol 0
in x uint8 2,3,4 : 255 0 99 49 24 25 31 66 13 32 71 39 42 76 60 96 58 77 4 2 45 16 69 10
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : 4073861fdbd6d848 405f749035a5c3a1 405e8368ba3e13b3
case bool/7/0/axis-all
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord int 0
out float64 - : 4014000000000000
case bool/7/0/axis-axis0
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord int 0
out float64 - : 4014000000000000
case bool/7/1/axis-all
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord int 1
out float64 - : 4014000000000000
case bool/7/1/axis-axis0
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord int 1
out float64 - : 4014000000000000
case bool/7/2/axis-all
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord int 2
out float64 - : 4001e3779b97f4a8
case bool/7/2/axis-axis0
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord int 2
out float64 - : 4001e3779b97f4a8
case bool/7/inf/axis-all
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord float 7ff0000000000000
out float64 - : 3ff0000000000000
case bool/7/inf/axis-axis0
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord float 7ff0000000000000
out float64 - : 3ff0000000000000
case bool/7/-inf/axis-all
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord float fff0000000000000
out float64 - : 0000000000000000
case bool/7/-inf/axis-axis0
tol 0
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord float fff0000000000000
out float64 - : 0000000000000000
case bool/7/3/axis-all
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord int 3
out float64 - : 3ffb5c0fbcfec4d3
case bool/7/3/axis-axis0
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord int 3
out float64 - : 3ffb5c0fbcfec4d3
case bool/7/0.5/axis-all
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord float 3fe0000000000000
out float64 - : 4039000000000000
case bool/7/0.5/axis-axis0
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord float 3fe0000000000000
out float64 - : 4039000000000000
case bool/7/-1/axis-all
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord int -1
out float64 - : 0000000000000000
case bool/7/-1/axis-axis0
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord int -1
out float64 - : 0000000000000000
case bool/7/1.5/axis-all
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord float 3ff8000000000000
out float64 - : 400764636974629c
case bool/7/1.5/axis-axis0
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord float 3ff8000000000000
out float64 - : 400764636974629c
case bool/7/-2/axis-all
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis none
arg ord int -2
out float64 - : 0000000000000000
case bool/7/-2/axis-axis0
tol 4
in x bool 7 : 1 1 0 0 1 1 1
arg axis int 0
arg ord int -2
out float64 - : 0000000000000000
case bool/3x4/0/axis-all
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord int 0
out float64 - : 4014000000000000
case bool/3x4/0/axis-axis0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord int 0
out float64 4 : 3ff0000000000000 4008000000000000 0000000000000000 3ff0000000000000
case bool/3x4/0/axis-axis1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord int 0
out float64 3 : 4008000000000000 3ff0000000000000 3ff0000000000000
case bool/3x4/0/axis-axes0+1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord int 0
out float64 - : 4014000000000000
case bool/3x4/0/axis-axes1+0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord int 0
out float64 - : 4014000000000000
case bool/3x4/1/axis-all
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord int 1
out float64 - : 4014000000000000
case bool/3x4/1/axis-axis0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord int 1
out float64 4 : 3ff0000000000000 4008000000000000 0000000000000000 3ff0000000000000
case bool/3x4/1/axis-axis1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord int 1
out float64 3 : 4008000000000000 3ff0000000000000 3ff0000000000000
case bool/3x4/1/axis-axes0+1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord int 1
out float64 - : 4014000000000000
case bool/3x4/1/axis-axes1+0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord int 1
out float64 - : 4014000000000000
case bool/3x4/2/axis-all
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord int 2
out float64 - : 4001e3779b97f4a8
case bool/3x4/2/axis-axis0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord int 2
out float64 4 : 3ff0000000000000 3ffbb67ae8584caa 0000000000000000 3ff0000000000000
case bool/3x4/2/axis-axis1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord int 2
out float64 3 : 3ffbb67ae8584caa 3ff0000000000000 3ff0000000000000
case bool/3x4/2/axis-axes0+1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord int 2
out float64 - : 4001e3779b97f4a8
case bool/3x4/2/axis-axes1+0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord int 2
out float64 - : 4001e3779b97f4a8
case bool/3x4/inf/axis-all
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord float 7ff0000000000000
out float64 - : 3ff0000000000000
case bool/3x4/inf/axis-axis0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord float 7ff0000000000000
out float64 4 : 3ff0000000000000 3ff0000000000000 0000000000000000 3ff0000000000000
case bool/3x4/inf/axis-axis1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord float 7ff0000000000000
out float64 3 : 3ff0000000000000 3ff0000000000000 3ff0000000000000
case bool/3x4/inf/axis-axes0+1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord float 7ff0000000000000
out float64 - : 3ff0000000000000
case bool/3x4/inf/axis-axes1+0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord float 7ff0000000000000
out float64 - : 3ff0000000000000
case bool/3x4/-inf/axis-all
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord float fff0000000000000
out float64 - : 0000000000000000
case bool/3x4/-inf/axis-axis0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord float fff0000000000000
out float64 4 : 0000000000000000 3ff0000000000000 0000000000000000 0000000000000000
case bool/3x4/-inf/axis-axis1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord float fff0000000000000
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case bool/3x4/-inf/axis-axes0+1
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord float fff0000000000000
out float64 - : 0000000000000000
case bool/3x4/-inf/axis-axes1+0
tol 0
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord float fff0000000000000
out float64 - : 0000000000000000
case bool/3x4/3/axis-all
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord int 3
out float64 - : 3ffb5c0fbcfec4d3
case bool/3x4/3/axis-axis0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord int 3
out float64 4 : 3ff0000000000000 3ff7137449123ef6 0000000000000000 3ff0000000000000
case bool/3x4/3/axis-axis1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord int 3
out float64 3 : 3ff7137449123ef6 3ff0000000000000 3ff0000000000000
case bool/3x4/3/axis-axes0+1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord int 3
out float64 - : 3ffb5c0fbcfec4d3
case bool/3x4/3/axis-axes1+0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord int 3
out float64 - : 3ffb5c0fbcfec4d3
case bool/3x4/0.5/axis-all
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord float 3fe0000000000000
out float64 - : 4039000000000000
case bool/3x4/0.5/axis-axis0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord float 3fe0000000000000
out float64 4 : 3ff0000000000000 4022000000000000 0000000000000000 3ff0000000000000
case bool/3x4/0.5/axis-axis1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord float 3fe0000000000000
out float64 3 : 4022000000000000 3ff0000000000000 3ff0000000000000
case bool/3x4/0.5/axis-axes0+1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord float 3fe0000000000000
out float64 - : 4039000000000000
case bool/3x4/0.5/axis-axes1+0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord float 3fe0000000000000
out float64 - : 4039000000000000
case bool/3x4/-1/axis-all
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord int -1
out float64 - : 0000000000000000
case bool/3x4/-1/axis-axis0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord int -1
out float64 4 : 0000000000000000 3fd5555555555555 0000000000000000 0000000000000000
case bool/3x4/-1/axis-axis1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord int -1
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case bool/3x4/-1/axis-axes0+1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord int -1
out float64 - : 0000000000000000
case bool/3x4/-1/axis-axes1+0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord int -1
out float64 - : 0000000000000000
case bool/3x4/1.5/axis-all
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord float 3ff8000000000000
out float64 - : 400764636974629c
case bool/3x4/1.5/axis-axis0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord float 3ff8000000000000
out float64 4 : 3ff0000000000000 4000a402fcc79298 0000000000000000 3ff0000000000000
case bool/3x4/1.5/axis-axis1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord float 3ff8000000000000
out float64 3 : 4000a402fcc79298 3ff0000000000000 3ff0000000000000
case bool/3x4/1.5/axis-axes0+1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord float 3ff8000000000000
out float64 - : 400764636974629c
case bool/3x4/1.5/axis-axes1+0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord float 3ff8000000000000
out float64 - : 400764636974629c
case bool/3x4/-2/axis-all
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis none
arg ord int -2
out float64 - : 0000000000000000
case bool/3x4/-2/axis-axis0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 0
arg ord int -2
out float64 4 : 0000000000000000 3fe279a74590331c 0000000000000000 0000000000000000
case bool/3x4/-2/axis-axis1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis int 1
arg ord int -2
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case bool/3x4/-2/axis-axes0+1
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 0,1
arg ord int -2
out float64 - : 0000000000000000
case bool/3x4/-2/axis-axes1+0
tol 4
in x bool 3,4 : 1 1 0 1 0 1 0 0 0 1 0 0
arg axis ints 1,0
arg ord int -2
out float64 - : 0000000000000000
case bool/2x3x4/0/axis-all
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord int 0
out float64 - : 4020000000000000
case bool/2x3x4/0/axis-axis1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord int 0
out float64 2,4 : 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 4000000000000000 3ff0000000000000 3ff0000000000000 4000000000000000
case bool/2x3x4/0/axis-axis-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord int 0
out float64 2,3 : 0000000000000000 0000000000000000 4000000000000000 4008000000000000 4000000000000000 3ff0000000000000
case bool/2x3x4/0/axis-axes0+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord int 0
out float64 3 : 4008000000000000 4000000000000000 4008000000000000
case bool/2x3x4/0/axis-axes2+0
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord int 0
out float64 3 : 4008000000000000 4000000000000000 4008000000000000
case bool/2x3x4/0/axis-axes0+1+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord int 0
out float64 - : 4020000000000000
case bool/2x3x4/0/axis-axes-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord int 0
out float64 2,3 : 0000000000000000 0000000000000000 4000000000000000 4008000000000000 4000000000000000 3ff0000000000000
case bool/2x3x4/1/axis-all
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord int 1
out float64 - : 4020000000000000
case bool/2x3x4/1/axis-axis1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord int 1
out float64 2,4 : 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 4000000000000000 3ff0000000000000 3ff0000000000000 4000000000000000
case bool/2x3x4/1/axis-axis-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord int 1
out float64 2,3 : 0000000000000000 0000000000000000 4000000000000000 4008000000000000 4000000000000000 3ff0000000000000
case bool/2x3x4/1/axis-axes0+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord int 1
out float64 3 : 4008000000000000 4000000000000000 4008000000000000
case bool/2x3x4/1/axis-axes2+0
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord int 1
out float64 3 : 4008000000000000 4000000000000000 4008000000000000
case bool/2x3x4/1/axis-axes0+1+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord int 1
out float64 - : 4020000000000000
case bool/2x3x4/1/axis-axes-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord int 1
out float64 2,3 : 0000000000000000 0000000000000000 4000000000000000 4008000000000000 4000000000000000 3ff0000000000000
case bool/2x3x4/2/axis-all
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord int 2
out float64 - : 4006a09e667f3bcd
case bool/2x3x4/2/axis-axis1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord int 2
out float64 2,4 : 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff6a09e667f3bcd 3ff0000000000000 3ff0000000000000 3ff6a09e667f3bcd
case bool/2x3x4/2/axis-axis-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord int 2
out float64 2,3 : 0000000000000000 0000000000000000 3ff6a09e667f3bcd 3ffbb67ae8584caa 3ff6a09e667f3bcd 3ff0000000000000
case bool/2x3x4/2/axis-axes0+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord int 2
out float64 3 : 3ffbb67ae8584caa 3ff6a09e667f3bcd 3ffbb67ae8584caa
case bool/2x3x4/2/axis-axes2+0
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord int 2
out float64 3 : 3ffbb67ae8584caa 3ff6a09e667f3bcd 3ffbb67ae8584caa
case bool/2x3x4/2/axis-axes0+1+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord int 2
out float64 - : 4006a09e667f3bcd
case bool/2x3x4/2/axis-axes-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord int 2
out float64 2,3 : 0000000000000000 0000000000000000 3ff6a09e667f3bcd 3ffbb67ae8584caa 3ff6a09e667f3bcd 3ff0000000000000
case bool/2x3x4/inf/axis-all
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord float 7ff0000000000000
out float64 - : 3ff0000000000000
case bool/2x3x4/inf/axis-axis1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord float 7ff0000000000000
out float64 2,4 : 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
case bool/2x3x4/inf/axis-axis-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord float 7ff0000000000000
out float64 2,3 : 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
case bool/2x3x4/inf/axis-axes0+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord float 7ff0000000000000
out float64 3 : 3ff0000000000000 3ff0000000000000 3ff0000000000000
case bool/2x3x4/inf/axis-axes2+0
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord float 7ff0000000000000
out float64 3 : 3ff0000000000000 3ff0000000000000 3ff0000000000000
case bool/2x3x4/inf/axis-axes0+1+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord float 7ff0000000000000
out float64 - : 3ff0000000000000
case bool/2x3x4/inf/axis-axes-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord float 7ff0000000000000
out float64 2,3 : 0000000000000000 0000000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000 3ff0000000000000
case bool/2x3x4/-inf/axis-all
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord float fff0000000000000
out float64 - : 0000000000000000
case bool/2x3x4/-inf/axis-axis1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord float fff0000000000000
out float64 2,4 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-inf/axis-axis-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord float fff0000000000000
out float64 2,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-inf/axis-axes0+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord float fff0000000000000
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-inf/axis-axes2+0
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord float fff0000000000000
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-inf/axis-axes0+1+2
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord float fff0000000000000
out float64 - : 0000000000000000
case bool/2x3x4/-inf/axis-axes-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord float fff0000000000000
out float64 2,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/3/axis-all
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord int 3
out float64 - : 4000000000000000
case bool/2x3x4/3/axis-axis1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord int 3
out float64 2,4 : 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff428a2f98d728b 3ff0000000000000 3ff0000000000000 3ff428a2f98d728b
case bool/2x3x4/3/axis-axis-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord int 3
out float64 2,3 : 0000000000000000 0000000000000000 3ff428a2f98d728b 3ff7137449123ef6 3ff428a2f98d728b 3ff0000000000000
case bool/2x3x4/3/axis-axes0+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord int 3
out float64 3 : 3ff7137449123ef6 3ff428a2f98d728b 3ff7137449123ef6
case bool/2x3x4/3/axis-axes2+0
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord int 3
out float64 3 : 3ff7137449123ef6 3ff428a2f98d728b 3ff7137449123ef6
case bool/2x3x4/3/axis-axes0+1+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord int 3
out float64 - : 4000000000000000
case bool/2x3x4/3/axis-axes-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord int 3
out float64 2,3 : 0000000000000000 0000000000000000 3ff428a2f98d728b 3ff7137449123ef6 3ff428a2f98d728b 3ff0000000000000
case bool/2x3x4/0.5/axis-all
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord float 3fe0000000000000
out float64 - : 4050000000000000
case bool/2x3x4/0.5/axis-axis1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord float 3fe0000000000000
out float64 2,4 : 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 4010000000000000 3ff0000000000000 3ff0000000000000 4010000000000000
case bool/2x3x4/0.5/axis-axis-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord float 3fe0000000000000
out float64 2,3 : 0000000000000000 0000000000000000 4010000000000000 4022000000000000 4010000000000000 3ff0000000000000
case bool/2x3x4/0.5/axis-axes0+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord float 3fe0000000000000
out float64 3 : 4022000000000000 4010000000000000 4022000000000000
case bool/2x3x4/0.5/axis-axes2+0
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord float 3fe0000000000000
out float64 3 : 4022000000000000 4010000000000000 4022000000000000
case bool/2x3x4/0.5/axis-axes0+1+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord float 3fe0000000000000
out float64 - : 4050000000000000
case bool/2x3x4/0.5/axis-axes-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord float 3fe0000000000000
out float64 2,3 : 0000000000000000 0000000000000000 4010000000000000 4022000000000000 4010000000000000 3ff0000000000000
case bool/2x3x4/-1/axis-all
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord int -1
out float64 - : 0000000000000000
case bool/2x3x4/-1/axis-axis1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord int -1
out float64 2,4 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-1/axis-axis-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord int -1
out float64 2,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-1/axis-axes0+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord int -1
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-1/axis-axes2+0
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord int -1
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-1/axis-axes0+1+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord int -1
out float64 - : 0000000000000000
case bool/2x3x4/-1/axis-axes-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord int -1
out float64 2,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/1.5/axis-all
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord float 3ff8000000000000
out float64 - : 400fffffffffffff
case bool/2x3x4/1.5/axis-axis1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord float 3ff8000000000000
out float64 2,4 : 3ff0000000000000 0000000000000000 0000000000000000 3ff0000000000000 3ff965fea53d6e3c 3ff0000000000000 3ff0000000000000 3ff965fea53d6e3c
case bool/2x3x4/1.5/axis-axis-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord float 3ff8000000000000
out float64 2,3 : 0000000000000000 0000000000000000 3ff965fea53d6e3c 4000a402fcc79298 3ff965fea53d6e3c 3ff0000000000000
case bool/2x3x4/1.5/axis-axes0+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord float 3ff8000000000000
out float64 3 : 4000a402fcc79298 3ff965fea53d6e3c 4000a402fcc79298
case bool/2x3x4/1.5/axis-axes2+0
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord float 3ff8000000000000
out float64 3 : 4000a402fcc79298 3ff965fea53d6e3c 4000a402fcc79298
case bool/2x3x4/1.5/axis-axes0+1+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord float 3ff8000000000000
out float64 - : 400fffffffffffff
case bool/2x3x4/1.5/axis-axes-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord float 3ff8000000000000
out float64 2,3 : 0000000000000000 0000000000000000 3ff965fea53d6e3c 4000a402fcc79298 3ff965fea53d6e3c 3ff0000000000000
case bool/2x3x4/-2/axis-all
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis none
arg ord int -2
out float64 - : 0000000000000000
case bool/2x3x4/-2/axis-axis1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int 1
arg ord int -2
out float64 2,4 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-2/axis-axis-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis int -1
arg ord int -2
out float64 2,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-2/axis-axes0+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,2
arg ord int -2
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-2/axis-axes2+0
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 2,0
arg ord int -2
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case bool/2x3x4/-2/axis-axes0+1+2
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints 0,1,2
arg ord int -2
out float64 - : 0000000000000000
case bool/2x3x4/-2/axis-axes-1
tol 4
in x bool 2,3,4 : 0 0 0 0 0 0 0 0 1 0 0 1 1 0 1 1 0 1 0 1 1 0 0 0
arg axis ints -1
arg ord int -2
out float64 2,3 : 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000 0000000000000000
case bool/scalar/0/axis-all
tol 0
in x bool - : 0
arg axis none
arg ord int 0
out float64 - : 0000000000000000
case bool/scalar/1/axis-all
tol 0
in x bool - : 0
arg axis none
arg ord int 1
out float64 - : 0000000000000000
case bool/scalar/2/axis-all
tol 0
in x bool - : 0
arg axis none
arg ord int 2
out float64 - : 0000000000000000
case bool/scalar/inf/axis-all
tol 0
in x bool - : 0
arg axis none
arg ord float 7ff0000000000000
out float64 - : 0000000000000000
case bool/scalar/-inf/axis-all
tol 0
in x bool - : 0
arg axis none
arg ord float fff0000000000000
out float64 - : 0000000000000000
case bool/scalar/3/axis-all
tol 4
in x bool - : 0
arg axis none
arg ord int 3
out float64 - : 0000000000000000
case bool/scalar/0.5/axis-all
tol 4
in x bool - : 0
arg axis none
arg ord float 3fe0000000000000
out float64 - : 0000000000000000
case bool/scalar/-1/axis-all
tol 4
in x bool - : 0
arg axis none
arg ord int -1
out float64 - : 0000000000000000
case bool/scalar/1.5/axis-all
tol 4
in x bool - : 0
arg axis none
arg ord float 3ff8000000000000
out float64 - : 0000000000000000
case bool/scalar/-2/axis-all
tol 4
in x bool - : 0
arg axis none
arg ord int -2
out float64 - : 0000000000000000
case bool/keepdims/axis-all
tol 0
in x bool 2,3,4 : 0 1 0 0 0 1 0 0 0 1 0 1 0 1 1 1 1 1 0 0 0 1 1 1
arg axis none
arg keepdims bool 1
out float64 1,1,1 : 400bb67ae8584caa
case bool/keepdims/axis-axis1
tol 0
in x bool 2,3,4 : 0 1 0 0 0 1 0 0 0 1 0 1 0 1 1 1 1 1 0 0 0 1 1 1
arg axis int 1
arg keepdims bool 1
out float64 2,1,4 : 0000000000000000 3ffbb67ae8584caa 0000000000000000 3ff0000000000000 3ff0000000000000 3ffbb67ae8584caa 3ff6a09e667f3bcd 3ff6a09e667f3bcd
case bool/keepdims/axis-axes0+2
tol 0
in x bool 2,3,4 : 0 1 0 0 0 1 0 0 0 1 0 1 0 1 1 1 1 1 0 0 0 1 1 1
arg axis ints 0,2
arg keepdims bool 1
out float64 1,3,1 : 4000000000000000 3ffbb67ae8584caa 4001e3779b97f4a8
case float64/12x15-whole/axis-all
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str whole
arg axis none
out float64 - : 40307f69eebad404
case float64/12x15-whole/axis-axis0
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str whole
arg axis int 0
out float64 15 : 400e76db89f8d171 40126c828bcf90d8 400e4f46a159dfc1 400b8e6082cc491a 4015a553e808b476 40121dbdbbe97772 401188b39e100219 4010cec0ba59ff43 400f63b1226cdae6 400e69384c4f790d 400e24140cbb0957 400aa266984e6aaa 40125dc85981dffe 4012667fc0076dc6 401479d1ce7d1939
case float64/12x15-whole/axis-axes1+0
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str whole
arg axis ints 1,0
out float64 - : 40307f69eebad404
case float64/12x15-reversed/axis-all
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str reversed
arg axis none
out float64 - : 40307f69eebad404
case float64/12x15-reversed/axis-axis0
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str reversed
arg axis int 0
out float64 15 : 400e76db89f8d170 40126c828bcf90d8 400e4f46a159dfc0 400b8e6082cc4919 4015a553e808b476 40121dbdbbe97772 401188b39e100219 4010cec0ba59ff43 400f63b1226cdae6 400e69384c4f790e 400e24140cbb0957 400aa266984e6aaa 40125dc85981dffe 4012667fc0076dc6 401479d1ce7d1939
case float64/12x15-reversed/axis-axes1+0
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str reversed
arg axis ints 1,0
out float64 - : 40307f69eebad404
case float64/12x15-every-second/axis-all
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str every-second
arg axis none
out float64 - : 40279e3caaf18c01
case float64/12x15-every-second/axis-axis0
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str every-second
arg axis int 0
out float64 15 : 40087fd9155b217d 4005da55414f6bdb 400a1776aa36c39c 4002371c83d6e2a1 400e6cb56c9149d6 4008079fb358b8ba 400b3485cc99b3f6 4009ac0924982ea3 400488e116a1efde 400b40e092cf250d 400163dea4917d49 4004421f63247807 400b8eecf2005433 4006b81107f7ad87 400bebd1d9ca799f
case float64/12x15-every-second/axis-axes1+0
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str every-second
arg axis ints 1,0
out float64 - : 40279e3caaf18c00
case float64/12x15-transposed/axis-all
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str transposed
arg axis none
out float64 - : 40307f69eebad404
case float64/12x15-transposed/axis-axis0
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str transposed
arg axis int 0
out float64 12 : 4014c2979517c880 4012b7d1df4639be 40136b6cf96681da 4011761cbe2a26c7 40134228f63c9e90 4013e80997dbe24f 40112ef295fe1c23 4013cc9f6e75b0a4 4012b0a76983898a 4011203c53458392 401430edf7a93fd5 4013aa1990157b16
case float64/12x15-transposed/axis-axes1+0
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str transposed
arg axis ints 1,0
out float64 - : 40307f69eebad404
case float64/none/0
tol 0
in x float64 0 :
arg ord int 0
out float64 - : 0000000000000000
case float64/3x0/0
tol 0
in x float64 3,0 :
arg axis int 1
arg ord int 0
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case float64/nan/0
tol 0
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord int 0
out float64 - : 4008000000000000
case float64/infinite/0
tol 0
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord int 0
out float64 - : 4008000000000000
case float64/zeros/0
tol 0
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord int 0
out float64 - : 0000000000000000
case float64/a-zero/0
tol 0
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord int 0
out float64 - : 4000000000000000
case float64/huge/0
tol 0
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord int 0
out float64 - : 4000000000000000
case float64/none/1
tol 0
in x float64 0 :
arg ord int 1
out float64 - : 0000000000000000
case float64/3x0/1
tol 0
in x float64 3,0 :
arg axis int 1
arg ord int 1
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case float64/nan/1
tol 0
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord int 1
out float64 - : 7ff8000000000000
case float64/infinite/1
tol 0
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord int 1
out float64 - : 7ff0000000000000
case float64/zeros/1
tol 0
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord int 1
out float64 - : 0000000000000000
case float64/a-zero/1
tol 0
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord int 1
out float64 - : 401c000000000000
case float64/huge/1
tol 0
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord int 1
out float64 - : 7fefffffffffffff
case float64/none/2
tol 0
in x float64 0 :
arg ord int 2
out float64 - : 0000000000000000
case float64/3x0/2
tol 0
in x float64 3,0 :
arg axis int 1
arg ord int 2
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case float64/nan/2
tol 0
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord int 2
out float64 - : 7ff8000000000000
case float64/infinite/2
tol 0
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord int 2
out float64 - : 7ff0000000000000
case float64/zeros/2
tol 0
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord int 2
out float64 - : 0000000000000000
case float64/a-zero/2
tol 0
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord int 2
out float64 - : 4014000000000000
case float64/huge/2
tol 0
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord int 2
out float64 - : 7ff0000000000000
case float64/none/inf
tol 0
in x float64 0 :
arg ord float 7ff0000000000000
out float64 - : 0000000000000000
case float64/3x0/inf
tol 0
in x float64 3,0 :
arg axis int 1
arg ord float 7ff0000000000000
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case float64/nan/inf
tol 0
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord float 7ff0000000000000
out float64 - : 7ff8000000000000
case float64/infinite/inf
tol 0
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord float 7ff0000000000000
out float64 - : 7ff0000000000000
case float64/zeros/inf
tol 0
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord float 7ff0000000000000
out float64 - : 0000000000000000
case float64/a-zero/inf
tol 0
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord float 7ff0000000000000
out float64 - : 4010000000000000
case float64/huge/inf
tol 0
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord float 7ff0000000000000
out float64 - : 7fefffffffffffff
case float64/nan/-inf
tol 0
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord float fff0000000000000
out float64 - : 7ff8000000000000
case float64/infinite/-inf
tol 0
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord float fff0000000000000
out float64 - : 3ff0000000000000
case float64/zeros/-inf
tol 0
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord float fff0000000000000
out float64 - : 0000000000000000
case float64/a-zero/-inf
tol 0
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord float fff0000000000000
out float64 - : 0000000000000000
case float64/huge/-inf
tol 0
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord float fff0000000000000
out float64 - : 3ff0000000000000
case float64/none/3
tol 4
in x float64 0 :
arg ord int 3
out float64 - : 0000000000000000
case float64/3x0/3
tol 4
in x float64 3,0 :
arg axis int 1
arg ord int 3
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case float64/nan/3
tol 4
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord int 3
out float64 - : 7ff8000000000000
case float64/infinite/3
tol 4
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord int 3
out float64 - : 7ff0000000000000
case float64/zeros/3
tol 4
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord int 3
out float64 - : 0000000000000000
case float64/a-zero/3
tol 4
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord int 3
out float64 - : 4011fde45cbb1f9f
case float64/huge/3
tol 4
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord int 3
out float64 - : 7ff0000000000000
case float64/none/0.5
tol 4
in x float64 0 :
arg ord float 3fe0000000000000
out float64 - : 0000000000000000
case float64/3x0/0.5
tol 4
in x float64 3,0 :
arg axis int 1
arg ord float 3fe0000000000000
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case float64/nan/0.5
tol 4
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord float 3fe0000000000000
out float64 - : 7ff8000000000000
case float64/infinite/0.5
tol 4
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord float 3fe0000000000000
out float64 - : 7ff0000000000000
case float64/zeros/0.5
tol 4
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord float 3fe0000000000000
out float64 - : 0000000000000000
case float64/a-zero/0.5
tol 4
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord float 3fe0000000000000
out float64 - : 402bdb3d742c2655
case float64/huge/0.5
tol 4
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord float 3fe0000000000000
out float64 - : 7feffffffffffffe
case float64/none/-1
tol 4
in x float64 0 :
arg ord int -1
out float64 - : 7ff0000000000000
case float64/3x0/-1
tol 4
in x float64 3,0 :
arg axis int 1
arg ord int -1
out float64 3 : 7ff0000000000000 7ff0000000000000 7ff0000000000000
case float64/nan/-1
tol 4
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord int -1
out float64 - : 7ff8000000000000
case float64/infinite/-1
tol 4
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord int -1
out float64 - : 3fe5555555555555
case float64/zeros/-1
tol 4
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord int -1
out float64 - : 0000000000000000
case float64/a-zero/-1
tol 4
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord int -1
out float64 - : 0000000000000000
case float64/huge/-1
tol 4
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord int -1
out float64 - : 3ff0000000000000
case float64/none/1.5
tol 4
in x float64 0 :
arg ord float 3ff8000000000000
out float64 - : 0000000000000000
case float64/3x0/1.5
tol 4
in x float64 3,0 :
arg axis int 1
arg ord float 3ff8000000000000
out float64 3 : 0000000000000000 0000000000000000 0000000000000000
case float64/nan/1.5
tol 4
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord float 3ff8000000000000
out float64 - : 7ff8000000000000
case float64/infinite/1.5
tol 4
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord float 3ff8000000000000
out float64 - : 7ff0000000000000
case float64/zeros/1.5
tol 4
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord float 3ff8000000000000
out float64 - : 0000000000000000
case float64/a-zero/1.5
tol 4
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord float 3ff8000000000000
out float64 - : 40165645bb0ea131
case float64/huge/1.5
tol 4
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord float 3ff8000000000000
out float64 - : 7ff0000000000000
case float64/none/-2
tol 4
in x float64 0 :
arg ord int -2
out float64 - : 7ff0000000000000
case float64/3x0/-2
tol 4
in x float64 3,0 :
arg axis int 1
arg ord int -2
out float64 3 : 7ff0000000000000 7ff0000000000000 7ff0000000000000
case float64/nan/-2
tol 4
in x float64 3 : 3ff0000000000000 7ff8000000000000 c000000000000000
arg ord int -2
out float64 - : 7ff8000000000000
case float64/infinite/-2
tol 4
in x float64 3 : 3ff0000000000000 fff0000000000000 4000000000000000
arg ord int -2
out float64 - : 3fec9f25c5bfedd9
case float64/zeros/-2
tol 4
in x float64 3 : 0000000000000000 8000000000000000 0000000000000000
arg ord int -2
out float64 - : 0000000000000000
case float64/a-zero/-2
tol 4
in x float64 3 : 4008000000000000 0000000000000000 c010000000000000
arg ord int -2
out float64 - : 0000000000000000
case float64/huge/-2
tol 4
in x float64 2 : 7fefffffffffffff 3ff0000000000000
arg ord int -2
out float64 - : 3ff0000000000000
case float32/12x15-whole/axis-all
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str whole
arg axis none
out float32 - : 416eaa51
case float32/12x15-whole/axis-axis0
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str whole
arg axis int 0
out float32 15 : 40822766 407cbc0e 4073e3c2 4053cfb7 405b72b6 40656385 409bf208 40438015 408f2881 4084bfdb 4072176a 40565b8f 4081b6b1 4074146c 406afe81
case float32/12x15-whole/axis-axes1+0
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str whole
arg axis ints 1,0
out float32 - : 416eaa52
case float32/12x15-reversed/axis-all
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str reversed
arg axis none
out float32 - : 416eaa51
case float32/12x15-reversed/axis-axis0
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str reversed
arg axis int 0
out float32 15 : 40822767 407cbc0e 4073e3c3 4053cfb7 405b72b7 40656385 409bf208 40438015 408f2881 4084bfdc 4072176a 40565b90 4081b6b2 4074146c 406afe80
case float32/12x15-reversed/axis-axes1+0
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str reversed
arg axis ints 1,0
out float32 - : 416eaa52
case float32/12x15-every-second/axis-all
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str every-second
arg axis none
out float32 - : 41230185
case float32/12x15-every-second/axis-axis0
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str every-second
arg axis int 0
out float32 15 : 4002168c 4048b8f4 3ff6870a 40045919 403a1853 403c9239 40537392 40065f0d 40629ccf 4034ec9e 401d94ee 400ffd9a 402f363c 40060289 401abdb7
case float32/12x15-every-second/axis-axes1+0
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str every-second
arg axis ints 1,0
out float32 - : 41230185
case float32/12x15-transposed/axis-all
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str transposed
arg axis none
out float32 - : 416eaa52
case float32/12x15-transposed/axis-axis0
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str transposed
arg axis int 0
out float32 12 : 4057bb8c 40734df4 40916dd4 4088de73 406b1114 40792994 409df024 409972fd 40935587 40a05999 40645360 40987a0a
case float32/12x15-transposed/axis-axes1+0
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str transposed
arg axis ints 1,0
out float32 - : 416eaa51
case float32/none/0
tol 0
in x float32 0 :
arg ord int 0
out float32 - : 00000000
case float32/3x0/0
tol 0
in x float32 3,0 :
arg axis int 1
arg ord int 0
out float32 3 : 00000000 00000000 00000000
case float32/nan/0
tol 0
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord int 0
out float32 - : 40400000
case float32/infinite/0
tol 0
in x float32 3 : 3f800000 ff800000 40000000
arg ord int 0
out float32 - : 40400000
case float32/zeros/0
tol 0
in x float32 3 : 00000000 80000000 00000000
arg ord int 0
out float32 - : 00000000
case float32/a-zero/0
tol 0
in x float32 3 : 40400000 00000000 c0800000
arg ord int 0
out float32 - : 40000000
case float32/huge/0
tol 0
in x float32 2 : 7f7fffff 3f800000
arg ord int 0
out float32 - : 40000000
case float32/none/1
tol 0
in x float32 0 :
arg ord int 1
out float32 - : 00000000
case float32/3x0/1
tol 0
in x float32 3,0 :
arg axis int 1
arg ord int 1
out float32 3 : 00000000 00000000 00000000
case float32/nan/1
tol 0
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord int 1
out float32 - : 7fc00000
case float32/infinite/1
tol 0
in x float32 3 : 3f800000 ff800000 40000000
arg ord int 1
out float32 - : 7f800000
case float32/zeros/1
tol 0
in x float32 3 : 00000000 80000000 00000000
arg ord int 1
out float32 - : 00000000
case float32/a-zero/1
tol 0
in x float32 3 : 40400000 00000000 c0800000
arg ord int 1
out float32 - : 40e00000
case float32/huge/1
tol 0
in x float32 2 : 7f7fffff 3f800000
arg ord int 1
out float32 - : 7f7fffff
case float32/none/2
tol 0
in x float32 0 :
arg ord int 2
out float32 - : 00000000
case float32/3x0/2
tol 0
in x float32 3,0 :
arg axis int 1
arg ord int 2
out float32 3 : 00000000 00000000 00000000
case float32/nan/2
tol 0
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord int 2
out float32 - : 7fc00000
case float32/infinite/2
tol 0
in x float32 3 : 3f800000 ff800000 40000000
arg ord int 2
out float32 - : 7f800000
case float32/zeros/2
tol 0
in x float32 3 : 00000000 80000000 00000000
arg ord int 2
out float32 - : 00000000
case float32/a-zero/2
tol 0
in x float32 3 : 40400000 00000000 c0800000
arg ord int 2
out float32 - : 40a00000
case float32/huge/2
tol 0
in x float32 2 : 7f7fffff 3f800000
arg ord int 2
out float32 - : 7f800000
case float32/none/inf
tol 0
in x float32 0 :
arg ord float 7ff0000000000000
out float32 - : 00000000
case float32/3x0/inf
tol 0
in x float32 3,0 :
arg axis int 1
arg ord float 7ff0000000000000
out float32 3 : 00000000 00000000 00000000
case float32/nan/inf
tol 0
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord float 7ff0000000000000
out float32 - : 7fc00000
case float32/infinite/inf
tol 0
in x float32 3 : 3f800000 ff800000 40000000
arg ord float 7ff0000000000000
out float32 - : 7f800000
case float32/zeros/inf
tol 0
in x float32 3 : 00000000 80000000 00000000
arg ord float 7ff0000000000000
out float32 - : 00000000
case float32/a-zero/inf
tol 0
in x float32 3 : 40400000 00000000 c0800000
arg ord float 7ff0000000000000
out float32 - : 40800000
case float32/huge/inf
tol 0
in x float32 2 : 7f7fffff 3f800000
arg ord float 7ff0000000000000
out float32 - : 7f7fffff
case float32/nan/-inf
tol 0
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord float fff0000000000000
out float32 - : 7fc00000
case float32/infinite/-inf
tol 0
in x float32 3 : 3f800000 ff800000 40000000
arg ord float fff0000000000000
out float32 - : 3f800000
case float32/zeros/-inf
tol 0
in x float32 3 : 00000000 80000000 00000000
arg ord float fff0000000000000
out float32 - : 00000000
case float32/a-zero/-inf
tol 0
in x float32 3 : 40400000 00000000 c0800000
arg ord float fff0000000000000
out float32 - : 00000000
case float32/huge/-inf
tol 0
in x float32 2 : 7f7fffff 3f800000
arg ord float fff0000000000000
out float32 - : 3f800000
case float32/none/3
tol 4
in x float32 0 :
arg ord int 3
out float32 - : 00000000
case float32/3x0/3
tol 4
in x float32 3,0 :
arg axis int 1
arg ord int 3
out float32 3 : 00000000 00000000 00000000
case float32/nan/3
tol 4
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord int 3
out float32 - : 7fc00000
case float32/infinite/3
tol 4
in x float32 3 : 3f800000 ff800000 40000000
arg ord int 3
out float32 - : 7f800000
case float32/zeros/3
tol 4
in x float32 3 : 00000000 80000000 00000000
arg ord int 3
out float32 - : 00000000
case float32/a-zero/3
tol 4
in x float32 3 : 40400000 00000000 c0800000
arg ord int 3
out float32 - : 408fef23
case float32/huge/3
tol 4
in x float32 2 : 7f7fffff 3f800000
arg ord int 3
out float32 - : 7f800000
case float32/none/0.5
tol 4
in x float32 0 :
arg ord float 3fe0000000000000
out float32 - : 00000000
case float32/3x0/0.5
tol 4
in x float32 3,0 :
arg axis int 1
arg ord float 3fe0000000000000
out float32 3 : 00000000 00000000 00000000
case float32/nan/0.5
tol 4
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord float 3fe0000000000000
out float32 - : 7fc00000
case float32/infinite/0.5
tol 4
in x float32 3 : 3f800000 ff800000 40000000
arg ord float 3fe0000000000000
out float32 - : 7f800000
case float32/zeros/0.5
tol 4
in x float32 3 : 00000000 80000000 00000000
arg ord float 3fe0000000000000
out float32 - : 00000000
case float32/a-zero/0.5
tol 4
in x float32 3 : 40400000 00000000 c0800000
arg ord float 3fe0000000000000
out float32 - : 415ed9ec
case float32/huge/0.5
tol 4
in x float32 2 : 7f7fffff 3f800000
arg ord float 3fe0000000000000
out float32 - : 7f7ffffe
case float32/none/-1
tol 4
in x float32 0 :
arg ord int -1
out float32 - : 7f800000
case float32/3x0/-1
tol 4
in x float32 3,0 :
arg axis int 1
arg ord int -1
out float32 3 : 7f800000 7f800000 7f800000
case float32/nan/-1
tol 4
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord int -1
out float32 - : 7fc00000
case float32/infinite/-1
tol 4
in x float32 3 : 3f800000 ff800000 40000000
arg ord int -1
out float32 - : 3f2aaaab
case float32/zeros/-1
tol 4
in x float32 3 : 00000000 80000000 00000000
arg ord int -1
out float32 - : 00000000
case float32/a-zero/-1
tol 4
in x float32 3 : 40400000 00000000 c0800000
arg ord int -1
out float32 - : 00000000
case float32/huge/-1
tol 4
in x float32 2 : 7f7fffff 3f800000
arg ord int -1
out float32 - : 3f800000
case float32/none/1.5
tol 4
in x float32 0 :
arg ord float 3ff8000000000000
out float32 - : 00000000
case float32/3x0/1.5
tol 4
in x float32 3,0 :
arg axis int 1
arg ord float 3ff8000000000000
out float32 3 : 00000000 00000000 00000000
case float32/nan/1.5
tol 4
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord float 3ff8000000000000
out float32 - : 7fc00000
case float32/infinite/1.5
tol 4
in x float32 3 : 3f800000 ff800000 40000000
arg ord float 3ff8000000000000
out float32 - : 7f800000
case float32/zeros/1.5
tol 4
in x float32 3 : 00000000 80000000 00000000
arg ord float 3ff8000000000000
out float32 - : 00000000
case float32/a-zero/1.5
tol 4
in x float32 3 : 40400000 00000000 c0800000
arg ord float 3ff8000000000000
out float32 - : 40b2b22f
case float32/huge/1.5
tol 4
in x float32 2 : 7f7fffff 3f800000
arg ord float 3ff8000000000000
out float32 - : 7f800000
case float32/none/-2
tol 4
in x float32 0 :
arg ord int -2
out float32 - : 7f800000
case float32/3x0/-2
tol 4
in x float32 3,0 :
arg axis int 1
arg ord int -2
out float32 3 : 7f800000 7f800000 7f800000
case float32/nan/-2
tol 4
in x float32 3 : 3f800000 7fc00000 c0000000
arg ord int -2
out float32 - : 7fc00000
case float32/infinite/-2
tol 4
in x float32 3 : 3f800000 ff800000 40000000
arg ord int -2
out float32 - : 3f64f92e
case float32/zeros/-2
tol 4
in x float32 3 : 00000000 80000000 00000000
arg ord int -2
out float32 - : 00000000
case float32/a-zero/-2
tol 4
in x float32 3 : 40400000 00000000 c0800000
arg ord int -2
out float32 - : 00000000
case float32/huge/-2
tol 4
in x float32 2 : 7f7fffff 3f800000
arg ord int -2
out float32 - : 3f800000
case complex128/2x3x4/0/axis-all
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis none
arg ord int 0
out float64 - : 4038000000000000
case complex128/2x3x4/0/axis-axis1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis int 1
arg ord int 0
out float64 2,4 : 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000 4008000000000000
case complex128/2x3x4/0/axis-axes0+2
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis ints 0,2
arg ord int 0
out float64 3 : 4020000000000000 4020000000000000 4020000000000000
case complex128/2x3x4/1/axis-all
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis none
arg ord int 1
out float64 - : 40436e4bfd2328ae
case complex128/2x3x4/1/axis-axis1
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis int 1
arg ord int 1
out float64 2,4 : 4014df85929aa6f8 4012f8949e145386 400d1203601cf0a4 4010a2ad40e55eaa 401365428ab75286 40171998a3b73a8c 401537a271d26163 4014b81927358581
case complex128/2x3x4/1/axis-axes0+2
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis ints 0,2
arg ord int 1
out float64 3 : 402e4cfafea38f84 402c46a30ee870ba 40232591e700a277
case complex128/2x3x4/2/axis-all
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis none
arg ord int 2
out float64 - : 4020c86043438a97
case complex128/2x3x4/2/axis-axis1
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis int 1
arg ord int 2
out float64 2,4 : 4008b5e5def6a42d 4007586422eea236 4001b7e5b7ebdade 4004bce74fb99270 40072cd2e0fc02d5 400c34bfd0db644d 4008bc4133297a5d 4009bce2f7e446c2
case complex128/2x3x4/2/axis-axes0+2
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis ints 0,2
arg ord int 2
out float64 3 : 40169e26fcb4593f 4014727decb9fc25 400c11fdda8a63b3
case complex128/2x3x4/inf/axis-all
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis none
arg ord float 7ff0000000000000
out float64 - : 400590246feb03fb
case complex128/2x3x4/inf/axis-axis1
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis int 1
arg ord float 7ff0000000000000
out float64 2,4 : 40014b292efc7532 4001ea26358c9b95 3ffc9459d305ec9a 3fffa0d79c5a4047 40017fd0dacd2ebc 400590246feb03fb 3fffe9a17c4427aa 40052812ea9951ae
case complex128/2x3x4/inf/axis-axes0+2
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis ints 0,2
arg ord float 7ff0000000000000
out float64 3 : 400590246feb03fb 4001ea26358c9b95 3ffae2c7b6f1370e
case complex128/2x3x4/-inf/axis-all
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis none
arg ord float fff0000000000000
out float64 - : 3fe40d969e3440ba
case complex128/2x3x4/-inf/axis-axis1
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis int 1
arg ord float fff0000000000000
out float64 2,4 : 3ff370024e09b853 3fea567cac8dbfbe 3feb8abce00f8490 3fe40d969e3440ba 3ff265ad52839637 3ff1456a8544fe4c 3ff6d27d177fab71 3ff00038430370e3
case complex128/2x3x4/-inf/axis-axes0+2
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg axis ints 0,2
arg ord float fff0000000000000
out float64 3 : 3fea567cac8dbfbe 3ff00038430370e3 3fe40d969e3440ba
case complex128/2x3x4/3
tol 4
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg ord int 3
out float64 - : 4014b39139c50556
case complex64/2x3x4/0/axis-all
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis none
arg ord int 0
out float32 - : 41c00000
case complex64/2x3x4/0/axis-axis1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis int 1
arg ord int 0
out float32 2,4 : 40400000 40400000 40400000 40400000 40400000 40400000 40400000 40400000
case complex64/2x3x4/0/axis-axes0+2
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis ints 0,2
arg ord int 0
out float32 3 : 41000000 41000000 41000000
case complex64/2x3x4/1/axis-all
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis none
arg ord int 1
out float32 - : 421729e1
case complex64/2x3x4/1/axis-axis1
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis int 1
arg ord int 1
out float32 2,4 : 40b6115b 401539f0 40a3b73a 403c6b34 40c8cf58 407a1d5e 40a89aa7 40c83b38
case complex64/2x3x4/1/axis-axes0+2
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis ints 0,2
arg ord int 1
out float32 3 : 415cba3c 41314407 414ea944
case complex64/2x3x4/2/axis-all
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis none
arg ord int 2
out float32 - : 410363e9
case complex64/2x3x4/2/axis-axis1
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis int 1
arg ord int 2
out float32 2,4 : 4054cd59 3fc36b67 404a43fb 3fe30607 406858ff 4012ecfa 40442802 40676116
case complex64/2x3x4/2/axis-axes0+2
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis ints 0,2
arg ord int 2
out float32 3 : 40a029f5 408b2add 409b0713
case complex64/2x3x4/inf/axis-all
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis none
arg ord float 7ff0000000000000
out float32 - : 401528e2
case complex64/2x3x4/inf/axis-axis1
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis int 1
arg ord float 7ff0000000000000
out float32 2,4 : 4012f16c 3fa9ed61 401528e2 3fa06a69 4011d5ab 3fd29d8d 3ffbe8c1 400cbc4b
case complex64/2x3x4/inf/axis-axes0+2
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis ints 0,2
arg ord float 7ff0000000000000
out float32 3 : 401528e2 400cbc4b 4012f16c
case complex64/2x3x4/-inf/axis-all
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis none
arg ord float fff0000000000000
out float32 - : 3ea53806
case complex64/2x3x4/-inf/axis-axis1
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis int 1
arg ord float fff0000000000000
out float32 2,4 : 3fca9e8e 3ea53806 3f4f9e57 3f1352cc 3ffcbc31 3f8bb9cb 3fbad011 40013d87
case complex64/2x3x4/-inf/axis-axes0+2
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg axis ints 0,2
arg ord float fff0000000000000
out float32 3 : 3f95e365 3ea53806 3f2e70fa
case complex64/2x3x4/3
tol 4
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg ord int 3
out float32 - : 40a186a8
"""
