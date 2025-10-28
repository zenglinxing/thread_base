#include<stdio.h>
#include<threads.h>

int main(int argc, char *argv[])
{
    printf("%zu;%zu;%zu;%zu;%zu;%zu",
        sizeof(thrd_t),
        sizeof(mtx_t),
        0,
        sizeof(cnd_t),
        0,
        0
    );
    return 0;
}
