#!/bin/sh
# Runs the Fortran of this folder with gfortran and writes answers.nim, which check.nim
# compares with nimarray's answers. It needs gfortran; the page and CI never run it.
#   sh docs/devlog/data/fortran_90_in_plain_sight/run_fortran.sh
set -eu
cd "$(dirname "$0")"
here=$(pwd)
work=$(mktemp -d)
cp ./*.f90 "$work"/
cd "$work"
# the examples; Fortran 2008 only because their answers are printed with its unlimited formats
gfortran -std=f2008 -o examples examples.f90
# the program of the standard, as it is printed, and with random numbers nimarray can make too
gfortran -std=f95 -c ising.f90
gfortran -std=f95 -o as_printed ising_run.f90 ising.o
sed 's/CALL RANDOM_NUMBER (HARVEST = RAND)/CALL DRAW (N, RAND)/' ising.f90 > shared.f90
gfortran -std=f95 -c shared.f90
gfortran -std=f95 -o shared ising_run.f90 shared.o
{
  echo "## What gfortran answers to the examples and to the Ising program of the Fortran 90 standard."
  echo "## Written by run_fortran.sh; numbers in the order nimarray reads them, true as 1."
  echo "type"
  echo "  Answer* = object"
  echo "    name*, shape*, numbers*: string"
  echo "  Turn* = object"
  echo "    ## The cube after some turns: how many spins are up, and how many of the 5184 pairs of"
  echo "    ## neighbours agree."
  echo "    turn*, up*, alike*: int"
  echo
  echo "const compiler* = \"$(gfortran --version | head -1)\""
  echo
  echo "const answerList* = ["
  ./examples
  echo "]"
  echo
  echo "const isingAsPrinted* = ["
  ./as_printed
  echo "]"
  echo
  echo "const isingShared* = ["
  ./shared
  echo "]"
} > "$here"/answers.nim
rm -rf "$work"
