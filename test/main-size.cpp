#include<stdio.h>
#include<thread>
#include<mutex>
#include<condition_variable>

int main(int argc, char *argv[])
{
    printf("size of thread:\t%d\n", sizeof(std::thread));
    printf("size of mutex:\t%d\n", sizeof(std::mutex));
    printf("size of conditional variable:\t%d\n", sizeof(std::condition_variable));
    return 0;
}