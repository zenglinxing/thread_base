#include<stdio.h>
#include<thread>
#include<mutex>

struct Param{
    int a, ret;
};

void thread_func(struct Param *param)
{
    param->ret = param->a + 1;
}

int main(int argc, char *argv[])
{
    struct Param param;
    param.a=2;
    std::thread t1(thread_func, &param);
    printf("sizeof thread:\t%d\n", sizeof(t1));
    printf("pointer t1:\t%p\n", &t1);
    t1.join();
    printf("a:\t%d\n", param.a);
    printf("ret:\t%d\n", param.ret);
    return 0;
}