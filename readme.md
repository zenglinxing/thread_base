thread base
===

Author: Lin-Xing Zeng

This is a temporary library for my other repositories & projects. It aims to create a unified multithreading C lib interfaces on different platforms.

Building
---

```bash
cd src/
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release [-DTHREAD_API=<C++/pthread/Windows>] [-DENABLE_FORTRAN_MULTITHREAD=ON]
cmake --build .
```

Note: As a temporary library, it could not be found by `find_package()` from CMake after installing.

