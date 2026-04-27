CUDA Assignment 6: Device Query and Execution Report
====================================================

Part A: Device Specifications and Architectural Answers
-------------------------------------------------------

Based on the execution of the device query, the following metrics were retrieved for the target hardware.
CUDA Execution and Profiling Report
===================================

Overview
--------

This report analyzes the execution results from three distinct CUDA profiling tasks: analyzing warp divergence, benchmarking parallel sorting architectures, and measuring theoretical versus effective memory bandwidth. The findings underscore the importance of mechanical sympathy when designing ultra-low latency systems.

* * * * *

Problem 1: Task Assignment and Warp Divergence
----------------------------------------------

### Execution Results

-   **Thread 0 (Iterative) Result:** `524800`

-   **Thread 1 (Formula) Result:** `524800`

### Architectural Analysis

While the computational logic is correct (both threads returned the exact same valid sum), assigning different tasks to adjacent threads introduces a severe performance penalty known as **Warp Divergence**.

NVIDIA GPUs operate on a SIMT (Single Instruction, Multiple Threads) architecture, where threads are bundled into groups of 32 called warps. The entire warp shares a single instruction fetch/decode unit. If threads within the same warp take different execution paths (e.g., some execute an iterative `for` loop while others evaluate a direct algebraic formula), the hardware cannot execute both paths simultaneously.

Instead, the execution is serialized. The streaming multiprocessor (SM) will execute the iterative loop for the even threads while the odd threads sit idle (masked out), and then it will execute the formula for the odd threads while the even threads idle. In systems engineering, this is a critical anti-pattern; it halves the instruction throughput and drastically limits the GPU's compute efficiency.

* * * * *

Problem 2: Parallel Merge Sort Benchmarks
-----------------------------------------

### Execution Results

-   **CPU Parallel Merge Sort Time:** `39.2832 ms`

-   **CUDA Parallel Merge Sort Time:** `239.046 ms`

### Architectural Analysis

The benchmark clearly demonstrates the CPU outperforming the GPU by a factor of roughly 6x. For a dataset size of $N=1000$, this behavior is entirely expected and highlights the difference between CPU task parallelism and GPU data parallelism.

1.  **Overhead vs. Payload:** GPUs are designed as high-throughput, high-latency accelerators. Before the GPU can even begin sorting, the system must allocate VRAM, serialize the data, transfer it across the PCIe bus, and invoke the kernel launch sequence. For a tiny payload of 1000 integers, the time spent traversing the PCIe bus and spinning up the context vastly exceeds the actual compute time.

2.  **Hardware Optimization:** The CPU excels here because its entire architecture is optimized for low-latency, branch-heavy logic. The dataset easily fits entirely within the CPU's L1/L2 cache, allowing the thread pool to execute the recursive pipelined merges almost instantaneously without waiting on main memory fetches.

To justify offloading a sorting algorithm to a GPU in a quantitative or high-performance environment, the dataset must be large enough (typically millions of elements) to saturate the streaming multiprocessors and successfully hide the PCIe transfer latency.

* * * * *

Problem 3: Memory Bandwidth Profiling
-------------------------------------

### Execution Results

-   **Kernel Execution Time:** `1.49853 ms`

-   **Theoretical Bandwidth:** `192.032 GB/s`

-   **Measured Bandwidth:** `8.00786 GB/s`

### Architectural Analysis

There is a massive discrepancy between the hardware's theoretical limit (~192 GB/s) and the actual achieved throughput (~8 GB/s) during the vector addition.

1.  **Theoretical Bandwidth:** This represents the absolute physical ceiling of the hardware. It is calculated by taking the memory clock rate, multiplying it by the physical width of the memory bus, and doubling it (since GDDR is double-pumped, transferring data on both the rising and falling edges of the clock).

2.  **The Bottleneck (Measured Bandwidth):** Vector addition is an incredibly lightweight compute task. It requires two global memory reads and one global memory write for just a single floating-point addition. Because the ratio of math operations to memory operations is so low, the kernel is completely **memory-bound**.

Achieving a measured bandwidth that is only ~4% of the theoretical maximum indicates that the memory bus is heavily underutilized. To push the measured bandwidth closer to the theoretical limit, an HPC engineer would need to implement:

-   **Memory Coalescing:** Ensuring that all 32 threads in a warp read contiguous, perfectly aligned memory addresses.

-   **Vectorized Loads/Stores:** Using intrinsic types like `float4` so each thread fetches 16 bytes per instruction rather than 4 bytes, saturating the bus transaction lines more effectively.

-   **Maximized Occupancy:** Launching enough active warps per SM so that while one warp is stalled waiting for a VRAM fetch, the scheduler can instantly swap to another warp that is ready to compute, thereby hiding the high latency of global memory.
1\. What is the architecture and compute capability of your GPU? The GPU is an NVIDIA GeForce RTX 3050 Laptop GPU. Its compute capability is 8.6, which indicates it is built on the Ampere architecture.

2\. What are the maximum block dimensions for your GPU? The maximum block dimensions supported by this hardware are (1024, 1024, 64).

3\. Maximum threads for a specific grid/block configuration If launching a 1D grid with a dimension of 65,535 and a 1D block dimension of 512 , the maximum number of threads launched would be 33,553,920 threads (65,535 blocks × 512 threads per block).

4\. Under what conditions might a programmer choose not to want to launch the maximum number of threads? A systems engineer might intentionally limit thread counts to optimize occupancy and cache behavior. If each thread requires a large number of registers, launching maximum threads forces the Streaming Multiprocessor (SM) to spill data into slower local memory (VRAM). Limiting threads ensures the working set stays entirely within ultra-fast L1 cache and registers. Furthermore, if the dataset size is simply smaller than the maximum theoretical thread count, spawning excess idle threads creates unnecessary scheduling overhead.

5\. What can limit a program from launching the maximum number of threads on a GPU? Physical hardware resource constraints at the SM level are the primary limiters. Specifically, the finite size of the register file and the limited amount of shared memory per SM dictate how many active thread blocks can reside on the hardware simultaneously.

6\. What is shared memory? How much shared memory is on your GPU? Shared memory is on-chip, extremely low-latency SRAM that is strictly allocated to and shared among all threads within a single thread block. It acts as a user-managed L1 cache. This specific GPU has 48 KB of shared memory available per block.

7\. What is global memory? How much global memory is on your GPU? Global memory is the primary, off-chip VRAM accessible by all threads across all grids, but it suffers from the highest latency. This GPU has 4095 MB (~4 GB) of global memory.

8\. What is constant memory? How much constant memory is on your GPU? Constant memory is a specialized, cached, read-only memory space designed for scenarios where all threads in a warp read exactly the same address simultaneously (a broadcast operation). This GPU features 64 KB of constant memory.

9\. What does warp size signify on a GPU? What is your GPU's warp size? A warp is the fundamental hardware scheduling unit of a GPU. Threads within a warp execute in lockstep using the Single Instruction, Multiple Threads (SIMT) paradigm. The warp size for this device is 32 threads.

10\. Is double precision supported on your GPU? Yes, compute capability 8.6 supports double-precision (FP64) floating-point operations natively.

* * * * *

Part C: Matrix Addition Performance Metrics
-------------------------------------------

The kernel was launched with a Grid of (64, 64) and a Block of (16, 16), which translates to a matrix dimension of 1024 × 1024 (1,048,576 total elements).

1\. How many floating operations are being performed in the matrix addition kernel? For a 1024 × 1024 matrix, exactly 1,048,576 floating-point addition operations are performed (one single-precision addition per matrix element).

2\. How many global memory reads are being performed by your kernel? Each thread must read one value from Matrix A and one value from Matrix B. Therefore, 2,097,152 total global memory reads are executed.

3\. How many global memory writes are being performed by your kernel? Each thread writes its final computed sum exactly once to Matrix C. This results in 1,048,576 total global memory writes.

* * * * *

Technical Observations
----------------------

-   **Mechanical Sympathy & Memory Constraints:** The findings in Part C highlight a classic High-Performance Computing (HPC) bottleneck. The kernel performs over 3 million global memory transactions (reads + writes) to execute just 1 million math operations. This 3:1 ratio confirms that basic matrix addition is severely memory-bandwidth bound. To push this closer to hardware limits, strategies like vectorized memory access (`float4`) would be necessary to saturate the memory bus more efficiently.

-   **Architecture Utilization:** The RTX 3050 (Compute 8.6) possesses strong compute throughput, but the relatively small shared memory carveout (48 KB per block) means that more complex, ultra-low latency kernels (like block reductions or tiling for matrix multiplication) will require precise shared memory management to avoid occupancy degradation.