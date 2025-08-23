/* coding: utf-8 */
#include<math.h>
#include<stdlib.h>
#include<time.h>
#include<stdbool.h>
#include<threads.h>
#include"thread_base.h"

#ifdef _WIN32
#include<windows.h>
#elif defined(__APPLE__)
#include<sys/sysctl.h>
#else
#include<unistd.h>
#include<sys/sysinfo.h>
#include<sys/time.h>
#endif

typedef int (*thread_input_func)(void *);

Thread Thread_Create(void func(void*), void *param)
{
    madd_thread_base_triggered = true;
    thread_input_func tif = (thread_input_func)func;
    thrd_t *th = (thrd_t*)malloc(sizeof(thrd_t));
    thrd_create(th, tif, param);
    return th;
}

void Thread_Join(Thread th_)
{
    madd_thread_base_triggered = true;
    thrd_t *th = (thrd_t*)th_;
    int ret = thrd_join(*th, NULL);
    free(th);
}

void Thread_Detach(Thread th_)
{
    madd_thread_base_triggered = true;
    thrd_t *th=(thrd_t*)th_;
    int ret = thrd_detach(*th);
    free(th);
}

/* mutex */
void Mutex_Init(Mutex *m)
{
    madd_thread_base_triggered = true;
    mtx_t *mtx = (mtx_t*)m->buf;
    int ret = mtx_init(mtx, mtx_plain);
}

void Mutex_Destroy(Mutex *m)
{
    madd_thread_base_triggered = true;
    mtx_t *mtx=(mtx_t*)m->buf;
    mtx_destroy(mtx);
}

void Mutex_Lock(Mutex *m)
{
    madd_thread_base_triggered = true;
    mtx_t *mtx=(mtx_t*)m->buf;
    int ret = mtx_lock(mtx);
}

bool Mutex_Trylock(Mutex *m)
{
    madd_thread_base_triggered = true;
    mtx_t *mtx=(mtx_t*)m->buf;
    int ret = mtx_trylock(mtx);
    return ret == thrd_success;
}

void Mutex_Unlock(Mutex *m)
{
    madd_thread_base_triggered = true;
    mtx_t *mtx=(mtx_t*)m->buf;
    int ret = mtx_unlock(mtx);
}

/* condition variable */
void Condition_Variable_Init(Condition_Variable *cv)
{
    madd_thread_base_triggered = true;
    cnd_init((cnd_t*)cv->buf);
}

void Condition_Variable_Destroy(Condition_Variable *cv)
{
    madd_thread_base_triggered = true;
    cnd_destroy((cnd_t*)cv->buf);
}

void Condition_Variable_Wait(Condition_Variable *cv, Mutex *m)
{
    madd_thread_base_triggered = true;
    cnd_wait((cnd_t*)cv->buf, (mtx_t*)m->buf);
}

bool Condition_Variable_Timed_Wait(Condition_Variable *cv, Mutex *m, double wait_sec)
{
    madd_thread_base_triggered = true;
    if (wait_sec <= 0) return false;
    struct timespec time_now, time_out;
    timespec_get(&time_now, TIME_UTC);

    const uint64_t ns_count = 1e9; /* nano seconds in a second */
    int64_t wait_in_sec = floor(wait_sec), wait_nsec = round((wait_sec - wait_in_sec)*ns_count);
    uint64_t until_ns = wait_nsec + time_now.tv_nsec, until_s = wait_in_sec + time_now.tv_sec;
    if (until_ns >= ns_count){
        until_s += until_ns / ns_count;
        until_ns = until_ns % ns_count;
    }
    time_out.tv_nsec = until_ns;
    time_out.tv_sec = until_s;
    int res = cnd_timedwait((cnd_t*)cv->buf, (mtx_t*)m->buf, &time_out);
    return res == thrd_success;
}

void Condition_Variable_Wake(Condition_Variable *cv)
{
    madd_thread_base_triggered = true;
    cnd_signal((cnd_t*)cv->buf);
}

void Condition_Variable_Wake_All(Condition_Variable *cv)
{
    madd_thread_base_triggered = true;
    cnd_broadcast((cnd_t*)cv->buf);
}

uint64_t N_CPU_Thread(void)
{
    madd_thread_base_triggered = true;
#ifdef _WIN32
    SYSTEM_INFO si;
    GetSystemInfo(&si);
    return si.dwNumberOfProcessors;
#elif defined(__APPLE__)
    int count;
    size_t size = sizeof(count);
    if (sysctlbyname("hw.logicalcpu", &count, &size, NULL, 0) != 0) 
        return 1;
    return count;
#else
    uint64_t n_core = sysconf(_SC_NPROCESSORS_ONLN);
    return (n_core) ? n_core : 1;
#endif
}