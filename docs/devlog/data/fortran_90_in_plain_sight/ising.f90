! The program of the Fortran 90 standard for the Ising model (ISO/IEC 1539:1991, C.13.2.3.3),
! as it is printed there. run_fortran.sh compiles it as it is, and once more with the
! line that asks for random numbers replaced, so that nimarray can use the same ones.
SUBROUTINE TRANSITION (N, ISING, ITERATIONS, P)

      LOGICAL ISING (N, N, N), FLIPS (N, N, N)
      INTEGER ONES (N, N, N), COUNT (N, N, N)
      REAL THRESHOLD (N, N, N), P (6)

      DO I = 1, ITERATIONS
      ONES = 0
      WHERE (ISING) ONES = 1
      COUNT = CSHIFT (ONES, -1, 1) + CSHIFT (ONES, 1, 1) &
            + CSHIFT (ONES, -1, 2) + CSHIFT (ONES, 1, 2) &
            + CSHIFT (ONES, -1, 3) + CSHIFT (ONES, 1, 3)
      WHERE (.NOT. ISING) COUNT = 6 - COUNT
      THRESHOLD = 1.0
      WHERE (COUNT .EQ. 4) THRESHOLD = P (4)
      WHERE (COUNT .EQ. 5) THRESHOLD = P (5)
      WHERE (COUNT .EQ. 6) THRESHOLD = P (6)
      FLIPS = RAND (N) .LE. THRESHOLD
      WHERE (FLIPS) ISING = .NOT. ISING
   END DO

CONTAINS
    FUNCTION RAND (N)
       REAL RAND (N, N, N)
       CALL RANDOM_NUMBER (HARVEST = RAND)
       RETURN
    END FUNCTION RAND
END
