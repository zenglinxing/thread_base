module thread_base
    use, intrinsic :: iso_c_binding
    implicit none

    public :: Thread, Mutex, Condition_Variable, RWLock, &
              c_thread_func, &
              Thread_Create, Thread_Join, Thread_Detach, &
              Mutex_Init, Mutex_Destroy, Mutex_Lock, Mutex_Trylock, Mutex_Unlock, &
              Condition_Variable_Init, Condition_Variable_Destroy, Condition_Variable_Wait, &
              Condition_Variable_Timed_Wait, Condition_Variable_Wake, Condition_Variable_Wake_All, &
              RWLock_Init, RWLock_Destroy, RWLock_Read_Lock, RWLock_Try_Read_Lock, &
              RWLock_Write_Lock, RWLock_Try_Write_Lock, RWLock_Read_Unlock, RWLock_Write_Unlock, &
              N_CPU_Thread, &
              MADD_THREAD_BASE_MUTEX_LEN, MADD_THREAD_BASE_CONDITION_VARIABLE_LEN, MADD_THREAD_BASE_RWLOCK_LEN

    integer, parameter :: MADD_THREAD_BASE_MUTEX_LEN = 80
    integer, parameter :: MADD_THREAD_BASE_CONDITION_VARIABLE_LEN = 72
    integer, parameter :: MADD_THREAD_BASE_RWLOCK_LEN = 200

    type, bind(C) :: Thread
        type(c_ptr) :: ptr = c_null_ptr
    end type Thread

    type, bind(C) :: Mutex
        character(kind=c_char) :: buf(MADD_THREAD_BASE_MUTEX_LEN)
    end type Mutex

    type, bind(C) :: Condition_Variable
        character(kind=c_char) :: buf(MADD_THREAD_BASE_CONDITION_VARIABLE_LEN)
    end type Condition_Variable

    type, bind(C) :: RWLock
        character(kind=c_char) :: buf(MADD_THREAD_BASE_RWLOCK_LEN)
    end type RWLock

    abstract interface
        subroutine c_thread_func(param) bind(C)
            import :: c_ptr
            type(c_ptr), intent(in) :: param
        end subroutine c_thread_func
    end interface

    ! declarations of C function interfaces
    interface
        ! thread
        function Thread_Create(func, param) bind(C, name='Thread_Create')
            import :: c_ptr, c_thread_func, Thread
            type(Thread) :: Thread_Create
            procedure(c_thread_func), pointer, intent(in) :: func
            type(c_ptr), intent(in) :: param
        end function Thread_Create

        subroutine Thread_Join(th) bind(C, name='Thread_Join')
            import :: Thread
            type(Thread), intent(in) :: th
        end subroutine Thread_Join

        subroutine Thread_Detach(th) bind(C, name='Thread_Detach')
            import :: Thread
            type(Thread), intent(in) :: th
        end subroutine Thread_Detach

        ! mutex
        subroutine Mutex_Init(m) bind(C, name='Mutex_Init')
            import :: Mutex
            type(Mutex), intent(inout) :: m
        end subroutine Mutex_Init

        subroutine Mutex_Destroy(m) bind(C, name='Mutex_Destroy')
            import :: Mutex
            type(Mutex), intent(inout) :: m
        end subroutine Mutex_Destroy

        subroutine Mutex_Lock(m) bind(C, name='Mutex_Lock')
            import :: Mutex
            type(Mutex), intent(inout) :: m
        end subroutine Mutex_Lock

        function Mutex_Trylock(m) bind(C, name='Mutex_Trylock')
            import :: Mutex, c_bool
            logical(c_bool) :: Mutex_Trylock
            type(Mutex), intent(inout) :: m
        end function Mutex_Trylock

        subroutine Mutex_Unlock(m) bind(C, name='Mutex_Unlock')
            import :: Mutex
            type(Mutex), intent(inout) :: m
        end subroutine Mutex_Unlock

        ! condition variable
        subroutine Condition_Variable_Init(cv) bind(C, name='Condition_Variable_Init')
            import :: Condition_Variable
            type(Condition_Variable), intent(inout) :: cv
        end subroutine Condition_Variable_Init

        subroutine Condition_Variable_Destroy(cv) bind(C, name='Condition_Variable_Destroy')
            import :: Condition_Variable
            type(Condition_Variable), intent(inout) :: cv
        end subroutine Condition_Variable_Destroy

        subroutine Condition_Variable_Wait(cv, m) bind(C, name='Condition_Variable_Wait')
            import :: Condition_Variable, Mutex
            type(Condition_Variable), intent(inout) :: cv
            type(Mutex), intent(inout) :: m
        end subroutine Condition_Variable_Wait

        function Condition_Variable_Timed_Wait(cv, m, wait_sec) bind(C, name='Condition_Variable_Timed_Wait')
            import :: Condition_Variable, Mutex, c_double, c_bool
            logical(c_bool) :: Condition_Variable_Timed_Wait
            type(Condition_Variable), intent(inout) :: cv
            type(Mutex), intent(inout) :: m
            real(c_double), intent(in), value :: wait_sec
        end function Condition_Variable_Timed_Wait

        subroutine Condition_Variable_Wake(cv) bind(C, name='Condition_Variable_Wake')
            import :: Condition_Variable
            type(Condition_Variable), intent(inout) :: cv
        end subroutine Condition_Variable_Wake

        subroutine Condition_Variable_Wake_All(cv) bind(C, name='Condition_Variable_Wake_All')
            import :: Condition_Variable
            type(Condition_Variable), intent(inout) :: cv
        end subroutine Condition_Variable_Wake_All

        ! read-write lock
        subroutine RWLock_Init(rw) bind(C, name='RWLock_Init')
            import :: RWLock
            type(RWLock), intent(inout) :: rw
        end subroutine RWLock_Init

        subroutine RWLock_Destroy(rw) bind(C, name='RWLock_Destroy')
            import :: RWLock
            type(RWLock), intent(inout) :: rw
        end subroutine RWLock_Destroy

        subroutine RWLock_Read_Lock(rw) bind(C, name='RWLock_Read_Lock')
            import :: RWLock
            type(RWLock), intent(inout) :: rw
        end subroutine RWLock_Read_Lock

        function RWLock_Try_Read_Lock(rw) bind(C, name='RWLock_Try_Read_Lock')
            import :: RWLock, c_bool
            logical(c_bool) :: RWLock_Try_Read_Lock
            type(RWLock), intent(inout) :: rw
        end function RWLock_Try_Read_Lock

        subroutine RWLock_Write_Lock(rw) bind(C, name='RWLock_Write_Lock')
            import :: RWLock
            type(RWLock), intent(inout) :: rw
        end subroutine RWLock_Write_Lock

        function RWLock_Try_Write_Lock(rw) bind(C, name='RWLock_Try_Write_Lock')
            import :: RWLock, c_bool
            logical(c_bool) :: RWLock_Try_Write_Lock
            type(RWLock), intent(inout) :: rw
        end function RWLock_Try_Write_Lock

        subroutine RWLock_Read_Unlock(rw) bind(C, name='RWLock_Read_Unlock')
            import :: RWLock
            type(RWLock), intent(inout) :: rw
        end subroutine RWLock_Read_Unlock

        subroutine RWLock_Write_Unlock(rw) bind(C, name='RWLock_Write_Unlock')
            import :: RWLock
            type(RWLock), intent(inout) :: rw
        end subroutine RWLock_Write_Unlock

        ! CPU threads
        function N_CPU_Thread() bind(C, name='N_CPU_Thread')
            import :: c_int64_t
            integer(c_int64_t) :: N_CPU_Thread
        end function N_CPU_Thread
    end interface

end module thread_base