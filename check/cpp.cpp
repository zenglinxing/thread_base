#include<stdio.h>
#include<thread>
#include<mutex>
#include<shared_mutex>
#include<semaphore>
#include<condition_variable>

int main(int argc, char *argv[])
{
    std::counting_semaphore<5> cs(20);
    std::binary_semaphore bs(20);
    printf("%zu;%zu;%zu;%zu;%zu;%zu",
        sizeof(std::thread),
        sizeof(std::mutex),
        sizeof(std::mutex),
        sizeof(std::condition_variable),
        sizeof(std::shared_mutex),
        sizeof(cs)
    );
    return 0;
}