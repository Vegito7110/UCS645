UCS645 Lab 2: OpenMP Performance Analysis Report
================================================

**Course:** Parallel Computing (UCS645)

**Lab:** Performance Evaluation of OpenMP Programs using Parallel Performance Metrics

**Name:** Adwik Gupta

**System Configuration:** Multi-core system, up to 16 threads tested

* * * * *

Table of Contents
-----------------

1.  [Executive Summary](https://www.google.com/search?q=%23executive-summary)

2.  [Experimental Programs](https://www.google.com/search?q=%23experimental-programs)

3.  [Performance Analysis](https://www.google.com/search?q=%23performance-analysis)

    -   [3.1 Execution Time & Speedup (Experiment 1)](https://www.google.com/search?q=%2331-execution-time--speedup-experiment-1)

    -   [3.2 Strong and Weak Scaling (eg3)](https://www.google.com/search?q=%2332-strong-and-weak-scaling-eg3)

    -   [3.3 Scheduling Strategies (eg4, eg9)](https://www.google.com/search?q=%2333-scheduling-strategies-eg4-eg9)

    -   [3.4 Synchronization Methods (eg5, eg10, eg11)](https://www.google.com/search?q=%2334-synchronization-methods-eg5-eg10-eg11)

    -   [3.5 False Sharing (eg6, eg12, eg13)](https://www.google.com/search?q=%2335-false-sharing-eg6-eg12-eg13)

    -   [3.6 Memory Bandwidth Saturation (eg7, eg14)](https://www.google.com/search?q=%2336-memory-bandwidth-saturation-eg7-eg14)

    -   [3.7 Cache Tiling (eg8)](https://www.google.com/search?q=%2337-cache-tiling-eg8)

4.  [Key Findings and Trends](https://www.google.com/search?q=%23key-findings-and-trends)

5.  [Conclusions](https://www.google.com/search?q=%23conclusions)

* * * * *

Executive Summary
-----------------

This report documents the performance evaluation of various OpenMP parallel programs. By testing a suite of 14 examples across 8 different experiments, we mapped the scaling, overhead, and memory constraints of the system.

**Key Results:**

-   **Vector Addition:** Achieved a peak speedup of 3.45x at 4 threads, after which memory contention caused performance degradation.

-   **Synchronization:** The reduction clause proved to be highly optimized, executing approximately 401x faster than critical sections in high-iteration workloads.

-   **False Sharing:** Cache-line padding resolved severe L1 cache invalidations, providing up to an 11.6x performance boost.

-   **Memory Bandwidth:** The system hit a "Memory Wall" at 11 cores, capping out at 18.03 GB/s.

-   **Cache Utilization:** Cache tiling (blocking) resulted in a 1.32x speedup by reusing L2/L3 cache data effectively.

* * * * *

Experimental Programs
---------------------

| **Program** | **Focus Area** | **Key Measurement** |
| --- | --- | --- |
| **Experiment 1** | Execution Time |

Speedup vs threads using `omp_get_wtime()`

 |
| **eg3** | Scaling Laws |

Strong vs Weak scaling performance

 |
| **eg4, eg9** | Scheduling |

Static vs Dynamic on load-imbalanced loops

 |
| **eg5, eg10, eg11** | Synchronization |

Critical, Atomic, and Reduction overhead

 |
| **eg6, eg12, eg13** | False Sharing |

Padded vs unpadded structures

 |
| **eg7, eg14** | Memory Bandwidth |

Triad operation saturation points

 |
| **eg8** | Cache Optimizations | Standard vs Blocked memory access |

* * * * *

Performance Analysis
--------------------

### 3.1 Execution Time & Speedup (Experiment 1)

**Objective:** Measure the execution time of a parallel OpenMP loop using `omp_get_wtime()`.

| **Threads** | **Time (s)** | **Speedup (S=Tp​T1​​)** | **Efficiency (E=pS(p)​)** |
| --- | --- | --- | --- |
| 1 | 1.3489 | 1.00x | 100% |
| 2 | 0.6555 | 2.05x | 102.5% |
| 4 | 0.3901 | 3.45x | 86.2% |
| 8 | 0.4082 | 3.30x | 41.2% |

**Inference:** The scaling is highly efficient up to 4 threads. However, at 8 threads, the execution time increases. This indicates that the process is likely memory-bound, limited by data access speeds rather than computational power.

* * * * *

### 3.2 Strong and Weak Scaling (eg3)

**Objective:** Compare execution times for both scaling approaches and explain the observed performance patterns.

#### Strong Scaling (Fixed Problem Size)

Strong scaling refers to scenarios where the problem size stays the same while the number of threads increases.

| **Cores** | **Time (s)** | **Speedup** | **Efficiency** |
| --- | --- | --- | --- |
| 1 | 1.0083 | 1.00x | 100.0% |
| 2 | 0.5170 | 1.95x | 97.5% |
| 4 | 0.2710 | 3.72x | 93.0% |
| 8 | 0.2124 | 4.74x | 59.2% |

This aligns directly with Amdahl's Law, which asks: "If I have a specific task, how much faster will it go if I add more processors?". Because the workload is fixed, as you add more processors, the portion of the task that can't be shared eventually dominates the execution time.

$$S = \frac{1}{(1-P) + \frac{P}{N}}$$

#### Weak Scaling (Proportional Problem Size)

Weak scaling involves growing the problem size in direct proportion to the number of threads.

| **Cores** | **Total Work** | **Time (s)** | **Efficiency** |
| --- | --- | --- | --- |
| 1 | 100M | 0.2032 | 100.0% |
| 2 | 200M | 0.2083 | 97.5% |
| 4 | 400M | 0.2136 | 95.1% |
| 8 | 800M | 0.3105 | 65.4% |

**Inference:** Weak scaling follows Gustafson's law, which suggests that as long as you have more data to process, adding more processors will continue to give you significant benefits. However, the efficiency drop at 8 cores points toward synchronization overhead or memory bottlenecks when managing larger datasets.

* * * * *

### 3.3 Scheduling Strategies (eg4, eg9)

**Objective:** Assess how different loop scheduling strategies resolve load imbalances.

#### eg4: Static vs Dynamic (16 cores)

-   **Static Scheduling:** 1.77453s

-   **Dynamic Scheduling:** 1.40048s

-   **Result:** Dynamic scheduling is **21% faster**.

#### eg9: Active Time Breakdown

-   Thread 14 active time: 0.0155s

-   Thread 6 active time: 0.0000s

-   Total Wall Clock Time: 0.0267s

**Inference:**

-   Static scheduling is highly susceptible to load imbalance. Because it divides iterations equally at the start, some threads finish early and sit idle while others are still working. This leads to poor CPU utilization.

-   Dynamic scheduling addresses imbalance by treating the iteration space like a "work queue". Faster threads do more of the total iterations, keeping all cores busy.

* * * * *

### 3.4 Synchronization Methods (eg5, eg10, eg11)

**Objective:** Evaluate the overhead of thread synchronization.

| **Method** | **Workload** | **Time (s)** | **Relative Speed** |
| --- | --- | --- | --- |
| **Reduction** (eg5) | Standard | 0.0170s | 1.0x (Baseline) |
| **Critical** (eg5) | Standard | 1.9436s | 114x slower |
| **Atomic** (eg11) | Standard | 0.7859s | 46x slower |
| **Reduction** (eg10) | Heavy (1e8) | 0.0376s | 1.0x (Baseline) |
| **Critical** (eg10) | Heavy (1e8) | 15.1219s | 401x slower |

**Inference:**

-   **Critical Sections:** Force threads to serialize their access to a single shared sum variable, creating a significant bottleneck. They fail to scale and often perform slower as more threads are added due to lock contention.

-   **Atomic Operations:** Act as the "middle ground". An atomic operation leverages specific hardware instructions to update a variable in a single, uninterruptible step.

-   **Reduction Clauses:** Allow each thread to maintain a private partial sum. They exhibit near-linear speedup and minimal performance degradation.

* * * * *

### 3.5 False Sharing (eg6, eg12, eg13)

**Objective:** Mitigate false sharing by inserting cache-line padding.

| **Test** | **Unpadded Time (s)** | **Padded Time (s)** | **Speedup from Padding** |
| --- | --- | --- | --- |
| **eg6** | 3.8477s | 0.3292s | 11.6x |
| **eg12** | 3.5374s | 0.4713s | 7.5x |
| **eg13** | 6.5668s | 0.9553s | 6.8x |

**Inference:** False sharing occurs when multiple CPU cores inadvertently conflict by updating different variables that happen to reside on the same cache line. The cores are forced to constantly synchronize and invalidate caches, creating a "ping-pong" effect. By applying cache-line padding---inserting dummy data to ensure each thread's variable is isolated---we eliminate this hardware-level contention.

* * * * *

### 3.6 Memory Bandwidth Saturation (eg7, eg14)

**Objective:** Measure effective memory bandwidth during a Triad kernel operation.

| **Cores** | **Time (s)** | **Bandwidth (GB/s)** | **Speedup** |
| --- | --- | --- | --- |
| 1 | 0.554 | 4.32 | 1.00x |
| 4 | 0.150 | 15.78 | 3.64x |
| 8 | 0.150 | 15.90 | 3.67x |
| 11 | 0.130 | **18.03 (Peak)** | 4.16x |
| 16 | 0.140 | 16.70 | 3.86x |

**Inference:** When all cores scream for data at once, they hit a "Memory Wall," and adding more cores provides zero speedup. On this system, the memory bandwidth saturates tightly at around 18 GB/s. As seen in `eg14`, running at 16 threads directly outputs a bandwidth of 13.55 GB/s, showing that pushing past the system's memory channel limit causes congestion and actual throughput regression.

* * * * *

### 3.7 Cache Tiling (eg8)

**Objective:** To break through the "Memory Wall," we use a technique called Cache Blocking (or Tiling).

-   **Standard Access:** 0.0826s

-   **Tiled (Blocked):** 0.0623s

-   **Improvement:** 1.32x speedup

**Inference:** Instead of streaming through the whole array once, tiling breaks the data into "blocks" that fit entirely into the CPU's L3 or L2 cache. This allows the cores to reuse the data multiple times without triggering a new memory request, effectively reducing the pressure on the memory bandwidth.

* * * * *

Key Findings and Trends
-----------------------

1.  **The Memory Bottleneck dictates scalability:** In both Experiment 1 and the Triad Kernels (eg7), adding threads indefinitely did not guarantee speed. Beyond 4-11 cores, memory bus contention halts CPU utilization.

2.  **Software Synchronization is a massive tax:** The experiments show that using software locks (`critical`) is hundreds of times slower than using isolated local variables (`reduction`) or even hardware-level instructions (`atomic`).

3.  **Data mapping maps to hardware performance:** The 11x performance variance observed in `eg6` proves that arranging data correctly in memory (cache padding) is just as critical as parallelizing the workload itself.

Conclusions
-----------

This analysis demonstrates that true parallel performance relies not just on splitting loops, but on respecting hardware architecture. The system successfully managed to parallelize workloads effectively until it encountered either synchronization latency or physical memory bandwidth saturation.

-   **Best Practice 1:** Default to `reduction` clauses over `critical` blocks for aggregations.

-   **Best Practice 2:** Use `schedule(dynamic)` when loop iterations have unpredictable execution lengths.

-   **Best Practice 3:** Be highly aware of structure memory layouts to prevent cache invalidation thrashing across parallel cores.