/* coding: utf-8 */
#include<stdlib.h>
#include<thread>
#include<mutex>
#include<shared_mutex>
#include<condition_variable>
#include<chrono>
#include<new>
#include<stdio.h>
#include<stdbool.h>
extern "C"{
#include"thread_base.h"
}

extern "C"{

void Thread_Create(Thread *th, void func(void*), void *param)
{
    new (th->buf) std::thread(func, param);
}

void Thread_Join(Thread *th_)
{
    auto th=reinterpret_cast<std::thread*>(th_->buf);
    if (th->joinable()){
        th->join();
    }
}

void Thread_Detach(Thread *th_)
{
    auto th=reinterpret_cast<std::thread*>(th_->buf);
    th->detach();
}

/* mutex */
void Mutex_Init(Mutex *m)
{
    new (m->buf) std::mutex();
}

void Mutex_Destroy(Mutex *m)
{
    reinterpret_cast<std::mutex*>(m->buf)->~mutex();
}

void Mutex_Lock(Mutex *m)
{
    reinterpret_cast<std::mutex*>(m->buf)->lock();
}

bool Mutex_Trylock(Mutex *m)
{
    return reinterpret_cast<std::mutex*>(m->buf)->try_lock();
}

void Mutex_Unlock(Mutex *m)
{
    reinterpret_cast<std::mutex*>(m->buf)->unlock();
}

/* condition variable */
void Condition_Variable_Init(Condition_Variable *cv)
{
    new (cv->buf) std::condition_variable();
}

void Condition_Variable_Destroy(Condition_Variable *cv)
{
    reinterpret_cast<std::condition_variable*>(cv->buf)->~condition_variable();
}

void Condition_Variable_Wait(Condition_Variable *cv, Mutex *m)
{
    auto& mutex_ref = *reinterpret_cast<std::mutex*>(m->buf);
    std::unique_lock<std::mutex> lock(mutex_ref, std::adopt_lock);
    reinterpret_cast<std::condition_variable*>(cv->buf)->wait(lock);
    lock.release();
}

bool Condition_Variable_Timed_Wait(Condition_Variable *cv, Mutex *m, double wait_sec)
{
    auto timeout = std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::duration<double>(wait_sec));
    auto& mutex_ref = *reinterpret_cast<std::mutex*>(m->buf);
    std::unique_lock<std::mutex> lock(mutex_ref, std::adopt_lock);
    auto res = reinterpret_cast<std::condition_variable*>(cv->buf)->wait_for(lock, timeout);
    lock.release();
    return res != std::cv_status::timeout;
}

void Condition_Variable_Wake(Condition_Variable *cv)
{
    reinterpret_cast<std::condition_variable*>(cv->buf)->notify_one();
}

void Condition_Variable_Wake_All(Condition_Variable *cv)
{
    reinterpret_cast<std::condition_variable*>(cv->buf)->notify_all();
}

/* read-write lock */
void RWLock_Init(RWLock *rw)
{
    new (rw->buf) std::shared_mutex();
}

void RWLock_Destroy(RWLock *rw)
{
    reinterpret_cast<std::shared_mutex*>(rw->buf)->~shared_mutex();
}

void RWLock_Read_Lock(RWLock *rw)
{
    reinterpret_cast<std::shared_mutex*>(rw->buf)->lock_shared();
}

bool RWLock_Try_Read_Lock(RWLock *rw)
{
    return reinterpret_cast<std::shared_mutex*>(rw->buf)->try_lock_shared();
}

void RWLock_Write_Lock(RWLock *rw)
{
    reinterpret_cast<std::shared_mutex*>(rw->buf)->lock();
}

bool RWLock_Try_Write_Lock(RWLock *rw)
{
    return reinterpret_cast<std::shared_mutex*>(rw->buf)->try_lock();
}

void RWLock_Read_Unlock(RWLock *rw)
{
    reinterpret_cast<std::shared_mutex*>(rw->buf)->unlock_shared();
}

void RWLock_Write_Unlock(RWLock *rw)
{
    reinterpret_cast<std::shared_mutex*>(rw->buf)->unlock();
}

uint64_t N_CPU_Thread(void)
{
    return std::thread::hardware_concurrency();
}


}