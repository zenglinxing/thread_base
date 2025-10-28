#include<stdio.h>
#include<pthread.h>
#include<semaphore.h>

int main(int argc, char *argv[])
{
    printf("%zu;%zu;%zu;%zu;%zu;%zu",
        sizeof(pthread_t),
        sizeof(pthread_mutex_t),
        sizeof(pthread_mutex_t),
        sizeof(pthread_cond_t),
        sizeof(pthread_rwlock_t),
        sizeof(sem_t)
    );
    return 0;
}