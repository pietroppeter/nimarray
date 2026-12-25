! The examples of the Fortran 90 standard, run: each comes from its notes on arrays (C.13) or
! from the description of a function (13.13). The code between a line `! ---- name` and the call
! that shows its answer is what the page prints. run_fortran.sh runs it, and writes the answers
! to answers.nim.
module showing
  implicit none
  integer, parameter :: dp = kind(1d0)
  interface show
    module procedure int0, int1, int2, real0, real1, bool0
  end interface
contains
  subroutine line(name, shp, text)
    character(*), intent(in) :: name, shp, text
    print '(7a)', '  Answer(name: "', name, '", shape: "', trim(shp), '", numbers: "', trim(text), '"),'
  end subroutine
  subroutine int1(name, a)
    character(*), intent(in) :: name
    integer, intent(in) :: a(:)
    character(40) :: shp
    character(400) :: text
    write (shp, '(i0)') size(a)
    write (text, '(*(i0, 1x))') a
    call line(name, shp, text)
  end subroutine
  subroutine int0(name, a)
    character(*), intent(in) :: name
    integer, intent(in) :: a
    character(400) :: text
    write (text, '(i0)') a
    call line(name, '', text)
  end subroutine
  ! a matrix is written a row at a time, which is not the order Fortran keeps it in
  subroutine int2(name, a)
    character(*), intent(in) :: name
    integer, intent(in) :: a(:, :)
    character(40) :: shp
    character(400) :: text
    write (shp, '(i0, 1x, i0)') shape(a)
    write (text, '(*(i0, 1x))') transpose(a)
    call line(name, shp, text)
  end subroutine
  subroutine real0(name, a)
    character(*), intent(in) :: name
    real(dp), intent(in) :: a
    character(400) :: text
    write (text, '(es24.16)') a
    call line(name, '', adjustl(text))
  end subroutine
  subroutine real1(name, a)
    character(*), intent(in) :: name
    real(dp), intent(in) :: a(:)
    character(40) :: shp
    character(400) :: text
    write (shp, '(i0)') size(a)
    write (text, '(*(es24.16, 1x))') a
    call line(name, shp, adjustl(text))
  end subroutine
  subroutine bool0(name, a)
    character(*), intent(in) :: name
    logical, intent(in) :: a
    call int0(name, merge(1, 0, a))
  end subroutine
end module

program examples
  use showing
  implicit none
  integer :: I, K
  integer, parameter :: N = 6
  integer :: V (6) = (/ 1, 2, 3, 4, 5, 6 /), B (10) = (/ (I, I = 1, 10) /)
  integer :: Z (5, 7), T (3, 4), M (3, 3), G (3, 3), L (3, 4), E (3, 3), U (3) = (/ 1, 3, 2 /), W (4) = (/ 2, 1, 1, 3 /)
  integer :: TS (2, 3), FS (2, 3), P (2, 3), Q (3, 2)
  logical :: MASK (2, 3), ABOVE (3, 4), S (3, 3)
  real(dp) :: A (4) = (/ 0.5_dp, 0.004_dp, -0.25_dp, 0.002_dp /), X (4) = (/ 0.1_dp, 0.2_dp, 0.3_dp, 0.4_dp /)
  real(dp) :: C (2, 3), R (3, 4), H (7) = (/ 0.0_dp, -0.1_dp, 0.2_dp, 0.3_dp, 0.2_dp, -0.1_dp, 0.0_dp /), Y (4)

  Z = transpose (reshape ((/ (I, I = 0, 34) /), (/ 7, 5 /)))
  T = transpose (reshape ((/ 85, 76, 90, 60, 71, 45, 50, 80, 66, 45, 21, 55 /), (/ 4, 3 /)))
  M = transpose (reshape ((/ 1, 2, 3, 4, 5, 6, 7, 8, 9 /), (/ 3, 3 /)))
  G = transpose (reshape ((/ 0, 0, 0, 9, 0, 0, 0, 0, 7 /), (/ 3, 3 /)))
  L = transpose (reshape ((/ 0, -5, 8, -3, 3, 4, -1, 2, 1, 5, 6, -4 /), (/ 4, 3 /)))
  E = 0
  E (1, 1) = 1; E (2, 2) = 1; E (3, 3) = 1
  S = reshape ((/ .false., .true., .false., .true., .false., .false., .false., .false., .true. /), (/ 3, 3 /))
  TS = transpose (reshape ((/ 1, 6, 5, 2, 4, 6 /), (/ 3, 2 /)))
  FS = transpose (reshape ((/ 0, 3, 2, 7, 4, 8 /), (/ 3, 2 /)))
  MASK = transpose (reshape ((/ .true., .false., .true., .false., .false., .true. /), (/ 3, 2 /)))
  P = transpose (reshape ((/ 1, 2, 3, 2, 3, 4 /), (/ 3, 2 /)))
  Q = transpose (reshape ((/ 1, 2, 2, 3, 3, 4 /), (/ 2, 3 /)))
  C = transpose (reshape ((/ 1.0_dp, 2.0_dp, 3.0_dp, 4.0_dp, 5.0_dp, 6.0_dp /), (/ 3, 2 /)))
  R = transpose (reshape ((/ 1.0_dp, 2.0_dp, -3.0_dp, 4.0_dp, 2.0_dp, -3.0_dp, 4.0_dp, -5.0_dp, 3.0_dp, 4.0_dp, &
                             -5.0_dp, 6.0_dp /), (/ 4, 3 /)))
  ABOVE = T .GT. SUM (T) / SIZE (T)

  call show('fourier', &
    ! ---- fourier
    SUM (A * COS (X))                              &
  )
  call show('horner', &
    ! ---- horner
    R (:, 1) + X (3) * (R (:, 2) + X (3) * (R (:, 3) + X (3) * R (:, 4))) &
  )
  call show('sumOfProducts', &
    ! ---- sumOfProducts
    SUM (PRODUCT (C, DIM = 1))                     &
  )
  call show('productOfSums', &
    ! ---- productOfSums
    PRODUCT (SUM (C, DIM = 2))                     &
  )
  call show('residuals', &
    ! ---- residuals
    SUM ((X - SUM (X) / SIZE (X)) ** 2)            &
  )
  call show('factorial', &
    ! ---- factorial
    PRODUCT ((/ (K, K = 2, N) /))                  &
  )
  call show('largestRow', &
    ! ---- largestRow
    MAXVAL (SUM (ABS (R), DIM = 2))                &
  )
  call show('timesMatrix', &
    ! ---- timesMatrix
    MATMUL (P, Q)                                  &
  )
  call show('topScores', &
    ! ---- topScores
    MAXVAL (T, DIM = 2)                            &
  )
  call show('howManyAbove', &
    ! ---- howManyAbove
    COUNT (T .GT. SUM (T) / SIZE (T))              &
  )
  call show('oneAllAbove', &
    ! ---- oneAllAbove
    ANY (ALL (ABOVE, DIM = 2))                     &
  )
  call show('chosen', &
    ! ---- chosen
    MERGE (TS, FS, MASK)                           &
  )
  call show('gathered', &
    ! ---- gathered
    PACK (G, MASK = G .NE. 0)                      &
  )
  call show('backwards', &
    ! ---- backwards
    B (9 : 1 : -2)                                 &
  )
  Y = 0
  ! ---- logarithms
  WHERE (A .GT. 0) Y = LOG (A)
  call show('logarithms', Y)
  call show('shifted', &
    ! ---- shifted
    CSHIFT (V, SHIFT = 2)                          &
  )

  call show('smallTerms', &
    ! ---- smallTerms
    SUM (A * COS (X), MASK = ABS (A) .LT. 0.01)    &
  )
  call show('positives', &
    ! ---- positives
    SUM (H, MASK = H .GT. 0.0)                     &
  )
  call show('lowestAbove', &
    ! ---- lowestAbove
    MINVAL (T, MASK = ABOVE)                       &
  )
  call show('whereLargest', &
    ! ---- whereLargest
    MAXLOC (L, MASK = L .LT. 6)                    &
  )
  call show('shiftedEach', &
    ! ---- shiftedEach
    CSHIFT (M, SHIFT = (/ -1, 1, 0 /), DIM = 2)    &
  )
  call show('shiftedOff', &
    ! ---- shiftedOff
    EOSHIFT (V, SHIFT = -2, BOUNDARY = 99)         &
  )
  call show('gatheredPadded', &
    ! ---- gatheredPadded
    PACK (G, G .NE. 0, VECTOR = (/ 2, 4, 6, 8, 10, 12 /)) &
  )
  call show('scattered', &
    ! ---- scattered
    UNPACK ((/ 1, 2, 3 /), MASK = S, FIELD = E)    &
  )
  call show('copies', &
    ! ---- copies
    SPREAD ((/ 2, 3, 4 /), DIM = 1, NCOPIES = 3)   &
  )
  call show('padded', &
    ! ---- padded
    RESHAPE ((/ 1, 2, 3, 4, 5, 6 /), (/ 2, 4 /), (/ 0, 0 /), (/ 2, 1 /)) &
  )
  call show('byColumns', &
    ! ---- byColumns
    RESHAPE ((/ 1, 2, 3, 4, 5, 6 /), (/ 2, 3 /))   &
  )
  call show('rowsAndColumns', &
    ! ---- rowsAndColumns
    Z (U, W)                                       &
  )
end program
