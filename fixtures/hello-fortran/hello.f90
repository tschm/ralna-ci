program hello
  implicit none
  integer :: i, total
  total = 0
  do i = 1, 10
    total = total + i
  end do
  if (total /= 55) error stop 1
  write(*, '(a, i0)') 'hello from ralna-ci: ', total
end program hello
