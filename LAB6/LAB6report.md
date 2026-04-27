CUDA Assignment 6: Device Query and Execution Report
====================================================

Part A: Device Specifications and Architectural Answers
-------------------------------------------------------

Based on the execution of the device query, the following metrics were retrieved for the target hardware.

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