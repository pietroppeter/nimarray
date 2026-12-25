! Runs the subroutine of ising.f90 on a cube of 12 by 12 by 12 and prints, after some turns, how
! many spins are up and how many pairs of neighbours agree. DRAW gives the random numbers of a
! generator small enough to write in any language: Lehmer's, with the multiplier 16807.
SUBROUTINE DRAW (N, R)
  INTEGER, PARAMETER :: LONG = SELECTED_INT_KIND (18)
  INTEGER N
  REAL R (N, N, N)
  INTEGER (LONG), SAVE :: STATE = 1
  DO K = 1, N
    DO J = 1, N
      DO I = 1, N
        STATE = MOD (16807 * STATE, 2147483647_LONG)
        R (I, J, K) = REAL (REAL (STATE, KIND (1D0)) / 2147483647D0)
      END DO
    END DO
  END DO
END

PROGRAM RUN
  INTEGER, PARAMETER :: N = 12
  LOGICAL ISING (N, N, N)
  REAL START (N, N, N)
  REAL :: P (6) = (/ 0.0, 0.0, 0.0, 0.125, 0.015625, 0.001953125 /)
  INTEGER DONE, NEXT, ALIKE
  INTEGER :: STOPS (6) = (/ 0, 1, 2, 20, 21, 200 /)
  CALL DRAW (N, START)
  ISING = START .LT. 0.5
  DONE = 0
  DO NEXT = 1, SIZE (STOPS)
    CALL TRANSITION (N, ISING, STOPS (NEXT) - DONE, P)
    DONE = STOPS (NEXT)
    ALIKE = 0
    DO L = 1, 3
      ALIKE = ALIKE + COUNT (ISING .EQV. CSHIFT (ISING, 1, L))
    END DO
    PRINT '(A, I0, A, I0, A, I0, A)', '  Turn(turn: ', DONE, ', up: ', COUNT (ISING), ', alike: ', ALIKE, '),'
  END DO
END
