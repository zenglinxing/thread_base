module thread_base
    use, intrinsic :: iso_c_binding

    public :: Thread, Mutex, Condition_Variable, RWLock, &
              c_thread_func, &
              Thread_Create, Thread_Join, Thread_Detach, &
              Mutex_Init, Mutex_Destroy, Mutex_Lock, Mutex_Trylock, Mutex_Unlock, &
              Condition_Variable_Init, Condition_Variable_Destroy, Condition_Variable_Wait, &
              Condition_Variable_Timed_Wait, Condition_Variable_Wake, Condition_Variable_Wake_All, &
              RWLock_Init, RWLock_Destroy, RWLock_Read_Lock, RWLock_Try_Read_Lock, &
              RWLock_Write_Lock, RWLock_Try_Write_Lock, RWLock_Read_Unlock, RWLock_Write_Unlock, &
              N_CPU_Thread

    private :: Thread_Create_C, c_adapter, &
               THREAD_BASE_THREAD_LEN, &
               THREAD_BASE_MUTEX_LEN, THREAD_BASE_CONDITION_VARIABLE_LEN, &
               THREAD_BASE_RWLOCK_LEN

    integer, parameter :: THREAD_BASE_THREAD_LEN = 192
    integer, parameter :: THREAD_BASE_MUTEX_LEN = 80
    integer, parameter :: THREAD_BASE_CONDITION_VARIABLE_LEN = 72
    integer, parameter :: THREAD_BASE_RWLOCK_LEN = 200

    type, bind(C) :: Thread
        character(kind=c_char) :: buf(THREAD_BASE_THREAD_LEN)
    end type Thread

    type, bind(C) :: Mutex
        character(kind=c_char) :: buf(THREAD_BASE_MUTEX_LEN)
    end type Mutex

    type, bind(C) :: Condition_Variable
        character(kind=c_char) :: buf(THREAD_BASE_CONDITION_VARIABLE_LEN)
    end type Condition_Variable

    type, bind(C) :: RWLock
        character(kind=c_char) :: buf(THREAD_BASE_RWLOCK_LEN)
    end type RWLock

    abstract interface
        subroutine c_thread_func(param) bind(C)
            import :: c_ptr
            type(c_ptr), value :: param
        end subroutine c_thread_func
    end interface

    abstract interface
        subroutine fortran_thread_func(param)
            class(*), pointer, intent(inout) :: param  ! Fortran无类型指针参数
        end subroutine fortran_thread_func
    end interface

    type :: Polymorphic_Wrapper
        class(*), pointer :: data => null()  ! 存储用户的多态参数
    end type Polymorphic_Wrapper

    type :: Thread_Func_Adapter
        procedure(fortran_thread_func), pointer, nopass :: fortran_func => null()
        type(Polymorphic_Wrapper) :: wrapper  ! 包装用户的多态参数
    end type Thread_Func_Adapter

    type :: Thread_Func_Adapter_Ptr
        type(Thread_Func_Adapter), pointer :: ptr => null()
    end type Thread_Func_Adapter_Ptr

    ! declarations of C function interfaces
    interface
        ! thread
        subroutine Thread_Create_C(thrd, func, param) bind(C, name='Thread_Create')
            import :: c_ptr, c_thread_func, Thread
            type(Thread), intent(inout) :: thrd
            procedure(c_thread_func) :: func
            type(c_ptr), value :: param
        end subroutine Thread_Create_C

        subroutine Thread_Join(th) bind(C, name='Thread_Join')
            import :: Thread
            type(Thread), intent(inout) :: th
        end subroutine Thread_Join

        subroutine Thread_Detach(th) bind(C, name='Thread_Detach')
            import :: Thread
            type(Thread), intent(inout) :: th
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
            integer(c_int64_t) :: N_CPU_Thread_C
        end function N_CPU_Thread
    end interface

contains
    subroutine c_adapter(param)! bind(C)
        type(c_ptr), value :: param
        type(Thread_Func_Adapter_Ptr), pointer :: adapter_ptr
        class(*), pointer :: fortran_param

        call c_f_pointer(param, adapter_ptr)

        if (associated(adapter_ptr%ptr%fortran_func)) then
            fortran_param => adapter_ptr%ptr%wrapper%data
            call adapter_ptr%ptr%fortran_func(fortran_param)
        end if

        ! 仅释放适配器内容，不释放适配器指针本身
        if (associated(adapter_ptr%ptr)) then
            if (associated(adapter_ptr%ptr%wrapper%data)) then
                deallocate(adapter_ptr%ptr%wrapper%data)
            end if
            deallocate(adapter_ptr%ptr)
        end if
        nullify(adapter_ptr%ptr)  ! 防止悬空指针
    end subroutine c_adapter

    subroutine Thread_Create(thrd, func, param)
        procedure(fortran_thread_func) :: func
        class(*), intent(in), target :: param
        type(Thread) :: thrd
        type(c_ptr) :: c_param
        type(Thread_Func_Adapter_Ptr), pointer :: adapter_ptr

        ! 在堆上分配适配器
        allocate(adapter_ptr)
        allocate(adapter_ptr%ptr)

        adapter_ptr%ptr%fortran_func => func
        allocate(adapter_ptr%ptr%wrapper%data, source=param)  ! 关键修复：复制参数

        c_param = c_loc(adapter_ptr)
        call Thread_Create_C(thrd, c_adapter, c_param)
    end subroutine Thread_Create

    !subroutine Thread_Join(th_)
    !    type(Thread), value :: th_
    !    type(Thread_Func_Adapter_Ptr), pointer :: adapter_ptr

        ! 获取适配器指针
    !    call c_f_pointer(th_%ptr, adapter_ptr)

        ! 实际join操作
    !    call Thread_Join_C(th_)
    !end subroutine Thread_Join

end module thread_base