! coding: utf-8
module global_vars
    use thread_base

    type thread_param
        integer*8 :: id
    end type

    type(Mutex) :: m
    integer*8 :: count=0
end module

program main
    use thread_base
    use global_vars

    interface
        subroutine print_mutex(param)
            use global_vars
            class(*), pointer, intent(inout) :: param
        end subroutine
    end interface

    integer*8 :: n_thread, i_thread
    type(Thread), allocatable :: th(:)
    type(thread_param), allocatable, target :: param(:)

    call Mutex_Init(m)

    n_thread = N_CPU_Thread()
    write(*, *) 'n thread:', n_thread

    allocate(th(n_thread), param(n_thread))
    do i_thread = 1, n_thread, 1
        param(i_thread)%id = i_thread
        call Thread_Create(th(i_thread), print_mutex, param(i_thread))
        !write(*, *) 'i thread:', i_thread
        !write(*, *) 'thread:', i_thread, 'thread ptr:', th(i_thread)%ptr
    end do

    write(*, *) 'joining'
    do i_thread = 1, n_thread, 1
        write(*, *) 'joining id:', i_thread
        call Thread_Join(th(i_thread))
    end do

    call Mutex_Destroy(m)
    deallocate(th, param)
    stop
end program main

subroutine print_mutex(param_)
    use global_vars
    class(*), pointer, intent(inout) :: param_
    type(thread_param), pointer :: param

    select type (p => param_)
    type is (thread_param)
        param => p
        call Mutex_Lock(m)
        count = count + 1
        write(*, *) 'thread id:', param%id, 'count=', count
        call Mutex_Unlock(m)
    end select
    ! 添加延迟避免线程饥饿
    !call sleep(1) 
end subroutine