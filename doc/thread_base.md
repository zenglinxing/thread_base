Thread Base
===

Author: Lin-Xing Zeng
---

thread_base is a C-interface library aims to provide a set of unified interfaces for multiple platforms. Since it is annoying for developers to remember different multithread API, thread_base paves the way of cross-platform.

Statistics of sizes
---

Windows

| type | size |
| ---- | ---- |
| HANDLE | 8 |
| CRYTICAL_SECTION | 8 |
| CONDITION_VARIABLE | 8 |
| SEMAPHORE | 4 |

MinGW 15.1 pthread

| type | size |
| ---- | ---- |
| pthread_t | 8 |
| pthread_mutex_t | 8 |
| pthread_cond_t | 8 |
| pthread_rwlock_t | 8 |
| pthread_semaphore_t | 8 |

MinGW 15.1 C++

| type | size |
| ---- | ---- |
| std::thread | 8 |
| std::mutex | 40 |
| std::condition_variable | 8 |
| std::shared_mutex | 8 |
| std::counting_semaphore | 8 |

Linux (Ubuntu 22.04) GCC 11 pthread

| type | size |
| ---- | ---- |
| pthread_t | 8 |
| pthread_mutex_t | 40 |
| pthread_cond_t | 48 |
| pthread_rwlock_t | 56 |
| pthread_semaphore_t | 32 |

Linux (Ubuntu 22.04) GCC 11 C++

| type | size |
| ---- | ---- |
| pthread_t | 8 |
| pthread_mutex_t | 40 |
| pthread_cond_t | 48 |
| pthread_rwlock_t | 56 |
| pthread_semaphore_t | 4 |

Linux (Ubuntu 22.04) GCC 11 C standard

| type | size |
| ---- | ---- |
| pthread_t | 8 |
| pthread_mutex_t | 40 |
| pthread_cond_t | 48 |
| pthread_rwlock_t | 88 |