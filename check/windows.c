#include<stdio.h>
#include<windows.h>

int main(int argc, char *argv[])
{
    printf("%zu;%zu;%zu;%zu;%zu;%zu",
        sizeof(HANDLE),
        sizeof(CRITICAL_SECTION),
        sizeof(HANDLE),
        sizeof(CONDITION_VARIABLE),
        sizeof(SRWLOCK),
        sizeof(HANDLE)
    );
    return 0;
}