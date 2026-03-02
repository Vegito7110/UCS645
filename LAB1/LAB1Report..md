Q1. DAXPY Loop

The DAXPY operation X[i] = a*X[i] + Y[i] was implemented using OpenMP parallel for.

Speedup increased when threads were raised from 2 up to the number of physical cores.

Beyond this point, performance stopped improving due to thread overhead and memory bandwidth contention.

Maximum speedup was observed around available CPU cores. Increasing threads further caused slowdown because threads compete for shared resources.

Q2. Matrix Multiplication

Parallel matrix multiplication was implemented using two approaches: 1D threading (parallelizing outer loop) and 2D threading (using collapse on nested loops).

Each thread computes different rows or elements of the result matrix.

In this experiment, 1D threading was slightly faster due to small matrix size and thread overhead.

For larger matrices, 2D threading generally performs better because of improved load balancing and cache locality.

Q3. Calculation of Pi

Pi was calculated using numerical integration and OpenMP reduction.

Reduction removed race conditions and allowed threads to safely accumulate partial sums.

Parallel execution significantly reduced computation time while maintaining accuracy.

The approximate value obtained was Pi ≈ 3.141592.